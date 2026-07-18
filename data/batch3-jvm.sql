USE interview_question_bank;

-- ============================
-- BATCH 3: JVM 虚拟机 (10题)
-- ============================

-- 1. JVM 内存模型（运行时数据区域）
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('JVM 运行时数据区域详解', '# JVM 运行时数据区域\n\n## 核心考点\n1. 线程共享：堆（Heap）、方法区（Method Area / 元空间）\n2. 线程私有：虚拟机栈（VM Stack）、本地方法栈、程序计数器（PC Register）\n3. 堆的结构：年轻代（Eden + S0 + S1）、老年代、字符串常量池（JDK 7 移到堆）\n4. 方法区的演变：永久代（1.7）→ 元空间 Metaspace（1.8，直接内存）\n5. 直接内存（Direct Memory）：NIO Buffer，不受 GC 管理\n\n## 期望回答时长\n6-8 分钟', 'Medium', 5, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='JVM 内存模型'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# JVM 运行时数据区域\n\n## 1. 总体架构\n\n```\n┌─────────────────────────────────────┐\n│            线程共享区                │\n│  ┌──────────┐  ┌──────────────────┐ │\n│  │   堆      │  │  方法区/元空间    │ │\n│  │ (Heap)   │  │  (Metaspace)    │ │\n│  │ - 年轻代  │  │  - 类信息        │ │\n│  │ - 老年代  │  │  - 运行时常量池   │ │\n│  │ - 字符串池│  │  - JIT 编译缓存   │ │\n│  └──────────┘  └──────────────────┘ │\n├─────────────────────────────────────┤\n│            线程私有区                │\n│  每个线程: 程序计数器 + 虚拟机栈 + 本地方法栈 │\n└─────────────────────────────────────┘\n```\n\n## 2. 堆（Heap）— GC 主战场\n\n年轻代 = Eden (80%) + Survivor0 (10%) + Survivor1 (10%)\n- 对象优先在 Eden 分配\n- 每次 Minor GC，存活对象进入 Survivor，计数器 +1\n- 计数器达到阈值（默认 15）→ 晋升老年代\n\n## 3. 方法区演变\n\n| 版本 | 实现 | 位置 | 大小 |\n|------|------|------|------|\n| JDK 1.7 | 永久代 PermGen | 堆内 | -XX:PermSize |\n| JDK 1.8+ | 元空间 Metaspace | 直接内存（Native） | -XX:MaxMetaspaceSize |\n\n**为什么要改？** 永久代大小固定、难以调优。元空间用直接内存，默认无限大，OOM 风险更可控。\n\n## 4. 字符串常量池\n\nJDK 7 从永久代移到堆——因为永久代很少 GC，大量 intern 字符串容易 OOM。', 'Java', '-', '-', 'general', 0);

SET @s_id = LAST_INSERT_ID();

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(@s_id, 1, '5 大数据区域：线程共享/私有的区分', '堆+方法区（共享），VM栈+本地栈+PC（私有）。这是面试开场必问的点', 'P0'),
(@s_id, 2, '堆分代结构：Eden/S0/S1/Old', '8:1:1 是默认比例。年轻代 Minor GC，老年代 Major/Full GC。晋升阈值默认 15', 'P1'),
(@s_id, 3, '方法区演变：永久代→元空间', 'JDK 8 改用直接内存，避免 PermGen OOM。类元数据、常量池、JIT 代码缓存都在 Metaspace', 'P1');


-- 2. 对象创建过程
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('Java 对象的创建过程（从 new 到内存分配）', '# Java 对象创建过程\n\n## 核心考点\n1. 类加载检查 → 内存分配 → 初始化零值 → 设置对象头 → 执行 init\n2. 内存分配方式：指针碰撞（Bump the Pointer）vs 空闲列表（Free List）\n3. 分配并发安全：CAS + 失败重试 / TLAB（Thread Local Allocation Buffer）\n4. 对象的内存布局：对象头（MarkWord + KlassPointer） + 实例数据 + 对齐填充\n\n## 期望回答时长\n5-7 分钟', 'Medium', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='JVM 内存模型'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# 对象创建过程\n\n## 1. 完整流程\n\n```\nnew T()\n  ├─ ① 类加载检查：检查符号引用 → 类是否加载？未加载则触发类加载\n  ├─ ② 分配内存：从堆中划分空间\n  │    ├─ 指针碰撞：堆内存规整时（Serial、ParNew）\n  │    └─ 空闲列表：堆内存不规整时（CMS 标记-清除）\n  ├─ ③ 初始化零值：所有字段设为默认值（0/null/false）\n  ├─ ④ 设置对象头：Mark Word + Klass Pointer\n  └─ ⑤ 执行 <init>：调用构造函数\n```\n\n## 2. TLAB（线程本地分配缓冲）\n\n多线程同时创建对象，通过 TLAB 避免竞争：\n- 每个线程在 Eden 预分配一小块内存（TLAB）\n- 线程在自己的 TLAB 内分配对象，不需要 CAS\n- TLAB 用完才去 Eden 重新申请\n\n## 3. 对象内存布局（64 位为例）\n\n```\n┌──────────────┐ ← 对象起始地址（8 字节对齐）\n│  Mark Word   │ 8 字节（锁信息、GC 年龄、hashCode...）\n├──────────────┤\n│ Klass Pointer│ 4/8 字节（压缩指针默认 4 字节）\n├──────────────┤\n│  实例数据     │ 基本类型、引用类型\n├──────────────┤\n│  对齐填充     │ 补齐到 8 字节的倍数\n└──────────────┘\n```', 'Java', '-', '-', 'general', 0);


-- 3. 类加载机制
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('类加载机制与双亲委派模型', '# 类加载机制\n\n## 核心考点\n1. 类加载的 5 个阶段：加载 → 验证 → 准备 → 解析 → 初始化\n2. 三类加载器：Bootstrap / Extension(Platform) / Application\n3. 双亲委派模型：为什么需要？如何打破？\n4. 打破双亲委派的案例：Tomcat、SPI、OSGi\n5. 线程上下文类加载器（TCCL）\n\n## 期望回答时长\n6-8 分钟', 'Medium', 4, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='类加载机制'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# 类加载机制\n\n## 1. 5 个阶段\n\n```\n加载 → 验证 → 准备 → 解析 → 初始化 → 使用 → 卸载\n |       |     |      |       |\n获取字节流 格式检查 分配内存 符号引用   执行 clinit\n               赋默认值 转直接引用\n```\n\n**准备阶段赋默认值**（不是代码里的赋值）：\n```java\nstatic int a = 123;  // 准备阶段：a = 0；初始化阶段：a = 123\nstatic final int b = 123;  // 准备阶段：b = 123（常量值）\n```\n\n## 2. 双亲委派模型\n\n```\nBootstrapClassLoader（加载 java.*）\n    ↑\nPlatformClassLoader（加载 javax.*）\n    ↑\nApplicationClassLoader（加载 classpath）\n    ↑（自定义类加载器）\n```\n\n**委派逻辑**：先问父加载器，父加载不了才自己加载。\n**为什么需要**：避免核心类被篡改（自己写 java.lang.String 不会被加载）。\n\n## 3. 打破双亲委派\n\n- **SPI（ServiceLoader）**：BootstrapClassLoader 需要调用 ApplicationClassLoader 加载实现类 → 用 TCCL 解决\n- **Tomcat**：每个 WebApp 有自己的 WebappClassLoader，先自己加载再委派（隔离不同应用的同名类）\n- **JDBC**：DriverManager 在 Bootstrap 中，但具体驱动在 classpath → TCCL 桥接', 'Java', '-', '-', 'general', 0);


-- 4. GC 垃圾回收（基础）
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('JVM 垃圾回收机制（可达性分析与 GC 算法）', '# GC 垃圾回收\n\n## 核心考点\n1. 两种判定方法：引用计数法（Python）vs 可达性分析（Java）\n2. GC Roots 有哪些：栈帧本地变量、静态变量、JNI 引用、活跃线程\n3. 三种基础算法：标记-清除、标记-复制、标记-整理\n4. 分代收集理论：弱分代假说、强分代假说、跨代引用假说\n5. 记忆集（Remembered Set）与卡表（Card Table）\n\n## 期望回答时长\n6-8 分钟', 'Medium', 4, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='GC 垃圾回收'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# GC 机制\n\n## 1. 可达性分析\n\nGC Roots → 引用链上的对象存活；不可达 → 可回收。\n\n**GC Roots 包括**：虚拟机栈引用的对象、静态属性引用的对象、常量引用的对象、JNI 引用的对象。\n\n## 2. 四种引用\n\n| 引用类型 | GC 行为 | 使用场景 |\n|----------|--------|----------|\n| 强引用 | 宁死也不回收 | 正常 new |\n| 软引用 | 内存不足时回收 | 缓存（图片缓存） |\n| 弱引用 | 每次 GC 都回收 | WeakHashMap、ThreadLocal |\n| 虚引用 | 任何时候都能回收 | NIO 直接内存管理 |\n\n## 3. 三种基础算法\n\n| 算法 | 过程 | 缺点 | 适用 |\n|------|------|------|------|\n| 标记-清除 | 标记存活→清除未标记 | 碎片化 | 老年代（CMS 基础） |\n| 标记-复制 | 复制存活对象到新区域→清空旧区 | 浪费一半空间 | 年轻代 |\n| 标记-整理 | 标记存活→移动到一端→清理边界外 | STW 时间长 | 老年代（SerialOld） |\n\n## 4. 分代收集\n\n- **弱分代假说**：绝大多数对象朝生夕灭 → 年轻代用复制算法\n- **强分代假说**：经过多次 GC 仍存活的对象更长寿 → 老年代用标记-清除/整理\n- **卡表**解决跨代引用：老年代修改时标记 Card Table，Minor GC 只需扫被标记的 Card', 'Java', '-', '-', 'general', 0);


-- 5. CMS 收集器
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('CMS 垃圾收集器详解', '# CMS 收集器\n\n## 核心考点\n1. CMS 四个阶段：初始标记 → 并发标记 → 重新标记 → 并发清除\n2. 两次 STW：初始标记 + 重新标记（时间短）\n3. 三色标记法：黑、灰、白；增量更新（Incremental Update）\n4. CMS 的缺点：CPU 敏感、浮动垃圾、碎片化、Concurrent Mode Failure\n5. 为什么 CMS 被 G1 取代？\n\n## 期望回答时长\n5-7 分钟', 'Hard', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='GC 垃圾回收'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# CMS 收集器\n\n## 1. 四个阶段\n\n| 阶段 | STW | 说明 |\n|------|-----|------|\n| ① 初始标记 | ✓（短） | 标记 GC Roots 直接引用的对象 |\n| ② 并发标记 | ✗ | 从 GC Roots 遍历对象图（三色标记） |\n| ③ 重新标记 | ✓（短） | 修正并发标记期间发生变化的对象 |\n| ④ 并发清除 | ✗ | 回收未标记对象 |\n\n## 2. 三色标记法\n\n- **白**：未访问（最终是垃圾）\n- **灰**：已访问但引用未扫描\n- **黑**：已访问且引用已扫描\n\n**漏标条件**（两个条件同时满足会导致误删）：\n1. 赋值器删除了灰色到白色的引用\n2. 赋值器新增了黑色到白色的引用\n\nCMS 用 **Incremental Update** 解决：黑色引用白色时记录，重新标记阶段重新扫描。\n\n## 3. CMS 的致命缺陷\n\n- **浮动垃圾**：并发清除阶段新产生的垃圾要等下一次 GC\n- **碎片化**：标记-清除不整理 → 大对象分配失败 → 触发 Full GC\n- **Concurrent Mode Failure**：并发期间老年代满了 → 退化为 Serial Old（STW 超长）\n- JDK 14 已 **Deprecated**，JDK 18 移除', 'Java', '-', '-', 'general', 0);


-- 6. G1 收集器
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('G1 垃圾收集器核心原理', '# G1 收集器\n\n## 核心考点\n1. G1 的 Region 设计（不再分连续的年轻代/老年代）\n2. 四种 Region：Eden、Survivor、Old、Humongous\n3. G1 的 GC 周期：Young GC → Mixed GC → Full GC（降级）\n4. 可预测的停顿：-XX:MaxGCPauseMillis\n5. SATB（Snapshot At The Beginning）解决并发标记\n6. 与 CMS 的对比\n\n## 期望回答时长\n6-8 分钟', 'Hard', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='GC 垃圾回收'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# G1 收集器\n\n## 1. Region 设计\n\nG1 将堆划分为大量等大小的 Region（1MB~32MB），每个 Region 可以动态扮演 Eden/Survivor/Old/Humongous。\n\n**Humongous Region**：大小超过 Region 50% 的对象，连续分配多个 Region。\n\n## 2. GC 周期\n\n```\nYoung GC → 回收 Eden + Survivor → 晋升\n    ↓\n并发标记周期 → 计算每个 Region 的"垃圾比"\n    ↓\nMixed GC → 回收年轻代 + 部分垃圾比高的老年代 Region\n    ↓\n（若回收速度跟不上分配）→ Full GC → Serial Old（STW 灾难）\n```\n\n## 3. SATB（Snapshot At The Beginning）\n\n并发标记开始前，逻辑上拍一个快照。标记期间新创建的对象默认"存活"（即使后来变成垃圾），避免了漏标问题。代价是多了部分浮动垃圾。\n\n## 4. vs CMS\n\n| 维度 | CMS | G1 |\n|------|-----|-----|\n| 内存布局 | 连续分代 | Region 化 |\n| 停顿 | 不可控 | 可设置目标（-XX:MaxGCPauseMillis） |\n| 碎片 | 严重 | 标记-复制+整理，碎片少 |\n| 适用 | 4G 以下 | 4G~64G |\n| 状态 | JDK 18 移除 | JDK 9+ 默认 |', 'Java', '-', '-', 'general', 0);


-- 7. OOM 排查
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('线上 OOM 排查全流程', '# 线上 OOM 排查\n\n## 核心考点\n1. 常见 OOM 类型：Heap OOM、Metaspace OOM、Direct Memory OOM、StackOverflow\n2. 排查工具：jmap / jstack / jstat / MAT / Arthas\n3. 如何保留现场：-XX:+HeapDumpOnOutOfMemoryError\n4. MAT 分析技巧：Dominator Tree、Leak Suspects、Histogram\n5. 常见原因：内存泄漏（ThreadLocal 未清理）、大对象（大文件读取）、GC 参数不合理\n\n## 期望回答时长\n4-5 分钟', 'Medium', 4, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='JVM 内存模型'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# OOM 排查\n\n## 1. 常见 OOM 类型\n\n| 错误信息 | 原因 | 排查方向 |\n|----------|------|----------|\n| java.lang.OutOfMemoryError: Java heap space | 堆满 | 查大对象、内存泄漏 |\n| OutOfMemoryError: Metaspace | 类太多 | 动态代理过多、Groovy eval |\n| OutOfMemoryError: Direct buffer memory | 直接内存满 | NIO 未释放 ByteBuffer |\n| StackOverflowError | 栈溢出 | 递归过深、循环依赖 toString() |\n\n## 2. 排查流程\n\n```\n① 拿到 hprof dump 文件（-XX:+HeapDumpOnOutOfMemoryError）\n② MAT 打开 → Dominator Tree 找最大对象\n③ 追踪 GC Root → 找到泄漏引用链\n④ 定位代码 → 修复\n```\n\n## 3. JVM 参数建议\n\n```bash\n-XX:+HeapDumpOnOutOfMemoryError           # OOM 时自动 dump\n-XX:HeapDumpPath=/opt/dumps/              # dump 保存路径\n-XX:+ExitOnOutOfMemoryError               # OOM 时自动退出（配合 K8s 重启）\n-XX:ErrorFile=/opt/logs/hs_err_%p.log     # 致命错误日志\n```', 'Java', '-', '-', 'general', 0);


-- 8. JIT 编译与逃逸分析
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('JIT 编译与逃逸分析', '# JIT 编译优化\n\n## 核心考点\n1. 解释执行 vs 编译执行：C1（Client Compiler）、C2（Server Compiler）\n2. 分层编译：0~4 级，热点代码逐步升级\n3. 逃逸分析：方法逃逸、线程逃逸\n4. 基于逃逸分析的优化：栈上分配、标量替换、同步消除\n5. -XX:+PrintCompilation 查看编译日志\n\n## 期望回答时长\n4-5 分钟', 'Medium', 2, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) SELECT @p_id, id FROM t_tag WHERE name IN ('JVM 内存模型', 'GC 垃圾回收');

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# JIT 编译\n\n## 1. 分层编译\n\n| 层级 | 编译器 | 特点 |\n|------|--------|------|\n| 0 | 解释器 | 启动快 |\n| 1 | C1（无 profiling） | 简单快速编译 |\n| 2 | C1（有限 profiling） | 收集方法调用/回边计数 |\n| 3 | C1（完全 profiling） | 用于 C2 的决策数据 |\n| 4 | C2 | 深度优化（内联、循环展开、逃逸分析） |\n\n## 2. 逃逸分析\n\n```java\n// 未逃逸：对象不会离开方法\nvoid foo() { Point p = new Point(1, 2); ... }  // 可以在栈上分配甚至标量替换\n\n// 逃逸：对象返回给调用者\nPoint foo() { return new Point(1, 2); }  // 必须堆分配\n```\n\n**基于逃逸分析的优化**：\n- **栈上分配**：未逃逸对象直接在栈帧分配，随方法结束自动销毁（无 GC 压力）\n- **标量替换**：对象拆成基本类型字段，直接存在寄存器/栈上\n- **同步消除**：未逃逸对象的 synchronized 可去掉', 'Java', '-', '-', 'general', 0);


-- 9. JVM 调优实战
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('JVM 调优经验与常用参数', '# JVM 调优\n\n## 核心考点\n1. 核心参数：-Xms/-Xmx/-Xmn/-Xss/-XX:MaxMetaspaceSize\n2. GC 组合：UseSerialGC / UseParallelGC / UseConcMarkSweepGC / UseG1GC\n3. GC 日志解读：-Xlog:gc* 格式分析\n4. 常见问题：YGC 频繁、Full GC 频繁、STW 时间长\n5. 调优策略：先调吞吐量，再调延迟\n\n## 期望回答时长\n4-5 分钟', 'Medium', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) SELECT @p_id, id FROM t_tag WHERE name='GC 垃圾回收';

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# JVM 调优\n\n## 1. 核心参数\n\n```bash\n-Xms4g -Xmx4g              # 堆初始/最大（建议设一样避免扩容）\n-Xmn2g                      # 年轻代大小\n-Xss256k                    # 线程栈大小\n-XX:MaxMetaspaceSize=256m  # 元空间上限\n-XX:MaxDirectMemorySize=1g # 直接内存上限\n-XX:+UseG1GC               # 使用 G1\n-XX:MaxGCPauseMillis=200   # 目标停顿时间\n```\n\n## 2. GC 日志分析\n\n```bash\n-Xlog:gc*=info:file=/opt/logs/gc.log:time,uptime:filecount=10,filesize=100M\n```\n\n解读 GC 日志：关注 GC 频率（如果 YGC 每秒好几次 → 调大年轻代）、单次停顿时间（> 200ms 需关注）、晋升失败（Promotion Failed → 调大 Survivor/Old）。\n\n## 3. 常见问题\n\n| 问题 | 可能原因 | 解决 |\n|------|----------|------|\n| YGC 频繁 | 年轻代太小 | -Xmn 调大 |\n| Full GC 频繁 | 老年代太小/内存泄漏 | 调大 -Xmx / 查泄漏 |\n| STW 很长 | Full GC 触发 | 避免 Full GC、换 G1/ZGC |\n| CPU 飙高 | GC 线程太多 | 减少 -XX:ParallelGCThreads |', 'Java', '-', '-', 'general', 0);


-- 10. ZGC 简介
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('ZGC：亚毫秒级停顿的垃圾收集器', '# ZGC 简介\n\n## 核心考点\n1. ZGC 的目标：停顿 < 1ms，堆大小 8MB~16TB\n2. 着色指针（Colored Pointer）：在 64 位指针中嵌入元数据\n3. 读屏障（Load Barrier）：ZGC 的关键技术，GC 与用户线程并发\n4. 不分代（JDK 21 之前）→ JDK 21 引入分代 ZGC\n5. 适用场景：超低延迟、超大堆\n\n## 期望回答时长\n3-4 分钟', 'Hard', 2, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='GC 垃圾回收'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# ZGC\n\n## 1. 核心特点\n\n- **目标**：停顿时间 < 1ms（不是 10ms，是 1ms！）\n- **堆大小**：8MB ~ 16TB\n- **并发**：几乎所有阶段都是并发的（标记、转移、重定位）\n- **NUMA 感知**：对大内存多节点的优化\n\n## 2. 着色指针\n\nZGC 在 64 位指针的高位嵌入元数据，彩色指针存储 GC 状态：Finalizable、Remapped、Marked1、Marked0。\n\n**缺点**：64 位指针的有效寻址空间被压缩到 ~42 位（4TB），但这已经够大了。\n\n## 3. 读屏障\n\n当访问一个被移动过的对象时，读屏障会自动修正引用（Self-Healing），将旧引用更新为新位置。下一次访问就直接是新地址了。\n\n## 4. vs G1\n\n| 维度 | G1 | ZGC |\n|------|-----|-----|\n| 停顿 | 可控（毫秒级） | 亚毫秒级 |\n| 堆大小 | 4~64G（最佳） | 超大堆 |\n| 内存开销 | 较小 | 着色指针 + 读屏障有额外开销 |\n| 成熟度 | JDK 9+ 默认 | JDK 11+ 实验、JDK 15+ 生产 |', 'Java', '-', '-', 'general', 0);


SELECT 'Batch 3: JVM 10 题导入完成!' AS message;
