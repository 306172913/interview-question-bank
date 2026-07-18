USE interview_question_bank;

-- ============================
-- BATCH 2: Java 并发编程 (10题)
-- ============================

-- 1. synchronized 关键字
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('synchronized 关键字底层原理', '# synchronized 关键字底层原理\n\n## 面试官考察意图\nsynchronized 是 Java 并发编程的基石。面试官想通过这道题判断你是否理解锁的本质——不仅是"会加锁"，更要理解锁升级过程和 JVM 层面的实现。\n\n## 核心考点\n1. 三种用法：修饰普通方法（锁实例）、静态方法（锁 Class）、代码块（锁指定对象）\n2. 锁升级过程：无锁 → 偏向锁 → 轻量级锁 → 重量级锁\n3. Mark Word 的变化：32/64 位中锁标志位的变化\n4. 重量级锁的 monitor 机制：ObjectMonitor、EntryList、WaitSet\n5. synchronized vs ReentrantLock 对比\n\n## 期望回答时长\n8-10 分钟', 'Medium', 5, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='synchronized'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# synchronized 底层原理\n\n## 1. 三种用法\n\n```java\n// 1. 普通方法 — 锁当前实例\npublic synchronized void method() { }\n\n// 2. 静态方法 — 锁 Class 对象\npublic static synchronized void staticMethod() { }\n\n// 3. 代码块 — 锁指定对象\nsynchronized (obj) { }\n```\n\n## 2. 锁升级过程（JDK 1.6+）\n\n```\n无锁 → 偏向锁 → 轻量级锁（CAS 自旋） → 重量级锁（系统调用 mutex）\n         ↑                                      \n    第一个线程获得    CAS 竞争失败次数达阈值\n```\n\n**偏向锁（Biased Locking）**：Mark Word 记录线程 ID。同一线程再次进入，直接通过。\n**轻量级锁**：CAS 将 Mark Word 替换为 Lock Record 指针。失败则自旋等待。\n**重量级锁**：自旋超过阈值 → 膨胀为 monitor（调用 OS mutex），线程挂起进入 EntryList。\n\n## 3. Monitor 机制\n\n```\nObjectMonitor {\n    _owner;       // 持有锁的线程\n    _EntryList;   // 阻塞等待锁的线程队列\n    _WaitSet;     // wait() 后进入的等待队列\n    _recursions;  // 重入次数\n}\n```\n\n- `wait()`：释放锁，进入 WaitSet，等待 notify\n- `notify()`：从 WaitSet 随机唤醒一个 → EntryList\n- `notifyAll()`：唤醒 WaitSet 全部 → EntryList\n\n## 4. synchronized vs ReentrantLock\n\n| 维度 | synchronized | ReentrantLock |\n|------|-------------|---------------|\n| 实现 | JVM 关键字 | JDK API (AQS) |\n| 锁释放 | 自动（代码块结束/异常） | 手动 try-finally |\n| 可中断 | 不支持 | lockInterruptibly() |\n| 公平锁 | 非公平 | 可选公平/非公平 |\n| 条件 | 单一 wait/notify | 多个 Condition |\n| 性能 | JDK 1.8+ 两者接近 | 1.6 前 ReentrantLock 更好 |\n\n**选择原则**：能用 synchronized 就用（更简洁），需要高级特性（可中断、超时、多条件）才用 ReentrantLock。', 'Java', '-', '-', 'general', 0);

SET @s_id = LAST_INSERT_ID();

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(@s_id, 1, '说出三种用法和锁的对象', '普通方法锁 this，静态方法锁 Class，代码块锁指定对象。锁的对象不能变（final 引用）', 'P0'),
(@s_id, 2, '画出锁升级过程', '无锁→偏向→轻量级→重量级。每次升级不可逆（批量重偏向除外）。Mark Word 中锁标志位从 01→01→00→10 逐步变化', 'P1'),
(@s_id, 3, '解释 Monitor 的等待唤醒机制', 'EntryList 存竞争锁的线程，WaitSet 存 wait() 的线程。notify 从 WaitSet→EntryList，不是直接获得锁', 'P1');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(@s_id, NULL, 1, 1, '说到锁升级时', '偏向锁在什么情况下会被撤销？', '想想 hashCode 和偏向锁的关系', '偏向锁撤销的几种情况：\n1. **调用 hashCode()**：偏向锁的 Mark Word 里没有空间同时存线程 ID 和 hashCode，所以调用 hashCode 会撤销偏向锁\n2. **偏向锁批量重偏向（Bulk Rebias）**：当一个类的实例频繁被不同线程访问，JVM 会将该类的偏向锁模式改为"可重偏向"\n3. **批量撤销（Bulk Revoke）**：重偏向达到一定次数后，JVM 彻底禁用该类的偏向锁\n\nJava 15 开始默认关闭偏向锁（因为现代应用线程池模式下收益不大），Java 21 已标记 deprecated', 'Hard');


-- 2. volatile 关键字
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('volatile 关键字的原理与使用场景', '# volatile 关键字\n\n## 核心考点\n1. 两大作用：保证可见性 + 禁止指令重排\n2. 内存屏障：StoreStore / StoreLoad / LoadLoad / LoadStore\n3. 不保证原子性：i++ 仍然是三步操作\n4. 经典场景：DCL 单例的两次判空\n5. happens-before 规则\n\n## 期望回答时长\n5-7 分钟', 'Medium', 5, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='volatile'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# volatile 详解\n\n## 1. 两大作用\n\n**可见性**：一个线程修改 volatile 变量后，立即回写到主内存，其他线程读到的是最新值。\n\n**禁止指令重排**：通过内存屏障防止 JIT/CPU 重排指令。\n\n## 2. 内存屏障（Memory Barrier）\n\n| 屏障 | 禁止的重排 |\n|------|-----------|\n| LoadLoad | Load1 → Load2 不能重排 |\n| StoreStore | Store1 → Store2 不能重排 |\n| LoadStore | Load1 → Store2 不能重排 |\n| StoreLoad | Store1 → Load2 不能重排（最重量级） |\n\nvolatile 写：前面插入 StoreStore，后面插入 StoreLoad。\nvolatile 读：后面插入 LoadLoad + LoadStore。\n\n## 3. DCL 单例（经典面试题）\n\n```java\npublic class Singleton {\n    private static volatile Singleton instance;  // volatile 必加！\n\n    public static Singleton getInstance() {\n        if (instance == null) {                  // 第一次判空（不用加锁）\n            synchronized (Singleton.class) {\n                if (instance == null) {          // 第二次判空\n                    instance = new Singleton();  // ①分配内存 ②初始化 ③赋值引用\n                }\n            }\n        }\n        return instance;\n    }\n}\n```\n\n**为什么必须 volatile？** ①→②→③ 可能被 JIT 重排为 ①→③→②。如果线程 A 执行到 ③（引用已非 null 但未初始化），线程 B 看到 instance != null，直接返回了一个半初始化的对象 → 崩溃。volatile 禁止了这个重排。\n\n## 4. volatile 不保证原子性\n\n```java\nvolatile int count = 0;\ncount++;  // 读+加+写，三步操作，volatile 不保证\n// 正确做法：AtomicInteger.getAndIncrement()\n```', 'Java', '-', '-', 'general', 0);

SET @s_id = LAST_INSERT_ID();

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(@s_id, 1, '可见性+禁止重排，不保原子性', 'volatile 解决多核缓存一致性问题（MESI 协议），内存屏障禁止 JIT 重排。但 i++ 三步操作仍需 AtomicInteger', 'P0'),
(@s_id, 2, 'DCL 单例为什么必须加 volatile', 'new 对象不是原子操作：分配内存→初始化→赋值引用。重排后引用非 null 但对象未初始化，其他线程读到半成品。volatile 禁止此重排', 'P0'),
(@s_id, 3, '理解内存屏障', 'volatile 写前 StoreStore、写后 StoreLoad；volatile 读后 LoadLoad+LoadStore。底层对应 lock 前缀指令（x86）或 lwsync（ARM）', 'P1');


-- 3. AQS 框架
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('AQS（AbstractQueuedSynchronizer）框架原理', '# AQS 框架原理\n\n## 面试官考察意图\nAQS 是 JUC 并发包的基石。理解了 AQS，ReentrantLock、CountDownLatch、Semaphore、ReentrantReadWriteLock 都能一通百通。\n\n## 核心考点\n1. AQS 的双向 CLH 队列 + state 变量\n2. 独占模式（Exclusive）vs 共享模式（Shared）\n3. 模板方法模式：tryAcquire/tryRelease 由子类实现\n4. ReentrantLock 的公平锁 vs 非公平锁实现\n5. Condition 的实现原理（条件队列）\n\n## 期望回答时长\n8-10 分钟', 'Hard', 5, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='AQS'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# AQS 框架\n\n## 1. 核心结构\n\n```java\npublic abstract class AbstractQueuedSynchronizer {\n    // 同步状态（关键！）\n    private volatile int state;\n\n    // CLH 队列：头节点（获得锁的线程）+ 等待节点\n    private transient volatile Node head;\n    private transient volatile Node tail;\n\n    // 需要子类实现的方法\n    protected boolean tryAcquire(int arg);\n    protected boolean tryRelease(int arg);\n    protected int tryAcquireShared(int arg);\n    protected boolean tryReleaseShared(int arg);\n    protected boolean isHeldExclusively();\n}\n```\n\n**state 的含义**：\n- ReentrantLock：state = 0 未锁，state ≥ 1 已锁（重入次数）\n- CountDownLatch：state = 门栓数量\n- Semaphore：state = 剩余许可数\n\n## 2. 独占模式（ReentrantLock）\n\n```java\n// 非公平锁的 tryAcquire\nfinal boolean nonfairTryAcquire(int acquires) {\n    int c = getState();\n    if (c == 0) {\n        if (compareAndSetState(0, acquires)) {  // CAS 抢锁\n            setExclusiveOwnerThread(current);\n            return true;\n        }\n    } else if (current == getExclusiveOwnerThread()) {\n        // 重入：state += acquires\n        setState(c + acquires);\n        return true;\n    }\n    return false;  // 没抢到 → 入队\n}\n```\n\n## 3. 公平 vs 非公平锁\n\n**公平锁**：`tryAcquire` 先检查队列前面有没有等待者，有则放弃。\n**非公平锁**：直接 CAS 抢，不管队列。\n\n非公平锁吞吐量更高（减少线程切换），但可能导致"饥饿"。\n\n## 4. 共享模式（CountDownLatch）\n\n```java\n// tryAcquireShared：state == 0 时放行\nprotected int tryAcquireShared(int acquires) {\n    return (getState() == 0) ? 1 : -1;\n}\n\n// tryReleaseShared：CAS 递减 state\nprotected boolean tryReleaseShared(int releases) {\n    for (;;) {\n        int c = getState();\n        if (c == 0) return false;\n        int nextc = c - 1;\n        if (compareAndSetState(c, nextc)) return nextc == 0;\n    }\n}\n```\n\n## 5. JUC 依赖 AQS 的工具\n\n| 工具 | 模式 | state 含义 |\n|------|------|-----------|\n| ReentrantLock | 独占 | 重入次数 |\n| ReentrantReadWriteLock | 独占+共享 | 高16位=读锁数, 低16位=写锁 |\n| Semaphore | 共享 | 剩余许可 |\n| CountDownLatch | 共享 | 剩余 count |\n| CyclicBarrier | 基于 ReentrantLock | - |', 'Java', '-', '-', 'optimal', 0);


-- 4. 线程池
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('线程池原理与核心参数', '# 线程池 ThreadPoolExecutor\n\n## 核心考点\n1. 7 个核心参数：corePoolSize / maxPoolSize / keepAliveTime / unit / workQueue / threadFactory / handler\n2. 执行流程：core → queue → max → reject\n3. 四种拒绝策略：Abort / CallerRuns / Discard / DiscardOldest\n4. 四种内置线程池：Fixed / Cached / Single / Scheduled，为什么不推荐 Executors 创建？\n5. 线程池状态流转：RUNNING → SHUTDOWN → STOP → TIDYING → TERMINATED\n\n## 期望回答时长\n6-8 分钟', 'Medium', 5, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='线程池'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# 线程池原理\n\n## 1. 7 核心参数\n\n```java\nnew ThreadPoolExecutor(\n    corePoolSize,      // 核心线程数\n    maximumPoolSize,   // 最大线程数\n    keepAliveTime,     // 空闲线程存活时间\n    unit,              // 时间单位\n    workQueue,         // 阻塞队列\n    threadFactory,     // 线程工厂\n    handler            // 拒绝策略\n);\n```\n\n## 2. 任务执行流程\n\n```\n任务提交\n  ├─ 当前线程 < corePoolSize？ → 创建新线程执行\n  ├─ 队列未满？ → 放入 workQueue\n  ├─ 当前线程 < maxPoolSize？ → 创建新线程执行\n  └─ 以上都不满足 → 拒绝策略\n```\n\n**关键理解**：只有队列满了才会创建超过 corePoolSize 的线程。\n\n## 3. 拒绝策略\n\n| 策略 | 行为 |\n|------|------|\n| AbortPolicy | 抛 RejectedExecutionException（默认） |\n| CallerRunsPolicy | 由提交任务的线程自己执行 |\n| DiscardPolicy | 直接丢弃，不抛异常 |\n| DiscardOldestPolicy | 丢弃队列最老的任务，重试提交 |\n\n## 4. 为什么不用 Executors？\n\n- `newFixedThreadPool`：队列是 LinkedBlockingQueue（无界！），可能 OOM\n- `newCachedThreadPool`：maxPoolSize = Integer.MAX_VALUE，无限创建线程\n- `newScheduledThreadPool`：同上\n- **阿里规约**：强制用 ThreadPoolExecutor 显式指定参数', 'Java', '-', '-', 'general', 0);


-- 5. ThreadLocal
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('ThreadLocal 原理与内存泄漏问题', '# ThreadLocal 原理\n\n## 核心考点\n1. ThreadLocalMap：每个 Thread 内部持有的 Map，key 是 ThreadLocal 的弱引用\n2. set/get 原理：通过 Thread.currentThread() 获取当前线程的 ThreadLocalMap\n3. 内存泄漏原因：key 是弱引用被 GC 了，value 是强引用仍在 Entry 中\n4. 解决方法：调用 remove() 或使用 static ThreadLocal\n5. 应用场景：事务管理、日志上下文、PageHelper 分页\n\n## 期望回答时长\n4-6 分钟', 'Medium', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='线程池'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# ThreadLocal 详解\n\n## 1. 数据结构\n\n```java\n// 每个 Thread 都有一个 ThreadLocalMap\nThread.threadLocals → ThreadLocalMap {\n    Entry[] table;  // 每个 Entry 的 key 是 WeakReference<ThreadLocal>\n}\n```\n\n**注意**：不是 ThreadLocal 里存 Map！是 **Thread 里存 ThreadLocalMap**，ThreadLocal 只是 key。\n\n## 2. set/get 流程\n\n```java\n// ThreadLocal.set()\npublic void set(T value) {\n    Thread t = Thread.currentThread();          // 1. 获取当前线程\n    ThreadLocalMap map = getMap(t);              // 2. 获取该线程的 ThreadLocalMap\n    if (map != null) map.set(this, value);       // 3. key=this(ThreadLocal), value=值\n    else createMap(t, value);\n}\n```\n\n## 3. 内存泄漏分析\n\n```\nThread → ThreadLocalMap → Entry[] → Entry\n                                    ├─ key: WeakReference<ThreadLocal>\n                                    └─ value: 强引用\n```\n\n- ThreadLocal 没有其他强引用 → GC 回收 → key 变为 null\n- **但 value 仍然被 Entry 强引用**，无法回收\n- 只要 Thread 还活着（线程池的线程几乎永远活着），value 就泄漏了\n\n**解决方案**：\n1. 每次使用完调用 `remove()`（强制清理）\n2. ThreadLocal 声明为 static\n3. 使用 try-finally 保证 remove', 'Java', 'O(1)', 'O(n)', 'general', 0);


-- 6. ReentrantLock
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('ReentrantLock 与 Condition 原理', '# ReentrantLock 原理\n\n## 核心考点\n1. 基于 AQS 的独占锁实现\n2. 可重入：state 记录重入次数\n3. 公平锁 vs 非公平锁：tryAcquire 的实现差异\n4. Condition：await/signal 原理（条件队列）\n5. synchronized vs ReentrantLock 选择场景\n\n## 期望回答时长\n5-7 分钟', 'Medium', 4, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='AQS'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# ReentrantLock\n\n## 1. 可重入实现\n\n```java\n// state 记录持有计数\nprotected final boolean tryAcquire(int acquires) {\n    Thread current = Thread.currentThread();\n    int c = getState();\n    if (c == 0) {\n        if (compareAndSetState(0, acquires)) {  // 首次获取\n            setExclusiveOwnerThread(current);\n            return true;\n        }\n    } else if (current == getExclusiveOwnerThread()) {\n        setState(c + acquires);  // 重入：state 累加\n        return true;\n    }\n    return false;\n}\n```\n\n释放时 state 递减，减到 0 才真正释放。\n\n## 2. Condition 原理\n\n```java\nLock lock = new ReentrantLock();\nCondition notFull = lock.newCondition();\nCondition notEmpty = lock.newCondition();\n\n// 生产者\nlock.lock();\nwhile (queue.isFull()) notFull.await();  // 挂起到条件队列\nqueue.put(item);\nnotEmpty.signal();  // 唤醒一个等待 notEmpty 的线程\nlock.unlock();\n```\n\n每个 Condition 内部维护一条**条件队列**（单向链表）。await 将线程从 AQS 同步队列移到条件队列；signal 将线程从条件队列移回同步队列。\n\n## 3. 为什么 ReentrantLock 比 synchronized 更灵活？\n- 可中断获取锁：`lockInterruptibly()`\n- 超时获取：`tryLock(timeout, unit)`\n- 多个条件队列：Condition（synchronized 只有一个 wait set）\n- 可查是否持有锁：`isHeldByCurrentThread()`', 'Java', '-', '-', 'general', 0);


-- 7. CAS 与原子类
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('CAS 原理与原子类（AtomicInteger/LongAdder）', '# CAS 与原子类\n\n## 核心考点\n1. CAS（Compare And Swap）：三个操作数（内存地址、预期值、新值），硬件原子指令\n2. ABA 问题及解决方案（AtomicStampedReference）\n3. 自旋 CAS 的 CPU 开销\n4. AtomicInteger → LongAdder：分治思想的演进\n5. LongAdder 的 Striped64 实现：base + Cell[]\n\n## 期望回答时长\n5-7 分钟', 'Medium', 4, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) SELECT @p_id, id FROM t_tag WHERE name IN ('AQS', '线程池');

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# CAS 与原子类\n\n## 1. CAS 原理\n\n```java\n// Unsafe.compareAndSwapInt\npublic final native boolean compareAndSwapInt(Object o, long offset, int expected, int x);\n// CPU 层面对应 cmpxchg 指令（x86）+ lock 前缀\n```\n\nCAS 是**无锁**的乐观并发策略。失败不阻塞，重新读取最新值再试。\n\n## 2. ABA 问题\n\n线程 1：读 A → 准备改为 C\n线程 2：A → B → A\n线程 1 的 CAS 仍然成功 ← 不知道中间变过\n\n**解决**：`AtomicStampedReference<V>`（加版本号）\n\n## 3. AtomicInteger vs LongAdder\n\n| 维度 | AtomicInteger | LongAdder |\n|------|--------------|-----------|\n| 原理 | CAS 自旋单变量 | base + Cell[] 分治 |\n| 高并发 | 性能急剧下降 | 吞吐量高 10 倍 |\n| 内存 | 4/8 字节 | base + N 个 Cell |\n| sum() | O(1) | O(N)（遍历 Cell） |\n| 精度 | 精确 | sum 时可能不是精确值 |\n\n**选择**：统计计数器用 LongAdder，需要精确值的用 AtomicInteger。', 'Java', '-', '-', 'general', 0);


-- 8. CountDownLatch / CyclicBarrier / Semaphore
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('CountDownLatch、CyclicBarrier、Semaphore 的区别', '# JUC 三大同步工具类\n\n## 核心考点\n1. CountDownLatch：一次性门栓，计数器减到 0 后不可重置\n2. CyclicBarrier：可循环使用的栅栏，所有线程到齐后放行\n3. Semaphore：信号量，控制同时访问资源的线程数\n4. 三者都是基于 AQS 的共享模式实现\n\n## 期望回答时长\n4-5 分钟', 'Easy', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='AQS'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# 三大同步工具类\n\n| 工具 | 用途 | 可重用 | 计数方向 |\n|------|------|--------|----------|\n| CountDownLatch | 一个线程等待 N 个线程完成 | 否 | 递减 |\n| CyclicBarrier | N 个线程互相等待 | 是 | 递增 |\n| Semaphore | 控制同时访问资源的线程数 | 是（许可归还） | 递减 |\n\n**CountDownLatch**：主线程等子线程\n```java\nCountDownLatch latch = new CountDownLatch(3);\n// 子线程中 latch.countDown();\n// 主线程 latch.await();\n```\n\n**CyclicBarrier**：所有线程到齐后一起出发\n```java\nCyclicBarrier barrier = new CyclicBarrier(3, () -> log(\"全部到齐\"));\n// 每个线程调用 barrier.await();\n```\n\n**Semaphore**：限流\n```java\nSemaphore semaphore = new Semaphore(5);  // 最多 5 个并发\nsemaphore.acquire();  // 获取许可\ntry { ... }\nfinally { semaphore.release(); }\n```', 'Java', '-', '-', 'general', 0);


-- 9. CompletableFuture
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('CompletableFuture 异步编程', '# CompletableFuture\n\n## 核心考点\n1. Future 的局限：阻塞 get()、不能链式回调、不能组合\n2. 核心方法：supplyAsync / thenApply / thenCompose / thenCombine\n3. 异常处理：exceptionally / handle\n4. 并行调用：allOf / anyOf\n5. 线程池选择：默认 ForkJoinPool.commonPool()，也可自定义\n\n## 期望回答时长\n4-5 分钟', 'Medium', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='线程池'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# CompletableFuture\n\n## 1. Future 的痛点\n\n```java\nFuture<String> future = executor.submit(task);\nString result = future.get();  // 阻塞！不能做其他事\n```\n\n## 2. CompletableFuture 链式调用\n\n```java\nCompletableFuture.supplyAsync(() -> getUser(userId))        // 异步获取用户\n    .thenApply(user -> user.getName())                       // 转换\n    .thenAccept(name -> System.out.println(name))            // 消费\n    .exceptionally(ex -> { log.error(ex); return null; });   // 异常\n```\n\n## 3. 组合多个 Future\n\n```java\nCompletableFuture<String> f1 = CompletableFuture.supplyAsync(() -> getUser(1L));\nCompletableFuture<String> f2 = CompletableFuture.supplyAsync(() -> getUser(2L));\n\n// 全部完成\nCompletableFuture<Void> all = CompletableFuture.allOf(f1, f2);\n\n// 任意一个完成\nCompletableFuture<Object> any = CompletableFuture.anyOf(f1, f2);\n\n// 组合结果\nCompletableFuture<String> combined = f1.thenCombine(f2, (r1, r2) -> r1 + \",\" + r2);\n```\n\n## 4. 线程池注意事项\n\n默认用 `ForkJoinPool.commonPool()`（CPU 密集型 OK，IO 密集型自定义线池）：\n```java\nExecutor ioPool = Executors.newFixedThreadPool(10);\nCompletableFuture.supplyAsync(ioTask, ioPool);\n```', 'Java', '-', '-', 'general', 0);


-- 10. ForkJoinPool 与并行流
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('ForkJoinPool 与工作窃取算法', '# ForkJoinPool\n\n## 核心考点\n1. 分治思想：把大任务拆成小任务并行执行，合并结果\n2. 工作窃取（Work Stealing）：空闲线程从繁忙线程的队列尾部"偷"任务\n3. 双端队列：自己从头部取任务，别人从尾部偷\n4. 与普通线程池的区别\n5. 并行流（parallelStream）底层就是 ForkJoinPool.commonPool()\n\n## 期望回答时长\n4-5 分钟', 'Medium', 2, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='线程池'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# ForkJoinPool\n\n## 1. 核心思想\n\n```java\n// 递归任务\nclass SumTask extends RecursiveTask<Long> {\n    protected Long compute() {\n        if (high - low <= THRESHOLD) return directCompute();\n        SumTask left = new SumTask(low, mid);\n        SumTask right = new SumTask(mid, high);\n        left.fork();              // 提交左任务\n        Long rightResult = right.compute();\n        Long leftResult = left.join();  // 等待左任务\n        return leftResult + rightResult;\n    }\n}\n```\n\n## 2. 工作窃取\n\n每个工作线程有自己的**双端队列**：\n- 自己从队头取（LIFO）—— 刚 fork 的任务大概率还在缓存里\n- 别人从队尾偷（FIFO）—— 偷大任务（更早创建的），减少窃取次数\n\n## 3. vs 普通线程池\n\n| 维度 | ThreadPoolExecutor | ForkJoinPool |\n|------|-------------------|-------------|\n| 任务模式 | 独立任务 | 递归可分解 |\n| 队列 | 共享阻塞队列 | 每线程双端队列 |\n| 空闲线程 | 等待 | 窃取任务 |\n| 适用 | IO 密集型 | CPU 密集型 |\n\n## 4. parallelStream 陷阱\n\n```java\n// 默认用 commonPool，线程数 = CPU 核数 - 1\nlist.parallelStream().forEach(...);  // IO 操作会阻塞所有并行流！\n```\nIO 密集任务必须指定自定义 ForkJoinPool。', 'Java', '-', '-', 'general', 0);


SELECT 'Batch 2: 并发编程 10 题导入完成!' AS message;
