USE interview_question_bank;

-- ============================================================
-- Batch 3: 题目 21-30 JVM
-- 包含: 运行时数据区, 对象创建, 类加载, GC机制, CMS, G1,
--       OOM排查, JIT编译, JVM调优, ZGC
-- ============================================================

-- ============================================================
-- 题目 21: JVM 运行时数据区域详解 (solution_id=22)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(22, 1, '五大内存区域及线程共享关系', '线程共享：堆（Heap）+ 方法区（Method Area / 元空间）。线程私有：虚拟机栈（VM Stack）+ 本地方法栈（Native Stack）+ 程序计数器（PC Register）。这是 JVM 内存模型最基础的划分。', 'P0'),
(22, 2, '程序计数器：唯一不会 OOM 的区域', '记录当前线程执行的字节码行号（指令地址）。执行 Native 方法时为空。每个线程独立。没有 OOM 是因为它只存一个地址，内存极小且固定。', 'P1'),
(22, 3, '虚拟机栈：栈帧的生命周期', '每个方法调用创建栈帧，方法返回时栈帧出栈。栈帧包含：局部变量表（基本类型 + 对象引用）、操作数栈、动态链接、返回地址。StackOverflowError（栈深度超限）和 OOM（栈扩展时内存不足）。', 'P0'),
(22, 4, '堆：GC 的主战场', '几乎所有对象都在堆中分配。分为年轻代（Eden + S0 + S1）和老年代。JDK 8+ 字符串常量池从方法区移到了堆中。堆可以是不连续的内存空间。-Xms 初始大小，-Xmx 最大大小。', 'P0'),
(22, 5, '方法区/元空间（JDK 8+）', 'JDK 7 及之前叫永久代（PermGen），JDK 8+ 改为元空间（Metaspace），使用本地内存（Native Memory）。存放类信息、常量、静态变量、JIT 编译后的代码缓存。-XX:MaxMetaspaceSize 限制大小，默认无上限。', 'P0'),
(22, 6, '运行时常量池 vs 字符串常量池', '运行时常量池是 class 文件中常量池表的运行时表示（每个类一个），存字面量和符号引用。字符串常量池（String Pool）是全局唯一的，JDK 7+ 在堆中，存字符串对象的引用。String.intern() 将字符串放入字符串常量池。', 'P1'),
(22, 7, '直接内存（Direct Memory）', '不属于 JVM 运行时数据区，但频繁使用（NIO ByteBuffer.allocateDirect）。通过 Unsafe.allocateMemory 分配，受 -XX:MaxDirectMemorySize 限制。优点：零拷贝，减少 Java 堆和 Native 堆之间的数据复制。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(22, NULL, 1, 1, '方法区从永久代改为元空间是为了什么？', 'JDK 8 的重大变化', 'PermGen 有固定的最大大小', '原因：1. 永久代有固定大小上限（-XX:MaxPermSize），不够灵活；元空间使用本地内存，仅受系统内存限制（可配上限）。2. 永久代 GC 复杂且效率低（Full GC 才回收），元空间 GC 更简单（类卸载时回收）。3. 永久代中字符串常量池容易 OOM（大量 intern 字符串），移到堆后 GC 更频繁。4. 为 HotSpot 与 JRockit 的融合铺路（JRockit 没有永久代概念）。', 'medium'),
(22, NULL, 1, 2, 'StackOverflowError 和 OutOfMemoryError 如何区分？', '两种栈错误', '一个递归太深，一个线程太多', 'StackOverflowError：单个线程栈深度超过 -Xss 限制（如无限递归）。OutOfMemoryError（栈）：创建过多线程，每个线程都有独立的栈（默认 1MB），总内存不够分配新栈。排查：SOE 看调用栈即可定位递归/循环调用；OOM(栈) 通常伴随 "unable to create new native thread"，需减少线程数或降低 -Xss。', 'easy'),
(22, NULL, 1, 3, '对象一定分配在堆上吗？', '逃逸分析的影响', '栈上分配 + 标量替换', '不一定。JIT 编译器的逃逸分析优化：如果对象不会逃逸出方法（方法内部使用，未返回或传给外部），则可能：1. 栈上分配（直接在栈帧中分配，方法返回自动销毁，无需 GC）。2. 标量替换（将对象拆解为基本类型字段，避免对象创建）。这通过 -XX:+DoEscapeAnalysis 开启（默认开启）。', 'medium'),
(22, NULL, 1, 4, 'JDK 8 中字符串常量池为什么移到堆中？', 'String 的存储位置演进', 'GC 效率 + OOM 风险', '移到堆中的好处：1. 堆 GC 更频繁，垃圾字符串能及时回收（永久代只 Full GC 时回收，效率低）。2. 堆可动态扩展（-Xms→-Xmx），避免因大量 intern 导致永久代 OOM。3. 堆是所有对象"应该"待的地方，语义更合理。代价：字符串常量池中的对象也会参与 Young GC，但这通常是合理的（大量临时字符串应该被快速回收）。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(22, 'RELATED_PROBLEM', 1, 'JVM 垃圾回收机制', '堆是 GC 的主战场，理解运行时数据区是理解 GC 的前提。', '{"problemId": 24}'),
(22, 'JDK_SOURCE', 2, 'HotSpot 源码中的 MemoryType', 'HotSpot C++ 源码中 GC 堆分为：YoungGen（Eden + 2 Survivor）、OldGen、Metaspace。通过 MemoryManagerMXBean 可 JMX 监控各区域使用情况。', '{"classPath": "openjdk:src/hotspot/share/gc/shared"}'),
(22, 'RELATED_CONCEPT', 3, 'Java 内存模型（JMM）vs JVM 内存结构', '不要混淆：JVM 内存结构（运行时数据区）是内存的物理划分；JMM（Java Memory Model）是并发可见性/有序性/原子性的规范，定义了主内存和工作内存的抽象。', '{"concept": "JMM-vs-MemoryStructure"}'),
(22, 'RELATED_PROBLEM', 4, '线上 OOM 排查全流程', 'JVM 各区域都可能 OOM，理解各区域的作用是 OOM 排查的第一步。', '{"problemId": 27}'),
(22, 'REAL_WORLD', 5, 'Docker 容器中 JVM 内存限制', '容器中 JVM 默认使用宿主机的内存参数（而非容器的 cgroup 限制），可能导致 OOMKilled。JDK 10+ 支持 -XX:+UseContainerSupport 自动感知 cgroup 内存限制。', '{"scenario": "Docker-JVM-Memory"}');


-- ============================================================
-- 题目 22: Java 对象的创建过程（从 new 到内存分配）(solution_id=23)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(23, 1, '六步创建流程', 'new T() → 1. 类加载检查（常量池定位符号引用，检查类是否已加载/解析/初始化，未则先类加载）。2. 分配内存（堆中划分空间）。3. 零值初始化（内存空间清零，保证字段默认值）。4. 设置对象头（Mark Word + 类型指针）。5. init 方法（构造方法 + 实例初始化块）。6. 引用入栈（栈中变量指向堆中对象）。', 'P0'),
(23, 2, '两种内存分配方式', '指针碰撞（Bump the Pointer）：堆内存规整（Serial/ParNew 等带压缩的收集器），用过的内存放一边，空闲放另一边，中间指针移动即可。空闲列表（Free List）：堆内存不规整（CMS 等无压缩），JVM 维护空闲内存列表，从中找到合适大小的空间。选择取决于 GC 是否带压缩整理功能。', 'P0'),
(23, 3, 'TLAB（Thread Local Allocation Buffer）', '多线程分配对象时，指针碰撞需要同步（CAS + 失败重试）。为减少竞争，每个线程在 Eden 区预先分配一小块私有内存（TLAB），线程内分配对象时直接在 TLAB 中分配（无锁）。TLAB 用完才重新申请。通过 -XX:+UseTLAB 开启（默认），-XX:TLABSize 设置大小。', 'P1'),
(23, 4, '对象内存布局：Mark Word + Klass Pointer + 实例数据 + 对齐填充', 'Mark Word（8/12 字节）：锁状态、GC 年龄、hashCode 等。Klass Pointer（4/8 字节，压缩后 4 字节）：指向方法区类元数据。实例数据：字段（含父类字段）。对齐填充：HotSpot 要求对象地址为 8 字节整数倍。', 'P0'),
(23, 5, '压缩指针（Compressed Oops）', '64 位 JVM 中默认开启压缩指针，将 Klass Pointer 和引用字段从 8 字节压缩到 4 字节，节省约 30% 堆内存。原理：对象地址 8 字节对齐，低 3 位始终为 0，可用来表示更大地址空间（32 位可表示 32GB）。-XX:+UseCompressedOops 默认开启。', 'P1'),
(23, 6, '对象头中 Mark Word 的动态变化', 'Mark Word 在无锁、偏向锁、轻量级锁、重量级锁、GC 标记等不同状态下存储不同内容。同一块内存空间根据锁状态变化复用。偏向锁存线程 ID、轻量级锁存 Lock Record 指针、重量级锁存 Monitor 指针。', 'P1');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(23, NULL, 1, 1, 'new 一个 Object 对象占用多少字节？', '经典面试题', 'Mark Word + Klass Pointer + 对齐', '普通对象：Mark Word（8 字节）+ Klass Pointer（4 字节，压缩）+ 实例数据（0 字节，Object 无字段）+ 对齐填充（4 字节）= 16 字节。数组对象：比普通对象多 4 字节存数组长度。关闭压缩指针（-XX:-UseCompressedOops）：Mark Word（8）+ Klass Pointer（8）+ 对齐填充（0）= 16 字节。注意：这只是一次 new Object() 占用的堆内存。', 'medium'),
(23, NULL, 1, 2, 'TLAB 分配失败时如何处理？', 'TLAB 的边界处理', 'refill 或直接堆分配', 'TLAB 剩余空间不够当前对象时：1. 若对象大小 > TLAB 可分配空间但 < TLAB 最大浪费空间，线程直接在该 TLAB 外（Eden 的共享空间）通过 CAS 分配。2. 若对象太大，直接在老年代分配（PretenureSizeThreshold 参数控制大对象直接进老年代）。3. TLAB 用完后，重新申请新的 TLAB。整体策略保证大多数"小对象"分配无锁。', 'medium'),
(23, NULL, 1, 3, '对象创建过程中的并发安全问题如何保证？', '内存分配的并发', 'CAS + TLAB', '两个层面：1. TLAB 内分配：线程私有，无竞争。2. 堆上分配（TLAB 外）：使用 CAS + 失败重试（cmpxchg 指令）确保指针碰撞的原子性。HotSpot 在 CAS+重试失败过多时会膨胀为重量级锁。', 'medium'),
(23, NULL, 1, 4, '数组和普通对象在内存布局上有什么不同？', '数组的内存布局', '多一个 length 字段', '数组对象在对象头中多了 4 字节的数组长度字段（紧接 Klass Pointer 之后）。此外，数组的对象头中 Klass Pointer 指向的是数组类的元数据。对象布局：Mark Word（8）+ Klass Pointer（4，压缩）+ length（4）+ 数组数据 + 对齐填充。32 位 JVM 中 Mark Word 为 4 字节，但其他结构类似。', 'easy');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(23, 'JDK_SOURCE', 1, 'HotSpot 的 instanceOop 和 arrayOop', 'HotSpot C++ 源码中 instanceOopDesc 描述普通对象，arrayOopDesc 描述数组对象。两者都继承 oopDesc，后者多 _length 字段。', '{"classPath": "openjdk:src/hotspot/share/oops/oop.hpp"}'),
(23, 'RELATED_CONCEPT', 2, 'JOL（Java Object Layout）工具', 'JOL 是 OpenJDK 提供的对象内存布局分析工具。System.out.println(ClassLayout.parseInstance(obj).toPrintable()) 可打印对象的完整内存布局。', '{"concept": "JOL"}'),
(23, 'RELATED_PROBLEM', 3, 'JVM 运行时数据区域详解', '对象分配在堆中，对象引用在栈中，类元数据在方法区。理解对象创建的前提是理解内存区域划分。', '{"problemId": 21}'),
(23, 'RELATED_CONCEPT', 4, '逃逸分析与栈上分配', '如果对象不逃逸，JIT 可能将其分配到栈上而非堆上，对象随方法结束自动销毁，不参与 GC。', '{"concept": "EscapeAnalysis"}'),
(23, 'REAL_WORLD', 5, '高性能序列化框架利用对象布局优化', 'Kryo、Protobuf 等序列化框架通过反射读取对象字段的内存偏移量（Unsafe.objectFieldOffset），绕过 getter/setter 方法直接读写内存，大幅提升序列化速度。', '{"scenario": "Kryo-Serialization"}');


-- ============================================================
-- 题目 23: 类加载机制与双亲委派模型 (solution_id=24)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(24, 1, '类加载的 5 个阶段', '加载（Loading）：通过全限定名获取二进制字节流，转为方法区数据结构，生成 Class 对象。验证（Verification）：文件格式、元数据、字节码、符号引用验证。准备（Preparation）：为静态变量分配内存并赋零值（final static 直接赋初值）。解析（Resolution）：符号引用 → 直接引用。初始化（Initialization）：执行 <clinit> 方法（静态变量赋值 + 静态代码块）。', 'P0'),
(24, 2, '三类加载器 + 双亲委派', 'BootstrapClassLoader（C++ 实现，加载 rt.jar）、ExtensionClassLoader（加载 jre/lib/ext，JDK 9+ 被 PlatformClassLoader 替代）、ApplicationClassLoader（加载 classpath）。双亲委派：加载时先委派父加载器，父无法加载时才自己加载。防止核心类被篡改（如自定义 java.lang.String 无法加载）。', 'P0'),
(24, 3, '双亲委派的源码实现', 'loadClass(String name) 方法：1. findLoadedClass 检查是否已加载。2. parent.loadClass 委托父加载器。3. 父加载失败，findClass 自己加载。核心逻辑在 ClassLoader.loadClass 中，findClass 是子类需重写的方法。', 'P1'),
(24, 4, '破坏双亲委派模型的场景', '1. JDK 1.2 前（历史遗留）。2. 基础类调用用户代码：如 JNDI、JDBC 的 SPI 机制，使用线程上下文类加载器（Thread.setContextClassLoader）打破委派。3. 模块化/热部署：Tomcat、OSGi 使用自定义 WebAppClassLoader 隔离应用，每个应用独立类加载器。4. JDK 9 模块化系统新增了模块级别的委派规则。', 'P1'),
(24, 5, '<clinit> 与 <init> 的区别', '<clinit>：类构造器方法，由静态变量赋值和静态代码块合并而成，类初始化时 JVM 执行（线程安全，JVM 保证只执行一次）。<init>：实例构造器方法，由实例变量赋值、实例代码块、构造方法合并而成，new 对象时执行。子类 <clinit> 执行前会先触发父类 <clinit>。', 'P1'),
(24, 6, '类加载的时机：主动引用 vs 被动引用', '主动引用（触发初始化）：new、反射、初始化子类先初始化父类、main 方法所在类、MethodHandle。被动引用（不触发初始化）：子类引用父类静态字段（只初始化父类）、数组定义（new T[0] 不初始化 T）、引用 final static 常量（编译期已放入常量池）。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(24, NULL, 1, 1, '你如何实现一个自定义类加载器？有什么实际应用？', '类加载器的实践', '重写 findClass', '实现：继承 ClassLoader 并重写 findClass(String name) 方法。在 findClass 中获取类的字节码（可从文件、网络、数据库），然后调用 defineClass 将字节码转为 Class 对象。实际应用：1. 加密 class 文件解密加载（防止反编译）。2. 从远程/数据库加载类（热更新）。3. 多版本共存（同一个类不同版本用不同加载器加载，如 Tomcat 的 JasperLoader）。4. 从 jar 包中动态加载（插件化架构）。', 'medium'),
(24, NULL, 1, 2, 'SPI 为什么需要打破双亲委派？举个具体例子', 'SPI 的实现原理', 'JDBC 驱动的加载过程', '以 JDBC 为例：DriverManager 定义在 rt.jar（BootstrapClassLoader 加载）。而具体的 MySQL 驱动（com.mysql.cj.jdbc.Driver）在 classpath 下，由 ApplicationClassLoader 加载。按双亲委派，BootStrap 加载的 DriverManager 无法访问 AppClassLoader 加载的 MySQL 驱动。解决：DriverManager 使用 ServiceLoader 获取驱动，ServiceLoader 使用线程上下文类加载器（Thread.contextClassLoader，默认是 AppClassLoader）来加载具体实现，从而突破委派限制。', 'hard'),
(24, NULL, 1, 3, 'Tomcat 为什么要打破双亲委派？', 'Web 容器的类加载机制', '应用隔离 + 热部署', 'Tomcat 为每个 Web 应用创建独立的 WebAppClassLoader，委派模型改为：先自己加载（WEB-INF/classes、WEB-INF/lib），加载不到再委托父类。原因：1. 应用隔离：两个应用使用不同版本的第三方 jar 包互不干扰。2. 热部署：卸载 WebAppClassLoader 即可卸载应用的所有类（父类不会被卸载）。3. 安全性：应用不能访问其他应用的类。Tomcat 公共类（如 servlet-api.jar）放 common/shared 目录由上层类加载器加载。', 'medium'),
(24, NULL, 1, 4, 'JDK 9 模块化对类加载有什么影响？', '模块化系统', '模块路径 vs 类路径', 'JDK 9 引入模块系统后：1. BootstrapClassLoader 消失：改用 PlatformClassLoader 加载 Java SE 模块（原 ext/rt 被模块化）。2. ApplicationClassLoader 仍然是默认类加载器。3. 委派机制变了：不再是简单的三级委派，而是基于模块的委派。一个模块的类加载需检查依赖模块的"可读性"（requires）。4. 封装更强：模块未 exports 的包，即使反射也不允许访问（除非 --add-opens）。', 'hard');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(24, 'JDK_SOURCE', 1, 'ClassLoader.loadClass 源码', 'loadClass 实现了双亲委派的核心逻辑。约 30 行代码，synchronized 方法。关键调用链：loadClass → findLoadedClass → parent.loadClass → findClass。', '{"classPath": "java.lang.ClassLoader", "keyMethod": "loadClass()"}'),
(24, 'RELATED_PROBLEM', 2, 'JVM 运行时数据区域详解', '类加载后，类信息存储在方法区/元空间，Class 对象在堆中。理解类加载需要结合内存区域。', '{"problemId": 21}'),
(24, 'RELATED_CONCEPT', 3, 'OSGi 类加载机制', 'OSGi 是比 Tomcat 更彻底的模块化方案，每个 Bundle 有独立类加载器，通过 Import-Package/Export-Package 精确控制包的可见性，没有"父委派"概念。', '{"concept": "OSGi-ClassLoading"}'),
(24, 'REAL_WORLD', 4, 'Arthas 热更新 class 原理', 'Arthas 的 redefine 命令通过 Instrumentation.redefineClasses 在运行时替换类的字节码。不创建新 ClassLoader，直接替换方法区中的类数据，仅支持方法体修改。', '{"scenario": "Arthas-HotSwap"}'),
(24, 'RELATED_CONCEPT', 5, 'Java Agent 与字节码增强', 'Java Agent 通过 premain 方法在类加载时拦截并修改字节码（如 SkyWalking、Pinpoint 的 APM 探针）。Instrumentation 提供了 addTransformer 方法注册 ClassFileTransformer。', '{"concept": "JavaAgent"}');


-- ============================================================
-- 题目 24: JVM 垃圾回收机制（可达性分析与 GC 算法）(solution_id=25)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(25, 1, '可达性分析算法', '以 GC Roots 为起点，沿引用链向下搜索，不可达的对象判定为可回收。GC Roots 包括：虚拟机栈（栈帧的局部变量表）引用的对象、方法区静态属性引用的对象、常量引用的对象、JNI（Native 方法）引用的对象、被同步锁（synchronized）持有的对象。', 'P0'),
(25, 2, '四种引用类型', '强引用（Strong Reference）：new 出来的，永不回收。软引用（Soft Reference）：内存不足时回收（适合缓存）。弱引用（Weak Reference）：GC 时即回收（ThreadLocal 的 key、WeakHashMap）。虚引用（Phantom Reference）：无法获取对象，仅用于跟踪回收通知（如 NIO 的 Cleaner 释放直接内存）。', 'P0'),
(25, 3, '三种基础 GC 算法', '标记-清除（Mark-Sweep）：标记存活对象，清除未标记的。简单但产生内存碎片。标记-复制（Mark-Copying）：将存活对象复制到另一块区域，原区域清空。无碎片但浪费一半空间（适合年轻代，对象死亡率高）。标记-整理（Mark-Compact）：标记后让存活对象向一端移动。无碎片但 STW 时间长（适合老年代）。', 'P0'),
(25, 4, '分代收集理论', '弱分代假说：绝大多数对象朝生夕灭 → 年轻代用复制算法（Minor GC）。强分代假说：熬过多次 GC 的对象更难死 → 老年代用标记-清除/整理（Major/Full GC）。跨代假说：跨代引用极少 → 记忆集（Remembered Set）+ 卡表（Card Table）记录老年代指向年轻代的引用，避免 Minor GC 时扫描整个老年代。', 'P0'),
(25, 5, 'GC Roots 枚举的 STW 问题', '可达性分析时需要 STW（Stop The World）确保引用关系不变。HotSpot 使用 OopMap 数据结构记录对象引用的位置（如栈中哪个位置是引用类型），加速 GC Roots 枚举。安全点（Safepoint）：生成 OopMap 的位置（方法调用、循环回跳、异常跳转等）。安全区（Safe Region）：线程处于 Sleep/Blocked 状态时的扩展安全点。', 'P1'),
(25, 6, 'finalize() 的自我救赎', '对象不可达且覆盖了 finalize() 且 finalize 未被执行过 → 放入 F-Queue，由 Finalizer 线程执行 finalize。finalize 中将 this 重新赋给 GC Roots 可达的引用，对象可"复活"。但 finalize 不保证执行时间和顺序，已被官方废弃（JDK 9 deprecated，JDK 18 final deprecated）。替代方案：Cleaner（java.lang.ref）+ PhantomReference。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(25, NULL, 1, 1, '哪些对象可以作为 GC Roots？为什么这些？', 'GC Roots 的枚举', '根的定义：从外部指向堆内的引用', 'GC Roots 是"从堆外指向堆内"的引用集合。栈帧中的引用（方法执行中直接用的变量）、静态变量（类数据在方法区，指向堆中对象）、JNI 引用（Native 代码持有的引用）、常量池引用（方法区中的常量）。本质上：任何非堆空间中对堆中对象的引用都是 GC Root。判断标准：如果这个引用没了，对象还能被其他方式访问到吗？不能的才是 GC Root。', 'medium'),
(25, NULL, 1, 2, '为什么新生代用复制算法而老年代不用？', '分代选择算法', '对象存活率是关键', '新生代 98% 对象朝生夕灭，复制时只需复制存活的那 2% 到 Survivor，操作极少，效率高。老年代对象存活率高，如果复制需要复制大量存活对象且需要两倍空间（浪费太大），因此用标记-清除或标记-整理。选择算法取决于对象的存活率分布。', 'easy'),
(25, NULL, 1, 3, '记忆集（Remembered Set）和卡表（Card Table）是什么关系？', '分代 GC 的关键数据结构', '卡表是记忆集的一种实现', '记忆集是抽象数据结构，记录"非收集区域指向收集区域的指针"。卡表是记忆集的实现：将老年代内存按 512 字节划分为 Card，每个 Card 对应一个标记位（存在跨代引用则为"脏卡"）。Minor GC 时只需扫描脏卡对应的老年代区域，而非整个老年代。卡表通过写屏障（Write Barrier）维护：老年代引用赋值时标记对应卡为脏。', 'hard'),
(25, NULL, 1, 4, 'Minor GC、Major GC、Full GC 有什么区别？', '三种 GC 类型', '作用范围不同', 'Minor GC（Young GC）：仅回收年轻代（Eden + Survivor），频繁、快速。Major GC：仅回收老年代（通常伴随至少一次 Minor GC，不同 GC 器定义不同）。Full GC：回收整个堆 + 方法区/元空间，STW 长，应避免。实际面试中，"System.gc() 触发的是 Full GC"、"CMS 的并发失败退化为 Full GC"等场景需注意区分。现在主流收集器（G1、ZGC）已淡化这些术语，更多谈论 Mixed GC。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(25, 'RELATED_PROBLEM', 1, 'CMS 垃圾收集器详解', 'CMS 是老年代收集器，使用标记-清除算法，是第一个实现并发标记的收集器，与垃圾回收理论一脉相承。', '{"problemId": 25}'),
(25, 'RELATED_PROBLEM', 2, 'G1 垃圾收集器核心原理', 'G1 打破分代物理隔离，使用 Region 设计 + Mixed GC，是垃圾回收算法的演进方向。', '{"problemId": 26}'),
(25, 'JDK_SOURCE', 3, 'HotSpot 的 Reference 处理', 'HotSpot 中 ReferenceProcessor 类专门处理软/弱/虚/终引用，在 GC 标记之后统一处理。四种引用的发现和处理顺序有严格规范。', '{"classPath": "openjdk:src/hotspot/share/gc/shared/referenceProcessor.hpp"}'),
(25, 'RELATED_CONCEPT', 4, '三色标记法', '并发标记的经典算法：白色（未访问）、灰色（已访问但子引用未扫描）、黑色（已访问且子引用已扫描）。CMS 和 G1 的并发标记都用三色标记，用写屏障处理"漏标"问题（SATB vs 增量更新）。', '{"concept": "Tricolor-Marking"}'),
(25, 'RELATED_CONCEPT', 5, 'ZGC 的染色指针（Colored Pointers）', 'ZGC 将 GC 状态编码到 64 位指针的 4 个 bit 中（Finalizable/Remapped/Marked0/Marked1），通过染色指针直接在引用上标记，消除了传统 GC Roots 枚举的一些开销。', '{"concept": "ColoredPointers"}');


-- ============================================================
-- 题目 25: CMS 垃圾收集器详解 (solution_id=26)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(26, 1, 'CMS 的四个 GC 阶段', '① 初始标记（Initial Mark）：STW，标记 GC Roots 直接可达对象（很快）。② 并发标记（Concurrent Mark）：与用户线程并发，遍历对象图（最耗时）。③ 重新标记（Remark）：STW，修正并发标记期间变化的引用（用增量更新避免漏标）。④ 并发清除（Concurrent Sweep）：与用户线程并发，回收垃圾对象。', 'P0'),
(26, 2, 'CMS 的三大致命缺陷', '1. 浮动垃圾（Floating Garbage）：并发清除期间新产生的垃圾，只能下次 GC 回收。2. 内存碎片：标记-清除无压缩，碎片化严重 → 可能触发提前 Full GC（Serial Old 整理）。3. 对 CPU 敏感：并发标记 & 清除占用 CPU 线程（默认 (核数+3)/4），影响吞吐量。', 'P0'),
(26, 3, 'Concurrent Mode Failure（并发模式失败）', '并发清除期间，老年代剩余空间不足以容纳新晋升的对象 → 触发 Full GC，使用 Serial Old 串行回收（单线程，STW 长）。触发条件：老年代使用率达到 -XX:CMSInitiatingOccupancyFraction（默认 92%）。此参数需根据老年代增长速度调优。', 'P0'),
(26, 4, 'CMS 的重新标记如何修正漏标？', '三色标记的增量更新（Incremental Update）：并发标记期间，黑色对象如果新建了指向白色对象的引用，写屏障将其标记为灰色，重新标记阶段重新扫描。不同于 G1 的 SATB（原始快照）方式——CMS 跟踪"新增引用"，G1 跟踪"删除引用"。', 'P1'),
(26, 5, 'CMS 已废弃：JDK 9 deprecated，JDK 14 移除', 'G1 成为默认收集器后，CMS 维护成本高（碎片化难解决）、性能上限低（并发调度模型复杂），终于被移除。替代方案：G1（平衡延迟和吞吐）、ZGC（超低延迟）、Shenandoah（低延迟）。', 'P1'),
(26, 6, 'CMS 的参数调优要点', '关键参数：-XX:CMSInitiatingOccupancyFraction（触发阈值，默认 92，应调低到 70-80 预留浮动垃圾空间）、-XX:+UseCMSCompactAtFullCollection（Full GC 后整理，默认开）、-XX:CMSFullGCsBeforeCompaction（多少次 Full GC 后做一次整理）。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(26, NULL, 1, 1, 'CMS 的并发标记阶段怎么保证不漏标？', '并发标记的正确性', '写屏障 + 增量更新', '并发标记用三色标记法。漏标需要同时满足：1. 黑色对象删除了对白色对象的引用。2. 灰色对象增加了对白色对象的引用。CMS 用增量更新：当黑色对象新增引用到白色对象时，写屏障将黑色对象变为灰色，重新标记阶段重新扫描这些灰色对象。G1 用 SATB（快照在开始时）：当灰色对象删除对白色对象的引用时，写屏障记录删除的引用，重新标记阶段再扫描这些引用。两者都正确但策略不同。', 'hard'),
(26, NULL, 1, 2, '为什么 CMS 的老年代回收（Major GC）不叫 Full GC？', '术语辨析', '作用范围不同', 'CMS 的 concurrent collection 只回收老年代，不回收年轻代（Minor GC 独立发生），也不回收方法区。而 Full GC 回收整个堆 + 方法区。所以 CMS 的老年代并发回收不是 Full GC。但当 CMS 出现 Concurrent Mode Failure 退化时，Serial Old 执行的是 Full GC。', 'easy'),
(26, NULL, 1, 3, 'CMS 为什么会导致 CPU 飙升？', 'CMS 的 CPU 影响', '并发线程 + 线程切换', 'CMS 的并发标记和并发清除阶段使用 4 个默认线程（(CPU+3)/4）。在 4 核机器上，CMS 占 1 个核即 25% CPU。但线程切换（context switch）开销、写屏障的额外指令开销、以及并发阶段用户线程与 GC 线程竞争 CPU，都会导致有效吞吐量下降。所以 CMS 不适合 CPU 核数少的场景。', 'medium'),
(26, NULL, 1, 4, 'CMS 的碎片化真的没法解决吗？', 'CMS 碎片化', 'Full GC 整理是一种方案', 'CMS 可以通过 -XX:+UseCMSCompactAtFullCollection（Full GC 时整理）和 -XX:CMSFullGCsBeforeCompaction（N 次 Full GC 后做一次整理）来缓解碎片化。但这本质上是"CMS 不行了请 Serial Old 来帮忙"，严重违背了低延迟的初衷。此外，-XX:+UseCMSInitiatingOccupancyOnly 配合精确估算老年代增长速度可以延迟碎片化出现。但根本解决还是要用 G1/ZGC，它们的 Region 设计天然减少了碎片问题。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(26, 'RELATED_PROBLEM', 1, 'G1 垃圾收集器核心原理', 'G1 是 CMS 的继任者，解决了 CMS 的碎片化和不可预测的停顿问题。CMS 到 G1 是 GC 技术的里程碑式进步。', '{"problemId": 26}'),
(26, 'JDK_SOURCE', 2, 'HotSpot 的 ConcurrentMarkSweepGeneration', 'CMS 收集器的 C++ 源码约 3000+ 行，核心组件：CMSCollector（管理并发标记）、ConcurrentMarkSweepThread（并发标记线程）、CMBitMap（标记位图）。', '{"classPath": "openjdk:src/hotspot/share/gc/cms"}'),
(26, 'RELATED_CONCEPT', 3, '三色标记法与漏标问题', 'CMS 的增量更新和 G1 的 SATB 都是三色标记法的不同实现策略。理解三色标记是理解所有并发 GC 的前置知识。', '{"concept": "Tricolor-Marking"}'),
(26, 'RELATED_PROBLEM', 4, 'JVM 垃圾回收机制', 'CMS 是标记-清除算法的工业化实现，理解基础回收算法是理解 CMS 的前提。', '{"problemId": 24}'),
(26, 'RELATED_PROBLEM', 5, 'JVM 调优经验与常用参数', 'CMS 的调优是面试中 JVM 调优的常见切入点：如何设置触发阈值、如何避免并发失败。', '{"problemId": 29}');


-- ============================================================
-- 题目 26: G1 垃圾收集器核心原理 (solution_id=27)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(27, 1, 'Region 设计替代分代物理隔离', 'G1 将堆划分为大小相等的 Region（1MB-32MB，约 2048 个）。每个 Region 可动态扮演 Eden、Survivor、Old 或 Humongous（大对象，≥RegionSize/2）。物理上不分代，逻辑上标记 Region 的角色，支持更灵活的回收策略。', 'P0'),
(27, 2, 'Mixed GC：不只回收年轻代', 'Young GC 仅回收年轻代 Region。Mixed GC（混合回收）：回收所有年轻代 Region + 部分老年代 Region（选收益最高的，控制停顿时间）。通过 -XX:MaxGCPauseMillis（默认 200ms）控制每次回收的 Region 数量，实现可预测的停顿。', 'P0'),
(27, 3, 'SATB（Snapshot At The Beginning）算法', '并发标记阶段使用 SATB 解决漏标问题：在并发标记开始（初始标记的 STW 时刻）记录对象图快照。如果标记期间灰色对象断开了指向白色对象的引用，写屏障记录被断开的引用（log），重新标记阶段再扫描这些被断开的引用。不同于 CMS 的增量更新（跟踪新建引用）。SATB 认为"曾被引用过就是存活的"更保守但避免回收存活对象。', 'P1'),
(27, 4, 'RSet（Remembered Set）：每个 Region 一个', '每个 Region 维护一个 Remembered Set，记录了"其他 Region 中指向本 Region 的引用"。避免 GC 时扫描整个堆（只需扫描 RSet 引用的 Region 中的 Card）。RSet 通过写屏障维护（引用赋值时更新）。缺点是内存开销大（占堆的 5%-10%）。', 'P1'),
(27, 5, 'G1 的 GC 周期', 'Young GC（频繁、STW、仅年轻代）→ 老年代使用率达到 IHOP（默认 45%）→ 并发标记周期（初始标记 STW + 并发标记 + 重新标记 STW + 并发清理）→ Mixed GC（多次，每次回收部分老年代 Region）→ 回到 Young GC 直到下次并发标记。', 'P1'),
(27, 6, 'Humongous 对象处理', '大小 ≥ RegionSize/2 的对象直接分配在连续的 Humongous Region 中。Humongous 对象在老年代，回收时需要在 Cleanup 阶段处理。过多的大对象会导致碎片化（Humongous 对象不能被移动）。避免方法：不要让对象超过 RegionSize/2。', 'P2'),
(27, 7, 'G1 vs CMS 核心对比', 'G1 优势：可预测停顿（MaxGCPauseMillis）、无碎片（Region + 复制算法）、堆越大优势越明显。CMS 优势：CPU 占用更少、在老年代使用率不高时吞吐量略好。JDK 9+ G1 成为默认收集器，JDK 14 移除 CMS。', 'P1');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(27, NULL, 1, 1, 'G1 的 SATB 和 CMS 的增量更新哪个更好？为什么 G1 选择 SATB？', 'SATB vs 增量更新', 'SATB 更保守但更简单', 'SATB 的优点是：1. 在并发标记开始时建立快照，标记逻辑更简单。2. 写屏障只需在引用断开时记录（log），修改引用时不用额外操作。3. 在 Region 化、RSet 管理的大堆环境下，SATB 的保守性（多标不致回收错误）比增量更新的激进性（可能漏标）更安全。CMS 用增量更新是因为它在并发标记期处理新建引用，更精确但复杂。在 G1 的 Region 模型中，SATB 与 RSet 配合天然契合。', 'hard'),
(27, NULL, 1, 2, 'G1 的 Mixed GC 如何选择回收哪些老年代 Region？', 'G1 的停顿预测模型', '收益排序 + 时间预算', 'G1 维护每个老年代 Region 的"回收收益"（可回收的存活对象越多，复制到其他 Region 后释放的空间越大）。Mixed GC 时按收益降序选择 Region，累计预估回收时间不超过 MaxGCPauseMillis 减去 Young GC 的时间。这种"选高收益的、量力而行"的策略保证了每次 GC 的停顿时间可预测。代价是低收益的垃圾可能长期不回收。', 'medium'),
(27, NULL, 1, 3, 'G1 什么时候会退化为 Full GC？', 'G1 的退化场景', 'Serial Old 救场', '退化 Full GC 的场景：1. Mixed GC 复制存活对象时没有空闲 Region 接收（to-space exhausted）→ 使用 Serial Old 单线程压缩整理。2. Humongous 对象分配失败。3. 并发标记周期未完成，老年代就被填满。4. 元空间不足。退化 Full GC 使用单线程 Serial Old，大堆时可能停顿几十秒。避免：增大堆、调低 IHOP、增加并发标记线程。', 'medium'),
(27, NULL, 1, 4, 'G1 的 RSet 为什么占内存那么大？怎么优化？', 'RSet 的内存开销', 'RSet 存储的是什么', 'RSet 本质是"其他 Region 的 Card Table 中哪些 Card 指向我"。每个 Region 一个 RSet，Region 数量多时 RSet 总和可达堆的 5-10%。优化手段：1. 增大 Region 大小（-XX:G1HeapRegionSize）减少 Region 数量。2. RSet 使用稀疏/细粒度/粗粒度三级结构（Hash Table → PRT → Bitmap），自适应压缩。3. 写屏障中的 RSet 更新是异步的（放入队列，GC 前批量更新）。4. JDK 12+ 的 JEP 344（Abortable Mixed GC）也间接减少了对 RSet 的依赖。', 'hard');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(27, 'RELATED_PROBLEM', 1, 'CMS 垃圾收集器详解', 'CMS 是 G1 的前身，理解 CMS 的碎片化问题和并发标记瓶颈，才能理解 G1 为什么用 Region。', '{"problemId": 25}'),
(27, 'JDK_SOURCE', 2, 'G1CollectedHeap 源码', 'G1CollectedHeap 是 G1 的核心实现类，管理 Region、RSet、Card Table 和 GC 周期调度。约 5000+ 行 C++ 代码。', '{"classPath": "openjdk:src/hotspot/share/gc/g1"}'),
(27, 'RELATED_CONCEPT', 3, 'SATB（Snapshot At The Beginning）算法细节', 'SATB 通过 pre-write barrier（写前屏障）在引用被覆盖前记录其旧值。被记录的引用在并发标记阶段被视为存活，保证不回收被误删的引用。', '{"concept": "SATB-Algorithm"}'),
(27, 'RELATED_PROBLEM', 4, 'ZGC：亚毫秒级停顿的垃圾收集器', '从 G1 到 ZGC，停顿时间从 200ms → 1ms，使用染色指针和并发转移。理解 G1 是理解 ZGC 技术演进的基础。', '{"problemId": 30}'),
(27, 'RELATED_PROBLEM', 5, 'JVM 调优经验与常用参数', 'G1 的调优是面试高频：IHOP、Region 大小、并发线程数、MaxGCPauseMillis 的设置和权衡。', '{"problemId": 29}');


-- ============================================================
-- 题目 27: 线上 OOM 排查全流程 (solution_id=28)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(28, 1, 'OOM 的五种常见类型', '1. Java heap space：堆内存不足（大对象/内存泄漏）。2. GC overhead limit exceeded：GC 占用 98% 时间但回收 <2% 堆（无效 GC）。3. Metaspace：类加载过多或类泄漏。4. Direct buffer memory：堆外内存不足（NIO）。5. unable to create new native thread：线程数超系统限制（检查 -Xss 和 ulimit）。', 'P0'),
(28, 2, '标准排查流程', '1. 保留现场（-XX:+HeapDumpOnOutOfMemoryError + -XX:HeapDumpPath）。2. 用 MAT/JProfiler 分析 dump 文件：看 Dominator Tree 定位大对象、Histogram 看类实例分布、Leak Suspects 自动报告。3. 分析 GC 日志（-Xlog:gc* 或 -XX:+PrintGCDetails），看各区域使用趋势。4. 检查线程数（jstack），看是否有线程泄漏。5. 检查元空间（jstat -gc），看类加载/卸载情况。', 'P0'),
(28, 3, 'MAT（Memory Analyzer Tool）核心用法', 'Dominator Tree：找到占内存最大的对象及其持有链。Histogram：按类统计实例数和占用内存（看谁的实例异常多）。OQL：SQL 式查询对象（SELECT * FROM com.xxx.User WHERE age > 100）。Leak Suspects：自动生成泄漏嫌疑报告。对比两个 dump 文件（看哪些对象持续增长）。', 'P1'),
(28, 4, '分析 GC 日志定位问题', '关键指标：1. GC 频率（如果每分钟多次 Full GC 说明内存紧张）。2. GC 后内存回收量（回收很小说明对象都活着→内存泄漏）。3. 老年代增长趋势（持续增长不降→泄漏）。4. GC 停顿时间（用以评估延迟问题）。可使用 GCeasy（在线分析工具）或 GCViewer。', 'P1'),
(28, 5, '生产环境如何获取 dump', '1. -XX:+HeapDumpOnOutOfMemoryError（自动，OOM 时触发）。2. jmap -dump:live,format=b,file=xxx.hprof <pid>（注意 live 会触发 Full GC）。3. Arthas 的 heapdump 命令（不触发 Full GC，推荐生产使用）。4. JCMD GC.heap_dump。5. JMX MBean（HotSpotDiagnostic）。', 'P1'),
(28, 6, '内存泄漏 ≠ OOM，但内存泄漏是 OOM 主因', '内存泄漏指不再使用的对象仍被持有无法回收。常见泄漏模式：1. ThreadLocal 未 remove。2. 集合类不断 add 不 remove。3. 监听器未注销。4. 长生命对象持有短生命对象引用（如单例持有外部对象）。5. 数据库/网络连接未关闭。排查：分析 Dominator Tree 中哪些对象占据了不合理的堆比例。', 'P1');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(28, NULL, 1, 1, '线上服务突然频繁 Full GC，如何快速定位？', '线上 Full GC 应急', '不重启的情况下排查', '1. jstat -gc <pid> 1s 实时看各区域使用情况。2. top -Hp <pid> 找到 CPU 最高的线程（通常是 GC 线程），确认 GC 线程占用高。3. jmap -histo <pid> | head -20 快速看哪些对象实例最多（不需要 dump 全部对象）。4. Arthas dashboard 内存面板 + vmtool 强制 GC 测试。5. 如果 Full GC 回收很少（老年代使用率不降），大概率是内存泄漏。如果回收多但很快又满，是正常压力大需扩容。', 'medium'),
(28, NULL, 1, 2, 'GC overhead limit exceeded 和普通的 Java heap space 有什么区别？', '两种 OOM 的区别', 'GC 效率极低 vs 单纯内存不够', 'Java heap space：堆就是不够了，对象分配不出来。GC overhead limit exceeded：堆可能还有一些空间，但 GC 占用 98% 以上 CPU 时间且每次 GC 回收 <2% 的堆。这说明 JVM 在"垂死挣扎"——几乎全部 CPU 资源用来 GC 但无济于事，继续下去也无意义。本质是内存几乎都被存活对象占满，GC 无法释放有效空间。解决方案通常是排查内存泄漏或增大堆。', 'medium'),
(28, NULL, 1, 3, '如何判断是内存泄漏还是内存不够？', '泄漏 vs 容量', '观察趋势', '内存泄漏的特征：1. Full GC 后老年代使用率不降（对象都活着）。2. 老年代使用率长期持续上升（像爬坡）。3. 重启后问题暂时消失然后又出现。4. MAT 中 Dominator Tree 某个对象占了不合理比例。容量不够的特征：1. 老年代使用率随业务波动（高峰期高，低峰期降）。2. Full GC 能降下来。3. 业务正常增长导致。4. MAT 中对象分布均匀，没有异常大对象。', 'medium'),
(28, NULL, 1, 4, 'jmap dump 时为什么加 :live？不加会怎样？', 'jmap 参数细节', 'live 触发 Full GC', '加 :live：dump 前先触发一次 Full GC，只 dump 存活对象，文件更小，分析更有意义。但不适合正在提供服务的生产系统（Full GC 导致长时间 STW）。不加 live：dump 所有对象（包括可回收的），文件更大，但不会触发 Full GC。建议：生产环境先用 Arthas heapdump（不触发 Full GC）、或用 -XX:+HeapDumpOnOutOfMemoryError 等 OOM 自动触发。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(28, 'RELATED_PROBLEM', 1, 'JVM 运行时数据区域详解', 'OOM 可能发生在堆、元空间、直接内存、栈等不同区域，理解各区域是排查的前提。', '{"problemId": 21}'),
(28, 'RELATED_PROBLEM', 2, 'JVM 垃圾回收机制', '理解 GC 算法和 GC Roots 可达性分析，才能理解 MAT 分析中的 GC Root Path。', '{"problemId": 24}'),
(28, 'REAL_WORLD', 3, 'Arthas 的 heapdump 和 vmtool', 'Arthas 的 heapdump 命令基于 HotSpotDiagnostic MXBean，不会触发 Full GC。vmtool 可动态调用 forceGc。这些是生产环境的安全工具。', '{"scenario": "Arthas-OOM"}'),
(28, 'REAL_WORLD', 4, 'MAT 的 OQL 高级查询', 'OQL（Object Query Language）可以对 dump 文件进行 SQL 式查询。SELECT * FROM com.xxx WHERE xxx.xxx = 1。还可做 GROUP BY、聚合函数、路径表达式等高级分析。', '{"scenario": "MAT-OQL"}'),
(28, 'RELATED_CONCEPT', 5, '内存泄漏的代码模式', '常见 6 种：内部类持有外部类引用、各种连接（Connection/Stream）未关、集合中对象未 remove、单例持有短期对象、ThreadLocal 残留、Listener/Callback 未注销。每种都有经典的排查路径。', '{"concept": "MemoryLeakPatterns"}');


-- ============================================================
-- 题目 28: JIT 编译与逃逸分析 (solution_id=29)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(29, 1, '解释执行 vs 编译执行 vs 分层编译', '解释器：逐条解释字节码，启动快但运行慢。JIT 编译器：将热点代码编译为本地机器码（C1/C2），启动慢但运行快。分层编译（Tiered Compilation，JDK 7+）：0（解释器）→ 1（C1 无 profiling）→ 2（C1 简单 profiling）→ 3（C1 完整 profiling）→ 4（C2 激进优化）。结合两者优势。', 'P0'),
(29, 2, 'C1（Client Compiler）vs C2（Server Compiler）', 'C1：编译速度快、优化少（方法内联、常量折叠、寄存器分配等基础优化），适合 GUI/客户端。C2：编译速度慢但优化激进（逃逸分析、循环展开、分支预测、向量化等），生成代码质量高，适合服务端长时运行。JDK 8+ 默认两者都开启（分层编译）。', 'P0'),
(29, 3, '逃逸分析（Escape Analysis）', '分析对象的作用域：1. 不逃逸（方法内创建且方法结束后不可达）→ 栈上分配 + 标量替换。2. 线程逃逸（被其他线程访问）→ 需同步消除优化。3. 全局逃逸（被静态变量引用或作为返回值）→ 无法优化。栈上分配：对象在栈中分配，随方法结束自动销毁，无需 GC。标量替换：将对象拆为基本类型字段，消除对象本身。', 'P0'),
(29, 4, '方法内联（Method Inlining）', '将方法调用替换为方法体本身，消除方法调用的开销（栈帧创建、参数传递、跳转）。C2 最大内联深度 9 层，最大内联字节码 35 字节。内联是 JIT 最重要的优化，因为它使内联后的上下文暴露更多优化机会（如常量传播、死代码消除）。常见阻止内联：方法过大、虚方法（多态）、synchronized 方法。', 'P1'),
(29, 5, '锁消除（Lock Elimination）与锁粗化（Lock Coarsening）', '锁消除：JIT 判断锁对象不可能被其他线程访问时直接去掉同步代码。如 StringBuffer → StringBuilder（单线程场景）。锁粗化：频繁的加锁/解锁被合并为一次大范围的加锁。如循环体内的 synchronized 被提到循环外。', 'P1'),
(29, 6, '即时编译的触发条件', '热点代码：被多次调用的方法（-XX:CompileThreshold，默认 C1 1500 次，C2 10000 次），或多次执行的循环体（OSR - On Stack Replacement，回边计数器触发）。热点探测方式：基于方法调用计数器 + 回边计数器（HotSpot 用），基于采样（JRockit 用）。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(29, NULL, 1, 1, '逃逸分析既然这么好，为什么还要 GC？', '逃逸分析的局限', '不可能消除所有堆分配', '逃逸分析只适用于不逃逸的对象。实际开发中大量对象需要逃逸：数据库查询结果返回给调用方、RPC 响应对象、共享缓存、跨线程传递的消息对象等。逃逸分析能优化的只是"局部变量中的临时对象"——比如一个方法内部创建的中间 StringBuilder、临时的计算对象等。这些确实是高频且大量的分配，优化它们减少了 GC 压力，但不能替代 GC。', 'medium'),
(29, NULL, 1, 2, '为什么 C2 编译比 C1 慢很多？', 'C2 的开销来源', '激进优化的代价', 'C2 是积极优化的编译器，做了大量分析：1. 逃逸分析需要扫描整个方法调用链。2. 循环展开需要分析循环体和迭代次数。3. 向量化（SIMD）需要证明循环间的数据独立性。4. 内联决策需要分析调用图。5. GC 周期的 safepoint 位置规划。这些分析都需要大量计算。而 C1 只做"正确但不太快"的编译。权衡：C2 编译慢但生成代码质量高，适合长时间运行的服务器程序；如果程序生命周期短（如 CLI 工具），C2 编译时间可能比节省的执行时间还多。', 'medium'),
(29, NULL, 1, 3, 'JIT 编译会导致什么问题？', 'JIT 的负面影响', 'CodeCache 满 + 编译线程 CPU 高', '问题：1. CodeCache 满（-XX:ReservedCodeCacheSize）：编译后的机器码占满代码缓存，后续方法无法编译，退化为解释执行，系统性能骤降。2. 编译线程 CPU 过高：应用启动时大量方法被触发编译，编译线程占满 CPU，拖慢应用响应。3. 激进优化导致的"罕见路径"性能回退。4. JIT 编译的不确定性导致基准测试困难（需要预热 + 多次采样）。', 'medium'),
(29, NULL, 1, 4, '怎么观察 JIT 编译情况？', 'JIT 监控', 'PrintCompilation', '-XX:+PrintCompilation 开启编译日志，输出格式：时间戳 + 编译 ID + 编译属性（% 表示 OSR，! 表示异常处理，s 表示 synchronized）+ 编译层级 + 方法名 + 字节码大小。还可用 -XX:+UnlockDiagnosticVMOptions -XX:+PrintInlining 查看内联决策。JITWatch（开源工具）可以可视化分析编译日志，非常直观。', 'easy');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(29, 'RELATED_CONCEPT', 1, 'GraalVM：新一代 JIT 编译器', 'GraalVM 是 Oracle 开发的高性能多语言运行时，其 JIT 编译器（Graal）用 Java 编写，可作为 HotSpot C2 的替代。特点：部分求值（Partial Evaluation）、逃逸分析更激进、支持跨语言互操作。', '{"concept": "GraalVM"}'),
(29, 'JDK_SOURCE', 2, 'HotSpot C2 编译器的 Ideal Graph', 'C2 编译器使用 Sea-of-Nodes IR（中间表示），核心类 IdealGraph。优化在对 Ideal Graph 的变换中进行（GVN、循环优化、内联替换等）。', '{"classPath": "openjdk:src/hotspot/share/opto"}'),
(29, 'RELATED_CONCEPT', 3, 'AOT（Ahead-Of-Time Compilation）', 'JDK 9 引入 jaotc 做 AOT 编译，但 JDK 17 已废弃，原因是 AOT 生成的代码性能不如 JIT（JIT 能根据运行时 Profiling 数据做针对性优化）。最新的 Leyden 项目又在探索 Condensed AOT 编译。', '{"concept": "AOT-Compilation"}'),
(29, 'REAL_WORLD', 4, '基准测试的正确姿势：JMH', 'JIT 影响基准测试的准确性。JMH（Java Microbenchmark Harness）通过预热（Warmup）、fork JVM、Blackhole 防死码消除等手段，确保基准测试不受 JIT 影响。', '{"scenario": "JMH-Benchmark"}'),
(29, 'RELATED_PROBLEM', 5, 'JVM 调优经验与常用参数', 'JIT 相关的 CodeCache 大小、编译阈值、内联参数等都是 JVM 调优的重要组成部分。', '{"problemId": 29}');


-- ============================================================
-- 题目 29: JVM 调优经验与常用参数 (solution_id=30)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(30, 1, '堆内存参数设置', '-Xms（初始堆大小）和 -Xmx（最大堆大小）建议设成一样，避免堆扩容/收缩的性能开销。-Xmn 设置年轻代大小（通常为堆的 1/3 到 1/2）。-Xss 设置线程栈大小（默认 1MB，大量线程时可适当减小）。生产环境堆通常 4G-16G（32G 以下以利用压缩指针）。', 'P0'),
(30, 2, 'GC 选择策略', 'JDK 9+ 默认 G1，一般场景无需换。低延迟（<10ms）：ZGC/Shenandoah。大堆（>32G）且需可预测停顿：G1。小堆（<4G）、低 CPU：Serial/Parallel。4G-32G 通用场景：G1。关键参数：-XX:+UseG1GC、-XX:+UseZGC、-XX:MaxGCPauseMillis（G1 停顿目标）。', 'P0'),
(30, 3, 'GC 日志与监控参数', 'JDK 9+ 统一日志：-Xlog:gc*:file=gc.log:time,level,tags。JDK 8：-XX:+PrintGCDetails -XX:+PrintGCDateStamps -Xloggc:gc.log。关键监控指标：GC 频率、GC 停顿时间、GC 前后各区域大小、吞吐量（应用时间/总时间）> 99%。', 'P1'),
(30, 4, 'OOM 自动 dump 配置', '-XX:+HeapDumpOnOutOfMemoryError：OOM 时自动生成 dump。-XX:HeapDumpPath=/path/to/dump：指定 dump 路径。-XX:+ExitOnOutOfMemoryError：OOM 时 JVM 自动退出（配合 supervisor 重启）。-XX:OnOutOfMemoryError=kill -9 %p：OOM 时执行脚本。', 'P1'),
(30, 5, '元空间参数', '-XX:MetaspaceSize：触发 Metaspace GC 的初始阈值（默认约 21MB）。-XX:MaxMetaspaceSize：元空间最大大小（默认无上限，必须设置！否则可能吃光本地内存）。-XX:MinMetaspaceFreeRatio / MaxMetaspaceFreeRatio：GC 后 Metaspace 空闲比例。大量动态代理/反射的应用需要关注。', 'P1'),
(30, 6, '直接内存与线程数', '-XX:MaxDirectMemorySize：NIO 直接内存上限（默认等于 -Xmx）。线程数相关：系统内存 = 堆 + 元空间 + 线程数 * Xss + 直接内存 + 其他（代码缓存、JVM 自身等）。线程数过高导致 OOM: unable to create native thread 时，检查 ulimit -u（用户最大进程数）和系统整体内存。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(30, NULL, 1, 1, '你实际做过哪些 JVM 调优？具体讲一个案例', '面试高频：聊实战', '从监控→分析→调整→验证', '案例：线上服务频繁 Full GC，老年代使用率持续 90% 以上。1. 监控：jstat -gc 发现年轻代 GC 后存活对象直接进老年代（过早晋升），老年代 GC 频率从每天 1 次变每小时 1 次。2. 分析：dump 分析发现业务对象大且多（RPC 响应对象）。3. 调参：增大年轻代（-Xmn 从 1G → 2G），让大对象在年轻代多活几轮。增大晋升阈值（-XX:MaxTenuringThreshold 从 6 → 15）。4. 验证：年轻代 GC 后晋升对象减少，老年代增长平缓，Full GC 从每小时降到每天 1 次。这就是"年轻代不够大导致过早晋升"的典型案例。', 'medium'),
(30, NULL, 1, 2, '-Xms 和 -Xmx 为什么建议设成一样？', '堆内存参数', '避免动态扩容开销', '堆扩容和收缩需要：1. 向操作系统申请/释放内存（系统调用开销）。2. 调整 GC 中相关参数。3. 可能触发 Full GC（如扩容前空间不够）。设置一样后堆大小固定，JVM 启动时一次性申请完，避免运行时的内存调整。但容器环境需权衡：堆设太大可能浪费（容器内存有限），太小可能 OOM。JDK 12+ 的 -XX:+UseContainerSupport 配合百分比设置（-XX:MaxRAMPercentage）更灵活。', 'easy'),
(30, NULL, 1, 3, 'G1 的 MaxGCPauseMillis 设多少合适？设很小会怎样？', 'G1 调参陷阱', '太小的停顿目标不可能达到', '设太小（如 10ms）的问题：1. G1 为目标会只回收极少数 Region（每次回收很少），导致 GC 频繁触发，吞吐量下降。2. 垃圾产生速度 > 回收速度 → 老年代逐渐填满 → 最终退化为 Full GC（停顿更长！）。3. 正确做法：根据业务需求设在 100-200ms 之间（大部分 OLTP 系统可接受），让 G1 有足够的回收预算。极端低延迟场景（<10ms）应直接上 ZGC，不要为难 G1。', 'medium'),
(30, NULL, 1, 4, '上线后发现 JVM 参数配错了怎么办？能动态改吗？', '运行时参数调整', 'HotSpot 的 Dynamic Attach', '可以！1. jinfo -flag <name>=<value> <pid>：修改可管理的参数（manageable flags，如 MaxHeapFreeRatio）。2. Arthas 的 vmoption 命令：可以查看和修改 JVM 参数。3. JMX MBean：通过 JConsole/VisualVM 修改运行时参数。但注意：很多关键参数不可动态修改（如 -Xmx、-XX:+UseG1GC 等），这些需要重启。可动态修改的参数主要是 GC 策略调优参数（如 G1HeapWastePercent、CMSInitiatingOccupancyFraction 等）。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(30, 'RELATED_PROBLEM', 1, 'JVM 垃圾回收机制', '调优的基础是理解 GC 算法和分代思想，否则调参只是盲目试错。', '{"problemId": 24}'),
(30, 'RELATED_PROBLEM', 2, 'G1 垃圾收集器核心原理', 'G1 是当前默认收集器，理解其 Region 设计、Mixed GC、SATB 是调优的前提。', '{"problemId": 26}'),
(30, 'REAL_WORLD', 3, 'GCeasy：在线 GC 日志分析工具', 'GCeasy（gceasy.io）可上传 GC 日志自动生成分析报告：吞吐量、停顿时间分布、各区域使用趋势、调优建议。是 JVM 调优的辅助利器。', '{"scenario": "GCeasy"}'),
(30, 'REAL_WORLD', 4, 'Kubernetes 中的 JVM 内存配置', 'K8s 中 JVM 的 -Xmx 应稍小于 Pod 的 memory limit（留出元空间 + 直接内存 + 堆外内存的余量）。JDK 10+ 推荐 -XX:MaxRAMPercentage=75.0 代替硬编码 -Xmx，自动适应容器内存。', '{"scenario": "K8s-JVM"}'),
(30, 'RELATED_CONCEPT', 5, 'Prometheus + JMX Exporter 监控 JVM', 'Prometheus 的 JMX Exporter 可采集 JVM 指标（堆使用量、GC 次数/时间、线程数等），在 Grafana 仪表盘上可视化。长期监控趋势比一次调参更重要。', '{"concept": "JVM-Monitoring"}');


-- ============================================================
-- 题目 30: ZGC：亚毫秒级停顿的垃圾收集器 (solution_id=31)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(31, 1, '核心目标：亚毫秒级停顿', 'ZGC 将 GC 停顿控制在 1ms 以内（实际测试平均 <0.1ms），且停顿时间不随堆大小增长而增长。支持 8MB ~ 16TB 的堆大小。JDK 11 实验性引入，JDK 15 正式产品化，JDK 17+ 持续改进（支持分代 ZGC）。', 'P0'),
(31, 2, '染色指针（Colored Pointers）技术', 'ZGC 在 64 位指针中嵌入 4 位 GC 状态：Finalizable、Remapped、Marked0、Marked1。通过指针颜色标记对象的 GC 状态，而非在对象头中标记。优点：对象的状态信息直接编码在引用中，访问对象时可直接确定 GC 行为，无需单独查表。代价：只能在 64 位平台使用（目前仅支持 Linux/x64）。', 'P0'),
(31, 3, '三大并发阶段', '并发标记（Concurrent Mark）：从 GC Roots 出发并发标记存活对象。并发转移（Concurrent Relocate/Compact）：选出一组 Region 将存活对象迁移到新 Region，释放旧 Region。并发重映射（Concurrent Remap）：更新指向已迁移对象的指针（读屏障实现，下次读时自动修正指针）。', 'P0'),
(31, 4, '读屏障（Load Barrier）', 'ZGC 的核心机制。每次从堆中读取引用时，读屏障检查指针颜色：如果对象已被搬迁（remapped color 不匹配），读屏障自动更新指针到新位置。这也是 ZGC 自愈性（Self-Healing）的来源：第一次读到过期引用时自动修正，后续访问直接命中新位置。代价：每次读引用都有微小开销。', 'P1'),
(31, 5, 'NUMA 感知与多映射', 'ZGC 支持 NUMA 架构，对象分配时优先分配在当前 CPU 的本地内存上。染色指针的"多映射"（Multi-Mapping）特性使同一物理内存映射到多个虚拟地址（根据指针颜色），简化了内存管理操作。', 'P1'),
(31, 6, '分代 ZGC（JDK 21+）', 'JDK 21 引入了分代 ZGC，增加了年轻代/老年代的区分。年轻代收集更频繁但更快，老年代收集不频繁。进一步提高了吞吐量（约 10%），同时保持亚毫秒级停顿。通过 -XX:+ZGenerational 开启。', 'P2'),
(31, 7, 'ZGC vs Shenandoah', '两者都是低延迟收集器。ZGC 使用染色指针 + 读屏障，Shenandoah 使用转发指针（Brooks Pointer）+ 读写屏障。ZGC 的染色指针是多映射实现，与指针解引用可以并行；Shenandoah 需要额外内存存转发指针。通常 ZGC 在大堆场景性能更优，Shenandoah 在 x86 以外的架构（如 ARM）可用。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(31, NULL, 1, 1, 'ZGC 的染色指针用了 4 个 bit，那寻址空间会不会变小？', '染色指针的代价', '指向空间从 64 位减少到"60 位可用"', '会受限。ZGC 目前只支持 64 位 Linux（因为需要完整的 64 位地址空间和虚拟内存多映射）。4 位用于染色后，可用于寻址的有效位是 42 位（受 Linux 内核用户空间虚拟地址的实际位数限制），支持最大 16TB 堆。实际上 16TB 对绝大多数应用足够了。Windows/macOS 暂不支持 ZGC 就是因为操作系统的虚拟内存管理不支持 ZGC 需要的多映射模式。', 'medium'),
(31, NULL, 1, 2, 'ZGC 的停顿为什么能做到这么短？', 'ZGC 低延迟的秘密', '所有重活都并发', 'ZGC 的 STW 只在以下时刻：1. 初始标记（扫描线程栈，极短）。2. 再标记的极小部分（处理弱引用等）。所有标记、转移、重映射都是在并发阶段完成的。关键：转移阶段是并发的 — ZGC 在并发标记后选出需要转出的 Region，然后并发地将存活对象复制到新 Region。在此过程中，用户线程仍可正常读写（通过读屏障自动找到新位置）。不需要像 G1 那样在 Mixed GC 的 STW 中完成对象复制。', 'hard'),
(31, NULL, 1, 3, 'ZGC 的读屏障会影响性能吗？', '读屏障的代价', '会，但可接受', '读屏障是每次读引用都执行的额外指令（检查指针颜色 + 可能修复），对性能有影响。实测：纯 CPU 密集型任务吞吐量下降约 3-5%。但在 IO 密集型（大部分后端应用）场景下，GC 停顿减少带来的用户体验提升远超这 5% 的吞吐量损失。另外 JDK 21 的分代 ZGC 通过减少全局并发标记次数，弥补了部分吞吐量损失。', 'medium'),
(31, NULL, 1, 4, '什么场景适合用 ZGC？什么场景不适合？', 'ZGC 的适用场景', '延迟 vs 吞吐量', '适合：1. 延迟敏感的在线服务（API 网关、交易系统）。2. 大堆（>16GB）场景，G1 停顿不可接受。3. 响应时间 SLA <10ms 的系统。不适合：1. 批量/离线计算（吞吐量优先）。2. 小堆（<4GB）场景，Parallel GC 吞吐量更高。3. 单核/双核 CPU（ZGC 并发阶段需要额外 CPU 资源）。4. Windows/macOS 环境（目前不支持）。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(31, 'RELATED_PROBLEM', 1, 'G1 垃圾收集器核心原理', 'G1 到 ZGC 是 GC 技术从"低停顿"到"亚毫秒停顿"的演进，理解 G1 的停顿来源才能理解 ZGC 为什么更优。', '{"problemId": 26}'),
(31, 'JDK_SOURCE', 2, 'ZGC 的并发转移源码概要', 'ZGC 在 OpenJDK 中约 15000+ 行 C++ 代码（src/hotspot/share/gc/z）。核心文件：zRelocate（并发转移）、zMark（并发标记）、zAddress（染色指针操作）。', '{"classPath": "openjdk:src/hotspot/share/gc/z"}'),
(31, 'RELATED_CONCEPT', 3, 'Shenandoah GC：另一个低延迟 GC', 'Shenandoah 使用转发指针（Brooks Pointers）+ 全局读/写屏障实现并发转移。与 ZGC 的最大区别：不需要染色指针，因此支持更多平台（x86/ARM）。', '{"concept": "Shenandoah-GC"}'),
(31, 'RELATED_CONCEPT', 4, '内存屏障（Memory Barrier）vs 读屏障（Load Barrier）', '不要混淆 JMM 的内存屏障（保证可见性和有序性）和 GC 的读屏障（检查/修正指针）。前者是并发编程概念，后者是 GC 的运行时检查机制。两者都叫"屏障"但完全不同。', '{"concept": "Barrier-Comparison"}'),
(31, 'REAL_WORLD', 5, 'Azul C4：商业级无停顿 GC', 'Azul Zing JVM 的 C4 收集器（Continuously Concurrent Compacting Collector）比 ZGC 更早实现无停顿 GC（2005 年）。ZGC 的染色指针设计受 Azul C4 的 Pauseless GC 启发。', '{"scenario": "Azul-C4"}');

-- Batch 3 完成
SELECT 'Batch 3: 题目 21-30 (10道题) 补全完成' AS result;
