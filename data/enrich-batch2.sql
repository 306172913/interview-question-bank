USE interview_question_bank;

-- ============================================================
-- Batch 2: 题目 11-20 并发编程
-- 包含: synchronized, volatile, AQS, 线程池, ThreadLocal,
--       ReentrantLock, CAS/原子类, 同步工具类, CompletableFuture, ForkJoinPool
-- ============================================================

-- ============================================================
-- 题目 11: synchronized 关键字底层原理 (solution_id=12)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(12, 1, '三种使用形式与锁对象', '1. 普通方法：锁当前实例 this。2. 静态方法：锁 Class 对象(Xxx.class)。3. 同步代码块：锁括号内指定对象。注意：普通方法和静态方法的锁对象不同，不会互斥。', 'P0'),
(12, 2, '对象头（Mark Word）与锁状态', '每个 Java 对象头中的 Mark Word 记录锁信息。锁状态从低到高：无锁 → 偏向锁 → 轻量级锁 → 重量级锁（不可逆，只能升级不能降级）。Mark Word 在不同锁状态下存储不同内容（线程 ID、锁记录指针、monitor 指针等）。', 'P0'),
(12, 3, '偏向锁：单线程场景优化', '当锁总是被同一线程获取时，JVM 在 Mark Word 记录该线程 ID（CAS 设置），后续同一线程获取锁无需任何同步操作。偏向锁在有竞争时撤销（需 safepoint 停顿），撤销代价高，JDK 15+ 默认关闭。', 'P0'),
(12, 4, '轻量级锁：自旋 CAS 竞争', '在线程栈中创建 Lock Record，通过 CAS 尝试将 Mark Word 替换为指向 Lock Record 的指针。成功则获取轻量级锁；失败则自旋重试（自适应自旋）。自旋失败次数超阈值或竞争激烈时膨胀为重量级锁。', 'P1'),
(12, 5, '重量级锁：操作系统 mutex', '依赖 ObjectMonitor（C++ 对象）实现，包含 _owner（持有线程）、_EntryList（竞争队列）、_WaitSet（等待队列）。未抢到锁的线程进入 _EntryList 阻塞（BLOCKED 状态），调用 wait() 的线程进入 _WaitSet（WAITING 状态）。涉及用户态到内核态切换，开销大。', 'P1'),
(12, 6, 'synchronized vs ReentrantLock', 'synchronized 是 JVM 层面内置锁，自动释放，不可中断，非公平。ReentrantLock 是 API 层面锁，必须手动 unlock()（finally 中），可中断、可超时、可公平、支持 Condition 多条件等待。JDK 6+ synchronized 性能已大幅优化，简单场景首选。', 'P1'),
(12, 7, '锁升级的详细流程', '无锁 → 偏向锁（-XX:+UseBiasedLocking）→ 轻量级锁（CAS 自旋）→ 重量级锁（monitor）。注意锁升级不可逆。轻量级锁释放时如果发现 Mark Word 仍指向自己的 Lock Record 则直接 CAS 恢复（无竞争），如果已膨胀则走重量级锁释放流程。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(12, NULL, 1, 1, 'synchronized 锁升级时说不可降级是真的吗？', '深入理解锁降级', '考虑 safepoint 和批量操作', '常规情况下不可降级。但有一个特殊场景：当 JVM 进入 safepoint（如 GC）时，如果发现偏向锁没有竞争，可能会批量撤销偏向锁（bulk revoke），这实际上是降级。另外，批量重偏向（bulk rebias）机制允许将偏向锁的偏向线程 ID 改为另一个线程，这也是一种降级形式。所以"不可降级"是一个简化的说法，实际上 JVM 在 safepoint 时有降级操作。', 'hard'),
(12, NULL, 1, 2, '为什么 JDK 15 默认关闭了偏向锁？', '偏向锁的退场', '高并发下偏向锁的撤销代价', '偏向锁的设计初衷是优化单线程重复获取锁的场景（如 Vector/Hashtable 遗留代码）。但现代应用大量使用非阻塞算法和 ConcurrentHashMap，实际场景中偏向锁的优势减弱。更关键的是，偏向锁的撤销需要在 safepoint 进行，导致所有线程暂停，STM（Stop-The-Moment）时间增加。在高并发、锁竞争频繁的场景，偏向锁反而增加了开销。JDK 15 通过 JEP 374 默认禁用偏向锁，JDK 21 已将其标记为废弃。', 'medium'),
(12, NULL, 1, 3, 'synchronized 修饰普通方法和静态方法同时被调用会互斥吗？', '锁对象的本质', '锁的是不同对象', '不会互斥。普通方法锁的是 this 实例，静态方法锁的是 Xxx.class 对象。两个是不同的锁对象，互不影响。常见错误：一个类中同时有 synchronized 普通方法和 synchronized 静态方法，认为它们共享同一把锁，这是不对的。如果需要互斥，应该使用同一个锁对象，如 synchronized(Xxx.class) 或单例锁对象。', 'easy'),
(12, NULL, 1, 4, 'wait() 和 sleep() 的区别？', '线程状态转换', '锁释放、线程状态、唤醒机制', '核心区别：1. wait() 是 Object 方法，sleep() 是 Thread 静态方法。2. wait() 释放锁，sleep() 不释放锁（抱着锁睡觉）。3. wait() 在 synchronized 块中调用，sleep() 可在任意位置。4. wait() 通过 notify/notifyAll 唤醒，sleep() 到时间自动醒或 interrupt 打断。5. 线程状态：wait() 使线程进入 WAITING/TIMED_WAITING，sleep() 进入 TIMED_WAITING。', 'easy'),
(12, NULL, 1, 5, 'notify 和 notifyAll 怎么选择？', '等待通知机制', '避免信号丢失', '优先使用 notifyAll。原因是 notify 随机唤醒一个等待线程，如果唤醒的线程不是"对的人"（条件不满足），其他满足条件的线程可能永远等不到通知（信号丢失 / lost notification）。notifyAll 唤醒所有线程，它们各自检查条件，不满足的继续等待。仅在所有等待线程条件完全相同且只需一个被唤醒时可用 notify（如生产者-消费者中生产和消费条件互斥）。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(12, 'RELATED_PROBLEM', 1, 'ReentrantLock 与 Condition 原理', 'synchronized 的直接对手，从 API 层面理解锁的可重入、可中断、公平性等特性。', '{"problemId": 16}'),
(12, 'JDK_SOURCE', 2, 'OpenJDK 的 ObjectMonitor 源码', 'ObjectMonitor 是重量级锁的核心实现（C++），包含 _owner、_EntryList、_WaitSet、_recursions（可重入计数）等字段。理解 ObjectMonitor 是理解 wait/notify 的基础。', '{"classPath": "openjdk:src/hotspot/share/runtime/objectMonitor.hpp"}'),
(12, 'RELATED_CONCEPT', 3, 'Java 内存模型（JMM）中的 Monitor', 'JMM 规定：释放锁（unlock）前必须将工作内存中的数据写回主内存；获取锁（lock）后必须从主内存读取最新数据。这是 synchronized 保证可见性的 JMM 理论基础。', '{"concept": "JMM-Monitor"}'),
(12, 'RELATED_CONCEPT', 4, '锁消除与锁粗化（JIT 优化）', '锁消除：JIT 判断锁对象不可能被其他线程访问时直接消除锁（如 StringBuffer 在单线程中）。锁粗化：频繁的加锁解锁被合并为一次大范围的加锁（如循环中的 synchronized 被提到循环外）。', '{"concept": "Lock-Elimination-Coarsening"}'),
(12, 'REAL_WORLD', 5, 'synchronized 在 Spring 中的注意事项', 'Spring 的 @Transactional 和 synchronized 同时使用时，synchronized 锁的是代理对象的调用，事务提交在 synchronized 释放锁之后。可能导致线程 A 释放锁后线程 B 读到了未提交的数据。解决方案：将事务和锁分离，或在 Controller 层加锁。', '{"scenario": "Spring-Transaction-Lock"}');


-- ============================================================
-- 题目 12: volatile 关键字的原理与使用场景 (solution_id=13)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(13, 1, '两大核心作用：可见性 + 禁止指令重排', '可见性：volatile 变量的写立即刷新到主内存，读直接从主内存读（跳过 CPU 缓存）。禁止重排：通过内存屏障阻止 JIT/CPU 将 volatile 变量前后的指令重排序。', 'P0'),
(13, 2, '内存屏障（Memory Barrier）', 'volatile 写前插入 StoreStore 屏障（禁止前面的普通写与 volatile 写重排），写后插入 StoreLoad 屏障（禁止 volatile 写与后面的普通读重排）。volatile 读后插入 LoadLoad 屏障和 LoadStore 屏障。StoreLoad 是最重的屏障，在所有 CPU 上都有开销。', 'P0'),
(13, 3, '不保证原子性', 'volatile 不能保证复合操作的原子性。i++（读-改-写）即使 i 是 volatile，多线程下仍可能丢失更新。需要原子性时使用 synchronized、Lock 或 AtomicXxx 类。', 'P0'),
(13, 4, 'DCL（双重检查锁定）单例模式', '经典的单例 DCL 实现必须用 volatile 修饰 instance：private static volatile Singleton instance。volatile 禁止指令重排，防止其他线程看到"半初始化"的对象（已分配内存但构造未完成）。', 'P1'),
(13, 5, 'Happens-Before 规则', 'volatile 写 happens-before 后续的 volatile 读。即线程 A 写 volatile 变量后，线程 B 读同一个 volatile 变量时，A 写之前的所有操作对 B 可见。这是 JMM 保证。', 'P1'),
(13, 6, 'volatile 的使用场景', '1. 状态标志位（如 running flag 控制线程退出）。2. DCL 单例。3. 独立观察（如定期发布不可变对象引用）。4. AQS 的 state 字段用 volatile 修饰保证状态可见。不适合场景：需要原子性的计数、需要互斥保护的复合操作。', 'P1');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(13, NULL, 1, 1, 'volatile 为什么不能保证 i++ 的原子性？从字节码层面解释', '深入理解 volatile 的局限', 'i++ 是多个字节码指令', 'i++ 在字节码层面分解为：1. getfield/getstatic（读 i 值）。2. iconst_1 / iadd（加 1）。3. putfield/putstatic（写回 i）。volatile 只保证第 1 步读到最新值、第 3 步写回立即可见，但无法阻止线程交错执行：线程 A 读(0) → 线程 B 读(0) → A 写(1) → B 写(1)，最终值仍是 1 而非 2。这是典型的 read-modify-write 竞态条件。解决方案：AtomicInteger.incrementAndGet()（底层用 CAS 循环）或 synchronized。', 'medium'),
(13, NULL, 1, 2, 'DCL 单例不加 volatile 真的会有问题吗？', '深入 DCL 的指令重排问题', 'new 操作不是原子的', '会有问题。new Singleton() 在底层分为三步：1. 分配内存空间。2. 执行构造方法初始化对象。3. 将引用指向内存空间。步骤 2 和 3 可能被重排（因为无数据依赖），导致其他线程在步骤 3 执行后、步骤 2 执行前读到 instance != null，从而获取一个未初始化完成的对象。volatile 在 instance 写之后插入 StoreLoad 屏障，禁止步骤 2 和 3 重排。实测：在百万次并发调用下，无 volatile 的 DCL 约有 0.1%-0.5% 概率读到半初始化对象。', 'hard'),
(13, NULL, 1, 3, 'volatile 和 AtomicInteger 有什么区别？', '可见性 vs 原子性', '使用场景不同', '1. volatile 只保证可见性和禁止重排，不保证原子性；AtomicInteger 通过 CAS 保证原子性（以及 volatile 的可见性）。2. 性能：volatile 读≈普通变量读（无锁），AtomicInteger 的 CAS 操作有自旋开销但远小于锁。3. 使用场景：简单标志位用 volatile；需要原子递增/递减/更新用 AtomicInteger。4. 实现关系：AtomicInteger 内部的 value 字段是 volatile int，它用 volatile 保证可见性后用 CAS 保证原子性。', 'medium'),
(13, NULL, 1, 4, '为什么 volatile 不能替代锁？', '理解两者的本质区别', '互斥 vs 非互斥', '锁的本质是互斥（Mutual Exclusion），一次只有一个线程进入临界区，保证了复合操作的原子性。volatile 不提供互斥，多个线程可以同时读写 volatile 变量。因此任何需要"先读后写"、"先检查后执行"的逻辑都不能只用 volatile。总结：需要互斥 + 原子性用锁，只需要可见性用 volatile。', 'easy');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(13, 'RELATED_PROBLEM', 1, 'synchronized 关键字底层原理', 'synchronized 同时保证原子性+可见性+有序性；volatile 只保证可见性+有序性。对比理解 Java 的内存可见性保障机制。', '{"problemId": 11}'),
(13, 'RELATED_CONCEPT', 2, 'JMM 的 8 条 Happens-Before 规则', '程序次序、volatile、锁、线程启动/终止、中断、终结器等 8 条规则构建了 Java 内存模型的可见性保证体系。', '{"concept": "JMM-HappensBefore"}'),
(13, 'JDK_SOURCE', 3, 'Unsafe.putOrderedObject vs volatile 写', 'putOrderedObject 是"廉价 volatile 写"，仅保证写不被重排（StoreStore 屏障），不保证对其他线程立即可见（无 StoreLoad 屏障）。用于某些乐观锁场景（如 ConcurrentHashMap 的扩容）。', '{"classPath": "sun.misc.Unsafe", "keyMethod": "putOrderedObject()"}'),
(13, 'RELATED_CONCEPT', 4, 'CPU 缓存一致性协议（MESI）', 'volatile 的硬件基础是 MESI 协议和总线嗅探。当 CPU 写 volatile 变量时，通过 lock 前缀指令使其他 CPU 的缓存行失效，强制从主内存读取。', '{"concept": "MESI-Protocol"}'),
(13, 'RELATED_PROBLEM', 5, 'CAS 原理与原子类', 'AtomicXxx 类的 value 字段用 volatile 修饰保证可见性，再用 Unsafe.CAS 操作保证原子性。volatile + CAS = 无锁并发的基础。', '{"problemId": 17}');


-- ============================================================
-- 题目 13: AQS（AbstractQueuedSynchronizer）框架原理 (solution_id=14)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(14, 1, '核心三要素：state + CLH 队列 + 模板方法', 'state：volatile int 表示同步状态（如锁的持有计数）。CLH 队列：FIFO 双向链表，存放等待获取锁的线程。模板方法：tryAcquire/tryRelease 由子类实现，acquire/release 由 AQS 提供骨架。', 'P0'),
(14, 2, '独占模式 vs 共享模式', '独占（Exclusive）：只有一个线程能获取锁（ReentrantLock 的 tryAcquire-tryRelease）。共享（Shared）：多个线程可同时获取（Semaphore 的 tryAcquireShared-tryReleaseShared，CountDownLatch 也用共享模式）。ReentrantReadWriteLock 同时使用两种模式：读锁共享，写锁独占。', 'P0'),
(14, 3, 'CLH 变体队列：双向链表 + 自旋 + 阻塞', 'AQS 的 CLH 队列是原始 CLH 锁的变体。节点有 SIGNAL、CANCELLED、CONDITION、PROPAGATE 四种状态。前驱节点为 SIGNAL 时后继进入阻塞（park）；前驱取消时跳过。独占模式只唤醒后继一个节点，共享模式传播式唤醒多个。', 'P0'),
(14, 4, 'acquire 方法的完整流程', '1. tryAcquire（快速尝试一次，成功直接返回）。2. addWaiter（CAS 将当前线程包装成 Node 加入队尾，死循环确保成功）。3. acquireQueued（自旋/阻塞：前驱是 head 则再尝试获取，失败则判断是否应 park，park 等待唤醒）。线程被唤醒后继续自旋直到获取锁。', 'P1'),
(14, 5, 'Condition 条件队列', 'ConditionObject 是 AQS 的内部类，实现了 Condition 接口。每个 Condition 维护一个单向的条件等待队列。await() 将线程从 CLH 同步队列移到条件队列并 park；signal() 将条件队列头节点移回 CLH 同步队列。Condition 的唤醒是精确的（只唤醒一个），不同于 Object.notifyAll。', 'P1'),
(14, 6, 'AQS 的公平性实现', '公平锁的 tryAcquire：先检查 CLH 队列中是否有前驱节点在等待（hasQueuedPredecessors），有则直接返回 false 进入排队。非公平锁的 tryAcquire：不管队列直接 CAS 抢锁。非公平锁吞吐量更高（减少线程切换），但可能导致队列中的线程饥饿。', 'P1'),
(14, 7, 'AQS 的实际应用', 'JUC 中几乎所有同步工具都基于 AQS：ReentrantLock（独占）、Semaphore（共享）、CountDownLatch（共享）、ReentrantReadWriteLock（独占+共享）、CyclicBarrier（用 ReentrantLock+Condition，不直接用 AQS）、ThreadPoolExecutor.Worker。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(14, NULL, 1, 1, 'AQS 中为什么用 CLH 队列的变体而不是直接用 CLH 锁？', 'CLH 队列的演进', '原始 CLH 是自旋在前驱节点上的', '原始 CLH 锁（Craig, Landin, and Hagersten）每个节点自旋在前驱节点的状态标志上，所有线程都在自旋，CPU 开销大。AQS 的改进：1. 前驱为 SIGNAL 时后继线程 park 阻塞而非自旋（减少 CPU 空转）。2. 双向链表方便在取消、超时、中断时安全移除节点。3. 共享模式的传播唤醒机制在原始 CLH 中不存在。核心改进是"自旋变阻塞"，适应 Java 线程模型。', 'hard'),
(14, NULL, 1, 2, 'AQS 的 state 为什么是 int 类型？容量够吗？', 'state 的设计考量', '32位足够 + 高低位拆分', 'int 32 位足够绝大多数场景。ReentrantLock 的 state 记录重入次数（递归调用有限，不会溢出）。Semaphore 的许可数不会超过 int 范围。特别的：ReentrantReadWriteLock 将 int 拆分为高 16 位（读锁计数）和低 16 位（写锁计数），充分利用 32 位。若需要 long，StampedLock 使用单独的 long state。', 'medium'),
(14, NULL, 1, 3, 'AQS 队列中的 cancelled 节点是如何处理的？', '节点取消的边界处理', '等待超时或中断时会取消', '当线程等待超时或被中断时，节点状态设为 CANCELLED。acquireQueued 中如果前驱被取消，循环向前跳过取消节点（通过 prev 指针）。shouldParkAfterFailedAcquire 方法负责清理取消的前驱。如果取消的节点是头节点的后继，会唤醒下一个有效节点。大量取消会导致队列中出现连续的取消节点，但 GC 前驱机制能保证它们逐步被清理。', 'medium'),
(14, NULL, 1, 4, '为什么 CyclicBarrier 不用 AQS 而用 ReentrantLock+Condition？', '同步工具的实现选择', 'CyclicBarrier 的需求不同', 'CyclicBarrier 的核心是：所有线程到达屏障点后一起继续执行。如果用 AQS 的共享模式实现，需要等待所有线程调用 tryAcquireShared 成功后才一起释放，但 AQS 的共享模式无法方便地实现"全部到达后重置"的语义。用 ReentrantLock + Condition 更直观：每个线程到达后 count--，最后一个线程 signalAll。而且 CyclicBarrier 需要支持 broken 状态和回调（barrierAction），用高级 API 实现更灵活。CountDownLatch 用 AQS 是因为语义简单：count 到 0 就永久释放。', 'hard'),
(14, NULL, 1, 5, '如何用 AQS 实现一个简单的互斥锁？', '动手实践', '实现 tryAcquire 和 tryRelease', 'class SimpleLock { private final Sync sync = new Sync(); static class Sync extends AbstractQueuedSynchronizer { protected boolean tryAcquire(int arg) { return compareAndSetState(0, 1); } protected boolean tryRelease(int arg) { setState(0); return true; } } void lock() { sync.acquire(1); } void unlock() { sync.release(1); } } 核心只要两行：CAS 从 0 到 1（获取），setState(0)（释放）。AQS 框架帮你处理了排队、阻塞、唤醒。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(14, 'RELATED_PROBLEM', 1, 'ReentrantLock 与 Condition 原理', 'ReentrantLock 是 AQS 在独占模式下的标准实现，通过内部类 Sync 继承 AQS。', '{"problemId": 16}'),
(14, 'JDK_SOURCE', 2, 'AQS.acquire 方法源码分析', 'acquire 实现了模板方法模式的骨架：tryAcquire → addWaiter → acquireQueued。每个方法内部精细处理了 CAS、自旋、park、中断等逻辑，约 200 行却支撑了整个 JUC 体系。', '{"classPath": "java.util.concurrent.locks.AbstractQueuedSynchronizer", "keyMethod": "acquire()"}'),
(14, 'RELATED_PROBLEM', 3, '线程池原理与核心参数', '线程池的 Worker 线程也使用 AQS 实现了一个简单的互斥锁，用于标识线程的空闲/运行状态。', '{"problemId": 14}'),
(14, 'RELATED_CONCEPT', 4, 'CLH 锁与 MCS 锁', 'CLH 锁和 MCS 锁是两种经典的队列自旋锁。CLH 自旋在前驱节点上（适合缓存一致性 NUMA 架构），MCS 自旋在自己的节点上（适合普通 SMP）。AQS 的队列是 CLH 变体。', '{"concept": "CLH-MCS-Locks"}'),
(14, 'REAL_WORLD', 5, 'Semaphore 在限流中的应用', 'Semaphore（AQS 共享模式）常用于资源池限制和 API 限流。Nginx、Hystrix、Sentinel 等框架的限流思想与 Semaphore 类似：预分配许可，用完等待。', '{"scenario": "RateLimiting"}');


-- ============================================================
-- 题目 14: 线程池原理与核心参数 (solution_id=15)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(15, 1, '七个核心参数', 'corePoolSize（核心线程数）、maximumPoolSize（最大线程数）、keepAliveTime（空闲存活时间）、unit（时间单位）、workQueue（阻塞队列）、threadFactory（线程工厂）、handler（拒绝策略）。', 'P0'),
(15, 2, '线程池执行流程', '新任务提交 → 1. 核心线程未满？创建核心线程执行。2. 核心线程满 → 放入阻塞队列。3. 队列满 → 创建非核心线程（最多到 maximumPoolSize）。4. 线程池满且队列满 → 执行拒绝策略。关键：队列满之前不会创建非核心线程！', 'P0'),
(15, 3, '四种标准拒绝策略', 'AbortPolicy（抛 RejectedExecutionException，默认）、CallerRunsPolicy（由提交任务的线程自己执行）、DiscardPolicy（静默丢弃新任务）、DiscardOldestPolicy（丢弃队列头部最旧任务再重试提交）。生产环境建议用 CallerRunsPolicy 配合监控。', 'P0'),
(15, 4, '常用的阻塞队列类型', 'SynchronousQueue（不存任务，直接交付给线程，适合 CachedThreadPool）、LinkedBlockingQueue（无界，慎用！可能导致 OOM）、ArrayBlockingQueue（有界，推荐生产使用）、DelayQueue（延迟队列，用于 ScheduledThreadPoolExecutor 的变体实现）。', 'P1'),
(15, 5, '四种预定义线程池的缺陷', 'FixedThreadPool：无界队列（LinkedBlockingQueue），可能 OOM。CachedThreadPool：最大线程数为 Integer.MAX_VALUE，线程爆炸。ScheduledThreadPool：最大线程数为 Integer.MAX_VALUE。SingleThreadExecutor：同 FixedThreadPool。阿里规范强制要求通过 ThreadPoolExecutor 构造创建线程池。', 'P1'),
(15, 6, 'Worker 线程的实现', 'Worker 继承 AQS 实现简单互斥锁（state: 0=空闲, 1=运行中），并实现 Runnable。runWorker 方法循环从队列取任务（getTask），取到则执行（调用 task.run()），取不到（超时或 shutdown）则退出。', 'P1'),
(15, 7, '线程池参数设置经验', 'CPU 密集型：corePoolSize = N+1（N=CPU 核数）。IO 密集型：corePoolSize = 2N 或 N*(1+阻塞时间/计算时间)。混合型任务应拆分为两个线程池分别处理。所有新建线程池必须监控队列长度、拒绝次数、活跃线程数。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(15, NULL, 1, 1, '线程池的线程是如何保持存活并复用的？', '深入 runWorker 方法', '看 getTask 的阻塞与超时', 'runWorker 通过 while 循环不断调用 getTask() 获取任务。getTask 内部：1. 若当前线程数 <= corePoolSize，用 workQueue.take() 阻塞等待（无限等待，保持线程存活）。2. 若当前线程数 > corePoolSize，用 workQueue.poll(keepAliveTime, unit) 超时等待，超时则返回 null 使 Worker 退出循环，线程终结。所以核心线程靠 take() 永久阻塞存活，非核心线程靠 poll 超时自动销毁。', 'medium'),
(15, NULL, 1, 2, '如何正确关闭线程池？', 'shutdown vs shutdownNow', '优雅关闭的流程', 'shutdown()：不再接受新任务，但已提交的任务（包括队列中等待的）会执行完。状态变为 SHUTDOWN。shutdownNow()：尝试中断正在执行的任务（Thread.interrupt），返回未执行的任务列表，状态变为 STOP。最佳实践：先 shutdown()，然后 awaitTermination(timeout) 等待完成，超时后调用 shutdownNow() 强制中断，最后再 awaitTermination。注意：shutdownNow 不一定能终止任务（取决于任务是否响应中断）。', 'medium'),
(15, NULL, 1, 3, 'execute 和 submit 的区别？', '方法对比', '返回值、异常处理', 'execute(Runnable) 无返回值，异常由 UncaughtExceptionHandler 处理（默认打印到 stderr）。submit(Callable/Runnable) 返回 Future，异常被封装在 Future 中，调用 Future.get() 时抛出 ExecutionException。因此 submit 提交的任务如果不用 get() 取返回值，异常会被"吃掉"——这是一个常见坑。', 'easy'),
(15, NULL, 1, 4, '线程池队列中堆积了大量任务怎么办？', '线上问题排查', '分场景分析', '排查步骤：1. 确认任务积压原因：下游变慢？流量突增？死锁？2. 短期措施：临时扩大线程池参数（动态调整，可用配置中心），或用 CallerRunsPolicy 让调用方分担执行压力（减缓入队速度）。3. 长期方案：任务队列设置合理容量上限（ArrayBlockingQueue），配备完善的拒绝策略监控告警；隔离不同业务的任务线程池（Hystrix/Sentinel 线程池隔离）；考虑背压（Reactive Streams）。', 'hard'),
(15, NULL, 1, 5, '线程池中的线程发生异常会怎样？', '异常处理机制', '线程消失+异常被吞', '1. Worker 的 runWorker 中有 try-finally：任务抛异常 → 调用 afterExecute 钩子 → finally 中 Worker 退出 → 线程销毁。2. 异常不会传播到提交者（除非用 submit 返回的 Future.get()）。3. 线程池会创建一个新线程来补充（保证 corePoolSize）。4. 建议：任务内部做 try-catch，或在 afterExecute 中记录异常。如果大量线程因异常退出和重建，会有性能开销。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(15, 'JDK_SOURCE', 1, 'ThreadPoolExecutor.runWorker 源码', 'runWorker 是整个线程池的核心运行回路，约 50 行关键代码。实现了 beforeExecute → task.run() → afterExecute 的模板方法，以及异常处理和 Worker 退出逻辑。', '{"classPath": "java.util.concurrent.ThreadPoolExecutor", "keyMethod": "runWorker()"}'),
(15, 'RELATED_PROBLEM', 2, 'ForkJoinPool 与工作窃取算法', 'ForkJoinPool 是另一种线程池架构，使用工作窃取（work-stealing）算法，适合递归分治任务。与 ThreadPoolExecutor 的区别在于任务队列的结构和调度策略。', '{"problemId": 20}'),
(15, 'REAL_WORLD', 3, 'Tomcat 线程池的定制', 'Tomcat 扩展了 ThreadPoolExecutor，实现了自定义的 TaskQueue（重写 offer 方法），使得在队列满时先尝试创建新线程而非直接拒绝，改变了"核心线程→队列→最大线程"的标准流程。', '{"scenario": "Tomcat-ThreadPool"}'),
(15, 'RELATED_CONCEPT', 4, '虚拟线程（Virtual Threads）对线程池的影响', 'JDK 21 引入虚拟线程后，传统的"池化昂贵线程"模式被挑战。虚拟线程轻量、廉价（在 OS 线程上多路复用），可能减少对传统线程池的依赖。但 CPU 密集型计算任务仍需要限制并发数。', '{"concept": "VirtualThreads"}'),
(15, 'RELATED_CONCEPT', 5, '动态线程池与 Hippo4j', 'Hippo4j 是开源动态线程池框架，支持运行时调整线程池参数、监控告警、任务追溯。解决了传统线程池创建后参数不可动态调整的痛点。', '{"concept": "DynamicThreadPool"}');


-- ============================================================
-- 题目 15: ThreadLocal 原理与内存泄漏问题 (solution_id=16)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(16, 1, 'Thread → ThreadLocalMap → Entry 结构', '每个 Thread 对象持有一个 ThreadLocalMap（threadLocals 字段）。ThreadLocalMap 内部是一个 Entry[] 数组，Entry 继承 WeakReference，key 是 ThreadLocal 的弱引用，value 是存储的值。ThreadLocal 本身只是一个 key 的角色。', 'P0'),
(16, 2, '哈希冲突处理：线性探测法', 'ThreadLocalMap 使用开放地址法（线性探测）解决 hash 冲突，而非 HashMap 的链地址法。计算索引后，若被占用则 index = (index + 1) % len 线性向后查找。这是因为 ThreadLocalMap 的容量小、数据少，开放地址法节省额外节点开销。', 'P0'),
(16, 3, '内存泄漏的根本原因', 'Entry 的 key（ThreadLocal）是弱引用，GC 时可能被回收变为 null。但 Entry 本身和 value 是强引用，只要 Thread 对象存活（如线程池中的线程），value 就无法被回收 → 内存泄漏。即使 Thread 结束，如果 ThreadLocal 对象被回收，ThreadLocalMap 中仍残留 key=null 的 Entry。', 'P0'),
(16, 4, 'ThreadLocal 的防护措施', 'get/set/remove 方法在操作时都会探测并清除 key 为 null 的过期 Entry（expungeStaleEntry）。但依赖这些方法触发清理不可靠（可能之后不再调用），最佳实践：每次使用完 ThreadLocal 后必须在 finally 中调用 remove()。', 'P1'),
(16, 5, 'InheritableThreadLocal：父子线程传递', 'InheritableThreadLocal 继承 ThreadLocal，子线程创建时会复制父线程的 inheritableThreadLocals 到自己的 ThreadLocalMap（浅拷贝）。注意：线程池场景不适用（线程复用导致值不会重新传递），阿里 TransmittableThreadLocal（TTL）解决了这个问题。', 'P1'),
(16, 6, '使用场景', '1. Spring @Transactional 的事务管理器（绑定 Connection 到线程）。2. MyBatis 的 SqlSessionManager。3. 日志 MDC（Mapped Diagnostic Context）。4. Web 请求上下文（如当前登录用户信息）。5. 避免参数层层传递的全局上下文。', 'P1');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(16, NULL, 1, 1, '为什么 Entry 的 key 要用弱引用？不用弱引用会怎样？', '弱引用的设计意图', '强引用 vs 弱引用的区别', '如果 key 是强引用：只要 Thread 存活，ThreadLocalMap 就一直持有 ThreadLocal 对象的强引用。即使业务代码中不再引用该 ThreadLocal，它也无法被 GC。使用弱引用：当外部没有强引用指向 ThreadLocal 时，GC 可以回收它，ThreadLocalMap 中的 key 变为 null。虽然 value 仍然泄漏，但 ThreadLocal 对象本身能正常回收，且后续 get/set/remove 操作可以探测到 key==null 并清理 value。这是一个"折中设计"：牺牲 value 的自动回收，换取 ThreadLocal 对象的正常生命周期。', 'medium'),
(16, NULL, 1, 2, '线程池中使用 ThreadLocal 有什么问题？如何解决？', '线程池 + ThreadLocal 的坑', '线程复用导致数据污染', '问题：线程池线程复用，不会销毁。ThreadLocal 的 remove() 不调用，值会一直残留。下次该线程执行其他任务时，可能读到上一个任务遗留的数据（数据串了）。解决方案：1. 每次任务执行完后在 finally 中 remove()。2. 使用阿里开源的 TransmittableThreadLocal（TTL），它修饰线程池的 submit/execute 方法，在任务提交时捕获、执行前恢复、执行后清除。3. 使用 try-with-resources 封装 ThreadLocal 的自动清理。', 'medium'),
(16, NULL, 1, 3, 'ThreadLocal 的 set 和 get 是如何找到对应的 Entry 的？', '深入源码实现', 'hash 计算 + 线性探测', 'ThreadLocal 的 threadLocalHashCode 是 final 字段，在类加载时通过 AtomicInteger.nextHashCode() 分配（每次递增 0x61c88647，这个魔数让哈希值均匀分布）。get 时：计算 index = hashCode & (table.length-1)，直接定位 Entry。若 key 匹配则返回，若不匹配则线性探测。set 时同理：找到空位/过期位/匹配位。清理过期 Entry 的逻辑也在这个探测过程中。', 'medium'),
(16, NULL, 1, 4, 'ThreadLocal 有替代方案吗？', '与其他上下文传递方案对比', 'TTL、Scope、Reactor Context', '替代方案：1. 阿里 TransmittableThreadLocal（TTL）：解决线程池场景的传递问题。2. JDK 的 ScopedValue（JDK 20 孵化，JDK 21 二次预览）：不可变、线程安全、支持虚拟线程的数据共享，可能在将来替代 ThreadLocal。3. Reactor 的 Context：响应式编程中的上下文传递。4. 直接方法参数传递（最原始但最安全）。选型考虑：是否线程池、是否虚拟线程、是否需要父子传递。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(16, 'JDK_SOURCE', 1, 'ThreadLocalMap.expungeStaleEntry 源码', 'expungeStaleEntry 是清理过期 Entry 的核心方法，不仅清除当前位置，还会连续清理后面的过期 Entry 并 rehash 有效 Entry。这是内存泄漏的最后一道防线。', '{"classPath": "java.lang.ThreadLocal", "keyMethod": "ThreadLocalMap.expungeStaleEntry()"}'),
(16, 'RELATED_CONCEPT', 2, 'Java 四种引用类型', '强引用、软引用（SoftReference，OOM 前回收）、弱引用（WeakReference，GC 即回收）、虚引用（PhantomReference，跟踪对象回收）。ThreadLocal 的 Entry 用了弱引用，理解引用类型是理解内存泄漏的基础。', '{"concept": "Java-Reference-Types"}'),
(16, 'REAL_WORLD', 3, 'TransmittableThreadLocal（TTL）原理解析', '阿里 TTL 通过 TtlRunnable/TtlCallable 包装任务，在执行前从父线程捕获 ThreadLocal 快照，在执行时恢复到工作线程，执行后清除。核心使用了 holder 变量 + 回调机制。', '{"scenario": "Alibaba-TTL"}'),
(16, 'RELATED_CONCEPT', 4, 'ScopedValue（JDK 20+）', 'ScopedValue 提供不可变、线程安全的数据共享。与 ThreadLocal 不同，ScopedValue 的值在作用域中不可变（通过 where().run() 绑定），天然支持虚拟线程和结构化并发。', '{"concept": "ScopedValue"}'),
(16, 'REAL_WORLD', 5, 'Spring 事务中 ThreadLocal 的应用', 'Spring 的事务管理器（DataSourceTransactionManager）使用 ThreadLocal 将数据库连接绑定到当前线程，保证同一事务中多个 DAO 操作共用同一连接。', '{"scenario": "Spring-Transaction-Manager"}');


-- ============================================================
-- 题目 16: ReentrantLock 与 Condition 原理 (solution_id=17)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(17, 1, '基于 AQS 的独占锁实现', 'ReentrantLock 内部 Sync 继承 AQS。lock() 调用 acquire(1)，unlock() 调用 release(1)。state=0 表示未锁定，state>=1 表示锁定且 state 为持有次数（可重入）。', 'P0'),
(17, 2, '可重入实现', 'tryAcquire 检查：若 state=0 则 CAS 抢锁；若当前线程就是持有者（getExclusiveOwnerThread == current），则 state += acquires（可重入）。tryRelease 中 state -= releases，state=0 时才完全释放并设置 owner 为 null。', 'P0'),
(17, 3, '公平锁 vs 非公平锁', '公平锁：tryAcquire 前先调用 hasQueuedPredecessors() 检查队列中是否有等待更久的线程，有则不抢。非公平锁：直接 CAS 抢锁，不考虑队列。非公平锁性能更好（减少线程切换），但可能导致饥饿。ReentrantLock 默认非公平。', 'P0'),
(17, 4, 'Condition：精确的等待/通知', 'Condition 通过 lock.newCondition() 创建。await() 等价于 Object.wait()，signal() 等价于 Object.notify()。但 Condition 支持多个条件队列（每个 Condition 独立），可实现精确唤醒：如生产者只唤醒消费者，消费者只唤醒生产者。', 'P1'),
(17, 5, 'synchronized 不具备的特性', 'ReentrantLock 提供了：1. 可中断的锁获取 lockInterruptibly()。2. 超时获取 tryLock(time, unit)。3. 公平锁。4. 多个 Condition 条件队列。5. 可查询锁状态（isLocked、getQueueLength、hasQueuedThreads）。这些 synchronized 都没有。', 'P1'),
(17, 6, 'tryLock 的使用场景', '非阻塞的锁获取：tryLock() 立即返回是否成功，失败时不阻塞。tryLock(time, unit) 在指定时间内尝试。适用于：1. 避免死锁（获取第一个锁后，tryLock 第二个锁，失败则释放第一个锁重试）。2. 限时操作（超时放弃而非死等）。3. 轮询任务。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(17, NULL, 1, 1, 'ReentrantLock 的 lock 和 lockInterruptibly 有什么区别？', '中断处理', '线程状态与中断响应', 'lock()：线程在等待锁时被 interrupt，只是设置中断标志，线程仍继续等待直到获取锁，获取锁后才通过 selfInterrupt() 补发中断（因为 AQS.acquireQueued 中 parkAndCheckInterrupt 返回 true 后会记录中断，但不抛异常）。lockInterruptibly()：等待锁时被 interrupt，会立即抛出 InterruptedException 并清除中断状态，线程不再等待锁。前者忽略中断但保留标志，后者响应中断并终止等待。', 'medium'),
(17, NULL, 1, 2, 'Condition 的 signal 和 signalAll 与 Object 的 notify/notifyAll 有何异同？', 'Condition 的精确性', '条件队列的独立性', '相同点：signal 唤醒一个，signalAll 唤醒所有。区别：Condition 的每个实例有独立的等待队列，可以针对不同条件精确唤醒。例如有界阻塞队列中：notFull 条件只唤醒生产者，notEmpty 条件只唤醒消费者。而 Object.notify/notifyAll 是同一个等待队列，生产者消费者混在一起，notify 可能唤醒到"不对的人"。这正是 ArrayBlockingQueue 用 Condition 而不用 wait/notify 的原因。', 'medium'),
(17, NULL, 1, 3, 'ReentrantLock 出现死锁怎么办？', '实战排查', 'jstack + 超时机制', '排查手段：1. jstack pid 查看线程堆栈，找到 BLOCKED/WAITING 状态的线程，分析锁的持有关系。2. 使用 tryLock(timeout) 代替 lock()，超时后记录日志并释放已持有的锁重试。3. 编码规范：始终按固定顺序获取多个锁，先锁 A 再锁 B（全项目统一顺序）。4. 使用 jconsole/VisualVM 的死锁检测功能。5. 考虑用无锁数据结构或 StampedLock 替代。预防根本比排查重要。', 'medium'),
(17, NULL, 1, 4, 'ReentrantLock 相比 synchronized 性能一定更好吗？', '性能对比的真相', 'JDK 6 后的锁优化', '不一定。JDK 6 后 synchronized 引入了偏向锁、轻量级锁、锁粗化、锁消除等优化，在低竞争场景下性能与 ReentrantLock 相当甚至略好（synchronized 是 JVM 内置，无需实例化对象）。ReentrantLock 的优势在于功能（可中断、超时、公平、多 Condition），而非绝对性能。结论：首选 synchronized（简洁安全），需要高级特性时用 ReentrantLock。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(17, 'RELATED_PROBLEM', 1, 'AQS（AbstractQueuedSynchronizer）框架原理', 'ReentrantLock 的 Sync 继承 AQS，理解 AQS 是理解 ReentrantLock 底层的前置知识。', '{"problemId": 13}'),
(17, 'RELATED_PROBLEM', 2, 'synchronized 关键字底层原理', '两者实现原理对比：JVM monitor vs AQS，锁升级 vs 公平/非公平选择。', '{"problemId": 11}'),
(17, 'JDK_SOURCE', 3, 'ReentrantLock.Sync 源码结构', 'Sync 继承 AQS，NonfairSync 和 FairSync 继承 Sync，仅重写 tryAcquire 方法。lock() 实现在 Sync 子类中非抽象（因为非公平的 lock 直接 CAS，公平的 lock 直接 acquire）。', '{"classPath": "java.util.concurrent.locks.ReentrantLock", "keyMethod": "Sync.tryAcquire()"}'),
(17, 'REAL_WORLD', 4, 'StampedLock：Java 8 的读写锁替代', 'StampedLock 是 Java 8 新增的乐观读写锁，支持乐观读（tryOptimisticRead）+ 锁升级/降级。性能优于 ReentrantReadWriteLock，但不可重入，使用时需更多注意。', '{"scenario": "StampedLock"}'),
(17, 'REAL_WORLD', 5, 'Kafka 中 ReentrantLock 的应用', 'Kafka 的 Partition 对象使用 ReentrantLock 保护 append 操作的线程安全，因为 Kafka 的 Partition 写入是有序的，需要互斥保护。', '{"scenario": "Kafka-PartitionLock"}');


-- ============================================================
-- 题目 17: CAS 原理与原子类（AtomicInteger/LongAdder） (solution_id=18)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(18, 1, 'CAS 的三个操作数 + 一条 CPU 指令', 'CAS(V, E, N)：V=内存值，E=期望值，N=新值。若 V==E，则将 V 更新为 N；否则不更新。底层依赖 CPU 的 cmpxchg 指令（x86）或 lwarx/stwcx 指令对（PowerPC），一个指令周期内完成。', 'P0'),
(18, 2, 'Unsafe 类的 CAS 方法', 'Java 通过 Unsafe.compareAndSwapInt/Object/Long 来实现 CAS。Unsafe 提供的是 native 方法，直接操作内存偏移量。这些方法都不对外开放（@CallerSensitive），只能通过反射或 BootStrap ClassLoader 访问。', 'P0'),
(18, 3, 'ABA 问题及解决方案', '线程 1 读 A → 线程 2 改 A→B→A → 线程 1 CAS 成功（但值已变过）。解决方案：加版本号（AtomicStampedReference）或加布尔标记（AtomicMarkableReference）。实际开发中：普通计数场景 ABA 不影响正确性；引用类型（如栈的 top 指针）才可能出问题。', 'P1'),
(18, 4, '自旋开销与 CPU 消耗', 'CAS 失败后会自旋重试，高竞争场景下 CPU 空转严重。这是 CAS 的固有代价：虽然避免了线程切换，但消耗了 CPU。解决方案：减少竞争（如 LongAdder 的分段计数）或竞争严重时降级为锁（JDK 8 ConcurrentHashMap 的做法）。', 'P1'),
(18, 5, 'AtomicInteger vs LongAdder', 'AtomicInteger 所有线程竞争一个变量，CAS 自旋严重（性能与竞争线程数正比）。LongAdder 内部将值拆分为 base + Cell[]，每个线程对自己的 Cell CAS，最后 sum 汇总。低竞争时直接用 base，竞争严重时自动扩容 Cell 数组。LongAdder 适合高并发统计场景（如 QPS 计数器），但 sum 不是瞬时精确值。', 'P1'),
(18, 6, 'AtomicReference 与字段更新器', 'AtomicReference 用于原子更新对象引用。AtomicIntegerFieldUpdater/AtomicReferenceFieldUpdater 基于反射原子更新类的 volatile 字段，减少对象创建开销（常用于框架内部，如 Netty 的引用计数和 Kafka 的缓冲区管理）。', 'P2'),
(18, 7, 'CAS 在 Java 中的广泛应用', 'JUC 中几乎所有非阻塞组件都基于 CAS：AQS 的 state 修改、ConcurrentHashMap 的 table 初始化、CopyOnWriteArrayList 的数组替换、线程池的 ctl 字段管理等。CAS 是现代 Java 并发编程的基石。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(18, NULL, 1, 1, 'CAS 的 ABA 问题在什么场景下会有实际危害？', 'ABA 的实际影响', '引用类型的 ABA 才可能出问题', '对 int/long 类型的计数操作，ABA 无影响（从 1 到 2 再回 1 和根本没变对计数结果一样）。但在引用类型的 CAS 链式结构中有问题。经典例子：无锁栈的 pop 操作：栈 A→B→C。线程 1 准备 pop A（期望 top=A，新 top=B）。线程 2 在中间 pop A、pop B、push A，栈变回 A→C。线程 1 CAS 成功，但 B 已被释放/复用，导致悬挂指针。解决方案：AtomicStampedReference（版本号）或每次创建新节点（不回收旧节点引用）。', 'hard'),
(18, NULL, 1, 2, 'LongAdder 的 sum 方法为什么不是瞬时精确值？', 'LongAdder 的设计取舍', '分段累加的延迟', 'sum() 遍历 Cell[] 累加时，可能存在其他线程正在更新 Cell，这些更新可能被包含、可能不被包含。还有 base 和 Cell 之间也没有原子保证。因此 sum() 返回的是一个"近似值"。but 长期来看，它高并发下接近精确值（sum 最终会追赶上所有写入）。如果需要强一致精确值（如余额扣减），必须用 AtomicLong 或锁；如果只是统计计数（如 PV、QPS），LongAdder 是最佳选择。', 'medium'),
(18, NULL, 1, 3, 'AtomicInteger 的 incrementAndGet 和 getAndIncrement 有什么区别？', 'API 细节', '返回值不同', 'incrementAndGet()：先加 1，再返回加后的值（++i）。getAndIncrement()：先返回当前值，再加 1（i++）。两者都是 CAS 循环实现，性能相同。源码对比：incrementAndGet 循环中 return + 1；getAndIncrement 循环中 return current（加之前的值）。其他原子类（AtomicLong 等）同理。', 'easy'),
(18, NULL, 1, 4, 'CAS 自旋次数有限制吗？失败多少次会放弃？', 'JVM 层面的细节', '取决于实现', '原子类（AtomicInteger）的 CAS 循环是无限循环（do-while），理论上可以永远自旋直到成功，不存在放弃机制。但在 JVM 层面，如果竞争过于激烈且检测到长时间自旋，HotSpot 可能采用膨胀策略（inflate to monitor），将线程挂起而非继续自旋。此外，ConcurrentHashMap 等高级组件会限制自旋次数（如扩容时），超过阈值后退化为 synchronized。结论：CAS 方法本身无限制，但框架层会做保护。', 'hard');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(18, 'JDK_SOURCE', 1, 'Unsafe.compareAndSwapInt 源码追踪', 'Unsafe 的 CAS 方法最终调用到 HotSpot 的 Unsafe_CompareAndSwapInt（C++ 实现），通过 Atomic::cmpxchg 内联汇编调用 CPU 的 lock cmpxchg 指令。这是 CAS 的硬件基础。', '{"classPath": "sun.misc.Unsafe", "keyMethod": "compareAndSwapInt()"}'),
(18, 'RELATED_CONCEPT', 2, '锁粗化 vs CAS', 'JDK 8 的 ConcurrentHashMap 在扩容时会限制每个线程迁移的桶数，CAS 失败一定次数后会用 synchronized 保护。这是"竞争严重时，锁比 CAS 更高效"思想的体现。', '{"concept": "Lock-Coarsening-vs-CAS"}'),
(18, 'RELATED_PROBLEM', 3, 'ConcurrentHashMap 如何保证线程安全', 'ConcurrentHashMap 大量使用 CAS 进行无锁操作：table 初始化的 CAS、节点插入的 CAS、扩容时 sizeCtl 的 CAS 等。', '{"problemId": 2}'),
(18, 'RELATED_CONCEPT', 4, 'AtomicLongFieldUpdater 的内存布局优化', 'Netty 的 ByteBuf 引用计数用 AtomicIntegerFieldUpdater 而非 AtomicInteger。因为 Updater 直接操作字段偏移量，不额外创建对象，对于百万级的 ByteBuf 实例，节省大量内存。', '{"concept": "FieldUpdater"}'),
(18, 'REAL_WORLD', 5, 'Striped64：LongAdder/DoubleAdder 的父类', 'Striped64 是 LongAdder 和 LongDoubleAdder 的抽象父类，实现了分段计数的完整逻辑：base + Cell[]、Cell 扩容、CAS 竞争检测和分流。理解 Striped64 对设计高性能计数器很有帮助。', '{"scenario": "Striped64"}');


-- ============================================================
-- 题目 18: CountDownLatch、CyclicBarrier、Semaphore 的区别 (solution_id=19)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(19, 1, 'CountDownLatch：一等多', '一个线程（或多个）等待 N 个其他线程完成。计数器递减，减到 0 时释放所有等待线程。一次性使用，不可重置。底层基于 AQS 共享模式：count 作为 state，await 等待 state==0，countDown 递减并尝试释放。', 'P0'),
(19, 2, 'CyclicBarrier：多等多', 'N 个线程相互等待，全部到达屏障点后一起继续。可循环使用（自动重置）。可选 Runnable barrierAction（最后一个到达的线程执行回调）。底层用 ReentrantLock + Condition 实现：到达的线程 await，最后一个到达的 signalAll。', 'P0'),
(19, 3, 'Semaphore：信号量（多许可）', '控制同时访问资源的线程数。acquire 获取许可（许-1，无许可则阻塞），release 归还许可（许+1）。底层基于 AQS 共享模式：state 为许可数。可用于限流、资源池、连接池。', 'P0'),
(19, 4, '核心区别总结', 'CountDownLatch：减计数，一次性的，一方等多方。CyclicBarrier：等数量，可循环，多方互等。Semaphore：许可控制，可随时加/减，做流量控制。选型：协调任务完成时间 → Latch；分阶段并行计算 → Barrier；控制并发访问量 → Semaphore。', 'P0'),
(19, 5, 'CyclicBarrier 的 broken 状态', '如果某个线程在 await 期间超时或被中断，Barrier 变为 broken 状态，其他等待的线程会收到 BrokenBarrierException。reset() 可重置 Barrier 到初始状态，但等待中的线程仍会收到异常。', 'P1'),
(19, 6, 'Semaphore 的公平与非公平', '非公平（默认）：acquire 时不管队列直接抢。公平：acquire 前检查 CLH 队列是否有人在等，有则排队。非公平吞吐量更高但可能导致饥饿。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(19, NULL, 1, 1, 'CountDownLatch 的 countDown 和 await 可以在不同线程吗？', '基本使用方式', '典型的主-从模式', '可以，这正是 CountDownLatch 的设计目的。典型用法：主线程 await()，N 个子线程完成任务后各自 countDown()。当 count 减到 0，主线程继续执行。也可以反过来：N 个子线程 await()，主线程 countDown()，达到"发令枪"效果（同时启动多个子线程）。', 'easy'),
(19, NULL, 1, 2, 'CyclicBarrier 和 CountDownLatch 能互相替代吗？', '功能对比', '一个不可重置，一个可重置', '不能完全替代。CountDownLatch 减到 0 后不能重置重用，CyclicBarrier 可以循环使用。典型场景区分：1. 一个批量处理任务完成后汇总 → CountDownLatch（一次性）。2. 多轮迭代计算（如并行迭代算法）→ CyclicBarrier（循环使用）。3. 如果硬要互相模拟：CountDownLatch 不能模拟 Barrier 的重置特性；Barrier 可以模拟单次 Latch（N+1 个参与者，主线程作为第 N+1 个），但需要额外管理，不优雅。', 'medium'),
(19, NULL, 1, 3, 'Semaphore 的 acquire 可以被中断吗？', '中断响应', 'acquire vs acquireUninterruptibly', '默认的 acquire() 响应中断，被 interrupt 时抛出 InterruptedException。acquireUninterruptibly() 不响应中断（被中断只记录标志，继续等待）。还有 tryAcquire() 非阻塞立即返回，tryAcquire(time) 限时等待。', 'easy'),
(19, NULL, 1, 4, '如何用 Semaphore 实现一个有界的连接池？', '实战应用', 'acquire + release 模式', '核心思路：Semaphore permits = poolSize。获取连接：semaphore.acquire() → 从池中取连接。归还连接：把连接放回池中 → semaphore.release()。获取前阻塞，归还后唤醒等待者。比传统 synchronized+wait/notify 实现更简洁。注意：需要用 try-finally 确保 release 一定执行。Spring 的数据库连接池（如 HikariCP）内部也使用了 Semaphore 进行连接获取的并发控制。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(19, 'RELATED_PROBLEM', 1, 'AQS（AbstractQueuedSynchronizer）框架原理', 'CountDownLatch 和 Semaphore 都基于 AQS 的共享模式，理解 AQS 的共享模式是理解这两个工具的基础。', '{"problemId": 13}'),
(19, 'JDK_SOURCE', 2, 'CountDownLatch.Sync 源码', 'Sync 继承 AQS，state 为 count。tryAcquireShared 返回 (getState() == 0) ? 1 : -1（0 表示可获取，-1 表示还需等待）。tryReleaseShared 用 CAS 递减 state。约 30 行即完成全部逻辑。', '{"classPath": "java.util.concurrent.CountDownLatch", "keyMethod": "Sync.tryAcquireShared()"}'),
(19, 'REAL_WORLD', 3, 'Zookeeper 分布式锁中使用 CountDownLatch', 'Zookeeper 的 Watcher 回调是异步的，客户端可以通过 CountDownLatch 将异步的 Watcher 回调转为同步等待。在分布式锁的实现中非常常见。', '{"scenario": "ZK-DistributedLock"}'),
(19, 'RELATED_PROBLEM', 4, 'CompletableFuture 异步编程', 'CompletableFuture 的 allOf/anyOf 方法在功能上可以替代 CountDownLatch，且支持更丰富的异步编排。对比学习有助于理解并发工具的选择维度。', '{"problemId": 19}'),
(19, 'REAL_WORLD', 5, 'Hystrix 线程隔离中的 Semaphore 模式', 'Hystrix 支持信号量隔离（execution.isolation.strategy=SEMAPHORE），使用 Semaphore 控制并发请求数而不创建额外线程。适合低延迟、高并发的非网络 IO 场景。', '{"scenario": "Hystrix-Semaphore"}');


-- ============================================================
-- 题目 19: CompletableFuture 异步编程 (solution_id=20)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(20, 1, 'CompletionStage 接口定义编排能力', 'CompletableFuture 同时实现 Future 和 CompletionStage。CompletionStage 定义了一套函数式的异步任务编排 DSL：thenApply（转换）、thenCompose（组合）、thenCombine（合并）、thenAccept（消费）等。每个方法都有同步/异步/Async 变体。', 'P0'),
(20, 2, '核心编排方法梳理', '转换类：thenApply(Function)、thenCompose(Function) 返回新 CF。消费类：thenAccept(Consumer) 不返回。合并类：thenCombine(other, BiFunction) 合并两个 CF 结果。竞争类：applyToEither(other, fn) 取先完成的。等待类：allOf 等所有完成，anyOf 等任一完成。异常类：exceptionally、handle（正常+异常都处理）。', 'P0'),
(20, 3, '线程池策略：默认 ForkJoinPool vs 自定义', 'Async 后缀方法若无指定 Executor，默认使用 ForkJoinPool.commonPool()（CPU 核数-1 的守护线程池）。缺点是：守护线程在 main 结束时可能还没执行完。最佳实践：生产环境必须自定义线程池作为第二个参数传入 Async 方法。', 'P0'),
(20, 4, '异常处理三剑客', 'exceptionally(Function<Throwable, T>)：类似 try-catch，返回默认值。handle(BiFunction<T, Throwable, U>)：无论正常异常都调用，返回新结果。whenComplete(BiConsumer<T, Throwable>)：不影响结果，类似 finally（消费结果或异常）。三者传播行为不同：exceptionally 可恢复，handle 可转换，whenComplete 不修改结果。', 'P1'),
(20, 5, 'get vs join', 'get() 抛出检查异常（ExecutionException + InterruptedException），需 try-catch。join() 抛出 CompletionException（非检查异常），代码更简洁。join 与 get 功能相同，首选 join 减少样板代码。', 'P1'),
(20, 6, 'supplyAsync 与 runAsync 的区别', 'supplyAsync(Supplier<U>)：有返回值（Supplier 接口）。runAsync(Runnable)：无返回值（Runnable 接口）。其余行为完全相同。', 'P1'),
(20, 7, 'CompletableFuture 的局限性', '1. 不支持超时取消（orTimeout/completeOnTimeout 是 JDK 9+ 才有的）。2. 不支持背压（任务提交速度不受消费速度控制）。3. 深层嵌套的编排链调试困难（异常堆栈不友好）。复杂场景考虑响应式编程（Reactor/RxJava）。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(20, NULL, 1, 1, 'thenApply、thenCompose、thenCombine 有什么区别？实际如何选择？', '最易混淆的三个方法', '函数签名是关键', 'thenApply(Function<T,U>)：T→U 同步转换，不展开嵌套。thenCompose(Function<T, CompletionStage<U>>)：T→CF<U>，自动展开嵌套（相当于 flatMap）。thenCombine(other, BiFunction<T,V,U>)：等待两个独立的 CF 都完成，合并结果。选择原则：1. 有结果的链式转换 → thenApply。2. 返回的是另一个异步操作需要串行 → thenCompose（避免 CF<CF<X>> 嵌套）。3. 两个独立的异步调用需要一起处理 → thenCombine。', 'medium'),
(20, NULL, 1, 2, 'CompletableFuture.allOf 返回的 CF 如何获取所有结果？', 'allOf 的使用技巧', 'allOf 返回 Void', 'allOf 返回 CompletableFuture<Void>，不直接返回结果列表。需要通过 join/get 各原始 CF 来获取结果：CompletableFuture.allOf(cf1, cf2, cf3).join(); String r1 = cf1.join(); String r2 = cf2.join(); 或更优雅：List<CF<String>> cfs = ...; CF.allOf(cfs.toArray(new CF[0])).thenApply(v -> cfs.stream().map(CF::join).toList()); 这里 join 不会阻塞因为 allOf 已确保全完成。', 'medium'),
(20, NULL, 1, 3, 'CompletableFuture.supplyAsync 用默认线程池会有什么问题？', '线程池选择的重要性', 'ForkJoinPool.commonPool 的陷阱', '问题：1. ForkJoinPool.commonPool 的线程是守护线程，main 结束后不会等待它们完成，任务可能丢失。2. 与系统其他组件（如并行 Stream）共享同一线程池，互相影响性能。3. 阻塞操作（如数据库调用、HTTP 请求）占用 ForkJoinPool 线程，影响 ForkJoinTask 的执行。4. 不支持自定义拒绝策略和队列。解决方案：始终传入自定义的 ThreadPoolExecutor。', 'medium'),
(20, NULL, 1, 4, '如何给 CompletableFuture 加超时？', '超时处理', 'orTimeout vs completeOnTimeout (JDK 9+)', 'JDK 9+ 提供：cf.orTimeout(3, TimeUnit.SECONDS) → 超时抛 TimeoutException。cf.completeOnTimeout(defaultVal, 3, SECONDS) → 超时返回默认值。JDK 8 需要自己实现：用 ScheduledExecutorService 延迟执行 cf.completeExceptionally(new TimeoutException())。或使用 Guava 的 Futures.withTimeout。', 'easy'),
(20, NULL, 1, 5, 'CompletableFuture 和响应式编程（Reactor/WebFlux）如何选择？', '异步编程的演进', '同步 vs 异步、拉 vs 推', 'CompletableFuture 是"拉模式"：调用方主动等待结果（join/get），适合任务编排（多个异步任务的串联和并联）。响应式编程是"推模式"：数据流主动推送，适合流式数据处理、背压控制、事件驱动架构。选择：1. 简单异步任务编排 → CompletableFuture。2. 大量数据流处理、高并发 IO、需要背压 → Reactor。3. Spring WebFlux 生态中应使用 Reactor（Mono/Flux），但也经常需要 CF 与 Mono 互转（Mono.fromFuture / mono.toFuture）。', 'hard');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(20, 'JDK_SOURCE', 1, 'CompletableFuture.uniApply 源码', 'uniApply 是 thenApply 的非异步底层实现，通过 tryFire 进行 CAS 状态推进。理解 Completion 链表（栈结构）是理解 CF 内部实现的关键。', '{"classPath": "java.util.concurrent.CompletableFuture", "keyMethod": "uniApply()"}'),
(20, 'RELATED_PROBLEM', 2, 'ForkJoinPool 与工作窃取算法', 'CompletableFuture 默认使用 ForkJoinPool.commonPool()，理解 ForkJoinPool 的工作窃取机制有助于理解默认线程池的行为。', '{"problemId": 20}'),
(20, 'RELATED_PROBLEM', 3, '线程池原理与核心参数', '自定义线程池是生产环境使用 CompletableFuture 的最佳实践。', '{"problemId": 14}'),
(20, 'RELATED_CONCEPT', 4, '响应式编程（Reactor/WebFlux）', 'Mono/Flux 是 CompletableFuture 的精神继承者，在 Spring 生态中逐渐成为异步编程的主流选择。两者互转可以通过 Mono.fromFuture 和 mono.toFuture。', '{"concept": "Reactive-Programming"}'),
(20, 'REAL_WORLD', 5, '电商下单流程的 CompletableFuture 编排示例', '下单需要：查库存、算价格、查优惠券、验证地址（4 个可并行）→ 创建订单（依赖上面 4 个）→ 扣库存+发消息（2 个可并行）。用 CompletableFuture 的 allOf+thenCompose+thenCombine 可优雅编排，比传统回调或阻塞方式更清晰。', '{"scenario": "Order-Orchestration"}');


-- ============================================================
-- 题目 20: ForkJoinPool 与工作窃取算法 (solution_id=21)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(21, 1, '分治思想：Fork + Join', 'Fork：将大任务递归拆分为小任务（RecursiveTask 有返回/RecursiveAction 无返回）。Join：等待子任务完成并合并结果。使用 fork() 提交子任务、join() 获取结果。fork 将新任务 push 到当前工作线程的双端队列。', 'P0'),
(21, 2, '工作窃取算法（Work-Stealing）', '每个 Worker 线程有自己的双端队列（Deque）。自己的任务从队头取（LIFO），空闲线程从其他线程队尾偷任务（FIFO）。LIFO + FIFO 的设计：自己 LIFO 利用缓存/局部性（刚 fork 的任务数据在 cache 中），偷 FIFO 取大粒度任务减少偷取次数。', 'P0'),
(21, 3, 'ForkJoinPool vs ThreadPoolExecutor', 'ForkJoinPool 适合递归/分治/父子依赖的任务（如并行排序、并行流）。ThreadPoolExecutor 适合独立、无依赖的任务。ForkJoinPool 的工作窃取减少了线程空闲，而 ThreadPoolExecutor 用共享队列容易产生竞争瓶颈。JDK 8 的 parallelStream 和 CompletableFuture 默认都用 ForkJoinPool.commonPool()。', 'P1'),
(21, 4, 'commonPool 的配置', 'ForkJoinPool.commonPool() 是 JDK 8+ 全局共享的 ForkJoinPool 实例。并行度默认 = CPU 核数 - 1。可通过系统属性调整：-Djava.util.concurrent.ForkJoinPool.common.parallelism=N。注意：所有并行流和默认 CompletableFuture 共享此池，相互影响。', 'P1'),
(21, 5, 'RecursiveTask 与 RecursiveAction', 'RecursiveTask<V>：有返回值的分治任务，compute() 返回 V。RecursiveAction：无返回值的分治任务，compute() 返回 void。fork() 安排异步执行，join() 阻塞等待结果，invoke() = fork + join。', 'P1'),
(21, 6, 'join() 的补偿机制', '如果 join 时子任务还在运行，当前线程不会简单阻塞，而是尝试从其他队列偷任务执行（"补偿工作"- compensated work）。这避免了线程闲置，提高了 CPU 利用率。这是 ForkJoinPool 相比简单线程池的关键优势。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(21, NULL, 1, 1, 'ForkJoinPool 的工作窃取和负载均衡有什么异同？', '工作窃取 vs 主动分发', '窃取是拉模式', '负载均衡（如 Nginx）是"推模式"：调度器把任务分配给空闲 worker。工作窃取是"拉模式"：空闲 worker 主动从忙 worker 偷任务。前者需要中心调度器（有瓶颈），后者去中心化（无单点瓶颈）。工作窃取更适合 CPU 密集型计算任务（每个任务执行时间不确定），负载均衡更适合 IO 密集型（任务分发快、多台机器间协调）。', 'medium'),
(21, NULL, 1, 2, '为什么 ForkJoinPool 的任务队列设计成双端队列（Deque）？', 'Deque 的设计意义', 'LIFO vs FIFO 的使用', '双端队列支持两种访问模式：1. push/pop（LIFO）：自己的工作线程操作队头。fork 新任务 push 到队头，join 时从队头 pop。这是 LIFO 的原因：刚 fork 的子任务数据还在 CPU 缓存中，立即执行效率高。2. poll（FIFO）：其他线程从队尾偷任务。取最老的任务（通常粒度最大），减少后续偷取的次数。如果也取队头（小任务），偷取频繁且小任务缺少缓存优势。所以 Deque 设计是刻意为之。', 'medium'),
(21, NULL, 1, 3, 'ForkJoinPool 适合 IO 密集型任务吗？', 'ForkJoinPool 的适用场景', '避免用 commonPool 做阻塞 IO', '不适合。原因：1. ForkJoinPool 设计为 CPU 密集型，用补偿机制（join 时帮其他线程干活）避免线程空闲。但如果线程在做阻塞 IO（数据库、HTTP），它不能"帮别人干活"，白白占用线程。2. commonPool 默认只有 CPU 核数-1 个线程，几个阻塞 IO 就会耗尽线程导致死锁。解决方案：IO 密集型任务用 ThreadPoolExecutor（线程数可调），或用 ForkJoinPool 的 ManagedBlocker 接口来通知池当前线程将被阻塞。JDK 9+ CompletableFuture 的 delayedExecutor 也用了 ManagedBlocker。', 'medium'),
(21, NULL, 1, 4, 'ForkJoinPool 的 commonPool 在什么情况下会死锁？', 'commonPool 的陷阱', '嵌套并行 + 阻塞', '经典死锁场景：在 commonPool 的一个任务中调用另一个 CompletableFuture.join()，后者也依赖于 commonPool 的线程来执行。如果 commonPool 线程都被第一个任务占满，第二个任务永远没线程执行，造成死锁。例如：parallelStream().forEach(x -> CompletableFuture.runAsync(() -> ...).join())。解决方案：1. 不要阻塞 commonPool 线程。2. 使用自定义线程池区分执行。3. CompletableFuture 异步方法传自定义 Executor。', 'hard');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(21, 'JDK_SOURCE', 1, 'ForkJoinPool.WorkQueue 源码', 'WorkQueue 是 ForkJoinPool 内部的双端队列实现。约 1000 行代码，包含了 push/pop/poll 操作、工作窃取逻辑、以及空闲线程的信号机制。', '{"classPath": "java.util.concurrent.ForkJoinPool", "keyMethod": "WorkQueue"}'),
(21, 'RELATED_PROBLEM', 2, '线程池原理与核心参数', '对比 ThreadPoolExecutor 和 ForkJoinPool 的任务调度策略，理解不同线程池架构的适用场景。', '{"problemId": 14}'),
(21, 'RELATED_PROBLEM', 3, 'CompletableFuture 异步编程', 'CompletableFuture 默认使用 ForkJoinPool.commonPool()，两者关系密切。', '{"problemId": 19}'),
(21, 'RELATED_CONCEPT', 4, 'Java 8 Stream.parallel() 底层实现', '并行流使用 ForkJoinPool.commonPool() 执行，内部使用 ForkJoinTask 分解 Spliterator。理解 parallelStream 的 fork/join 机制有助于避免性能陷阱。', '{"concept": "ParallelStream"}'),
(21, 'RELATED_CONCEPT', 5, 'Actor 模型中的工作窃取', 'Akka 和 Erlang 的 Actor 模型也使用工作窃取调度 Actor 的消息处理。当一个 Actor 的消息队列为空时，调度器从其他 Actor 窃取消息。与 ForkJoinPool 的任务窃取思想一致。', '{"concept": "Actor-Model-WorkStealing"}');

-- Batch 2 完成
SELECT 'Batch 2: 题目 11-20 (10道题) 补全完成' AS result;
