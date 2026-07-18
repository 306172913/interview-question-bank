-- =============================================
-- 完善 HashMap 和 ConcurrentHashMap 的题目内容
-- =============================================
USE interview_question_bank;

-- =============================================
-- 1. 更新 HashMap 题目描述
-- =============================================
UPDATE t_problem SET description = '# HashMap 底层实现原理

## 面试官考察意图
HashMap 是 Java 面试中**最高频**的题目之一，考察候选人对数据结构的理解深度、源码阅读能力和工程实践意识。面试官希望通过这道题判断：
- 是否真正读过源码，还是只会背八股文
- 能否在工程中根据场景选择合适的数据结构
- 对 JDK 版本演进的理解（1.7 → 1.8 的重大重构）

## 核心考点
1. **数据结构设计**：数组 + 链表 + 红黑树，为什么这样设计？各自的优缺点是什么？
2. **Hash 算法**：如何计算下标？`(n-1) & hash` 的数学原理，为什么扩容是 2 的幂？
3. **put/get 流程**：从源码角度走一遍完整链路
4. **扩容机制**：什么时候扩？扩多少？JDK 1.7 和 1.8 的 rehash 有什么区别？
5. **线程安全**：HashMap 为什么不安全？多线程下会出现什么问题？
6. **JDK 版本演进**：1.7 头插法 → 1.8 尾插法，为什么引入红黑树？

## 期望回答时长
8-12 分钟（这是一道中等难度的核心题，面试官期望你讲深讲透）' WHERE id = 1;

-- =============================================
-- 2. 更新 ConcurrentHashMap 题目描述
-- =============================================
UPDATE t_problem SET description = '# ConcurrentHashMap 如何保证线程安全

## 面试官考察意图
这是 HashMap 的"进阶版"，通常在候选人回答完 HashMap 后自然过渡。考察的是**并发编程**的核心能力——面试官想知道你是否理解"线程安全"不仅仅是加锁，而是在正确性和性能之间做权衡。

## 核心考点
1. **JDK 1.7 分段锁（Segment）**：锁粒度、并发度、rehash 流程
2. **JDK 1.8 CAS + synchronized**：为什么放弃分段锁？CAS 的 ABA 问题如何避免？
3. **size() 计数**：多线程下如何统计元素数量？baseCount + CounterCell 的设计思想（类比 LongAdder）
4. **扩容机制**：多线程协同扩容（transfer），如何分配迁移区间？
5. **与 Hashtable / Collections.synchronizedMap 的对比**：为什么 ConcurrentHashMap 性能更好？
6. **特殊节点的处理**：TreeBin、ForwardingNode、ReservationNode 各自的作用

## 期望回答时长
10-15 分钟（这是一道 Hard 级别的题目，需要结合源码深入分析）' WHERE id = 2;

-- =============================================
-- 3. 完善 HashMap 题解（方案1：标准解答）
-- =============================================
UPDATE t_solution SET content = '# HashMap 底层实现原理 — 标准解答

## 1. 数据结构总览

HashMap 采用 **数组 + 链表 + 红黑树** 的复合数据结构：

```
数组（table）
  │
  ├── [0] → Node → Node → ... (链表，长度 < 8)
  ├── [1] → TreeNode ↔ TreeNode ↔ ... (红黑树，长度 ≥ 8 且 table.length ≥ 64)
  ├── [2] → null
  ├── ...
  └── [n-1] → Node → null
```

### JDK 1.7 vs JDK 1.8 核心差异

| 维度 | JDK 1.7 | JDK 1.8 |
|------|---------|---------|
| 数据结构 | 数组 + 链表 | 数组 + 链表 + 红黑树 |
| 插入方式 | 头插法（新节点插在链表头部） | 尾插法（新节点插在链表尾部） |
| Hash 计算 | 4 次位运算 + 5 次异或 | 高 16 位异或低 16 位（1 次） |
| 扩容条件 | size ≥ threshold && table[i] != null | size > threshold |
| Rehash | 全部重新计算位置 | 利用 `hash & oldCap` 分流 |

## 2. 核心源码解析

### 2.1 Hash 函数 — 为什么高 16 位异或低 16 位？

```java
static final int hash(Object key) {
    int h;
    return (key == null) ? 0 : (h = key.hashCode()) ^ (h >>> 16);
}
```

**设计意图**：当 table 长度较小时（如默认 16），计算下标 `(n-1) & hash` 只用到了 hash 的低几位。为了让高位也参与运算、减少碰撞，将高 16 位与低 16 位异或——这被称为**扰动函数**。

**举例**：table 长度 16（n-1=15=0b1111），只会取 hash 的低 4 位。如果不扰动，高位完全没用，碰撞率会很高。

### 2.2 put 方法 — 完整链路

```java
public V put(K key, V value) {
    return putVal(hash(key), key, value, false, true);
}

final V putVal(int hash, K key, V value, boolean onlyIfAbsent, boolean evict) {
    // 1. 数组为空 → 初始化（延迟初始化，构造时不分配内存）
    if ((tab = table) == null || (n = tab.length) == 0)
        n = (tab = resize()).length;

    // 2. 桶为空 → 直接放入
    if ((p = tab[i = (n - 1) & hash]) == null)
        tab[i] = newNode(hash, key, value, null);
    else {
        // 3. 桶不为空 → 处理冲突
        if (p.hash == hash && key.equals(p.key))      // 3a. 第一个节点就是目标
            e = p;
        else if (p instanceof TreeNode)                 // 3b. 红黑树 → 树插入
            e = ((TreeNode<K,V>)p).putTreeVal(this, tab, hash, key, value);
        else {                                          // 3c. 链表 → 遍历
            for (int binCount = 0; ; ++binCount) {
                if ((e = p.next) == null) {             // 尾插法
                    p.next = newNode(...);
                    if (binCount >= TREEIFY_THRESHOLD - 1) // 链表 ≥ 8 → 树化
                        treeifyBin(tab, hash);
                    break;
                }
                if (e.hash == hash && key.equals(e.key))
                    break;
                p = e;
            }
        }
        // 4. 覆盖旧值
        if (e != null) { V oldValue = e.value; e.value = value; return oldValue; }
    }
    // 5. 检查是否需要扩容
    if (++size > threshold) resize();
    return null;
}
```

**流程图**：
```
put(key, value)
    │
    ├─ hash(key) → 计算 hash
    ├─ table == null? → resize() 初始化
    ├─ table[i] == null? → 直接新建 Node
    └─ table[i] != null?
        ├─ 第一个节点匹配? → 覆盖
        ├─ 是 TreeNode? → 树插入
        └─ 是链表? → 遍历
            ├─ 找到相同 key → 覆盖
            └─ 遍历到尾 → 尾插
                └─ 链表长度 ≥ 8? → treeifyBin()
                    └─ table.length < 64? → resize()
                    └─ table.length ≥ 64? → 转为红黑树
└─ ++size > threshold? → resize()
```

### 2.3 扩容机制 — JDK 1.8 的高效 Rehash

```java
final Node<K,V>[] resize() {
    // 新容量 = 旧容量 * 2
    // 新阈值 = 旧阈值 * 2

    Node<K,V>[] oldTab = table;
    int oldCap = (oldTab == null) ? 0 : oldTab.length;
    int newCap = oldCap << 1;

    // ... 创建新数组 ...

    // 遍历每个桶
    for (int j = 0; j < oldCap; ++j) {
        Node<K,V> e = oldTab[j];
        if (e != null) {
            oldTab[j] = null;
            if (e.next == null)
                // 单节点：直接重算位置
                newTab[e.hash & (newCap - 1)] = e;
            else if (e instanceof TreeNode)
                // 红黑树：拆成两棵树
                ((TreeNode<K,V>)e).split(this, newTab, j, oldCap);
            else {
                // 链表：拆成高低两条链 — 这是 JDK 1.8 的关键优化
                Node<K,V> loHead = null, loTail = null;  // 低位链（位置不变）
                Node<K,V> hiHead = null, hiTail = null;  // 高位链（位置 + oldCap）

                do {
                    if ((e.hash & oldCap) == 0) {
                        // 保持原位置
                        if (loTail == null) loHead = e;
                        else loTail.next = e;
                        loTail = e;
                    } else {
                        // 移动到 原位置 + oldCap
                        if (hiTail == null) hiHead = e;
                        else hiTail.next = e;
                        hiTail = e;
                    }
                } while ((e = e.next) != null);

                if (loTail != null) { loTail.next = null; newTab[j] = loHead; }
                if (hiTail != null) { hiTail.next = null; newTab[j + oldCap] = hiHead; }
            }
        }
    }
    return newTab;
}
```

**关键优化**：`(e.hash & oldCap) == 0` 判断
- 因为容量是 2 的幂，`oldCap` 恰好是扩容前那一位的掩码
- 如果 `hash & oldCap == 0`，说明该位是 0，新位置 = 原位置
- 如果 `hash & oldCap != 0`，说明该位是 1，新位置 = 原位置 + oldCap
- 避免了 JDK 1.7 对每个节点重新 `hash % newCap` 的开销

### 2.4 树化与链化

**树化条件（两个条件都满足）**：
1. 链表长度 ≥ `TREEIFY_THRESHOLD`（8）
2. table 长度 ≥ `MIN_TREEIFY_CAPACITY`（64）
   - 如果 table 长度 < 64，**优先扩容**而不是树化

**链化条件**：
- 红黑树节点数 ≤ `UNTREEIFY_THRESHOLD`（6）时，退化为链表
- 注意 8 和 6 之间有 2 的缓冲区间，避免频繁转换

**为什么阈值是 8？**
根据泊松分布，在 hash 均匀的情况下，链表长度达到 8 的概率约为 0.00000006（亿分之六），几乎不可能发生。如果发生了，说明 hash 函数有问题或有人故意构造碰撞攻击，此时转为红黑树来防御。

## 3. 线程安全问题

HashMap **不是线程安全的**，多线程并发 put 可能导致：

| 问题 | JDK 1.7 | JDK 1.8 |
|------|---------|---------|
| 数据覆盖 | 两个线程同时 put 到同一位置，一个覆盖另一个 | 同样存在 |
| 死循环（CPU 100%） | 扩容时头插法导致链表成环 | **已修复**（尾插法不会成环） |
| 数据丢失 | resize 时 transfer 丢失数据 | 同样存在 |
| size 不准确 | size++ 不是原子操作 | 同样存在 |

**面试加分项**：举例说明实际场景 — 在 Spring 的 `DefaultSingletonBeanRegistry` 中，用 `ConcurrentHashMap` 存储单例对象，而不是 `HashMap` + 外部同步。线程安全应该交给数据结构本身保证。

## 4. 面试技巧

1. **画图说明**：面试时在白板/纸上画出数组 + 链表结构，更直观
2. **从使用场景切入**：先说你在项目中怎么用 HashMap，再说为什么看源码
3. **版本对比**：JDK 1.7 vs 1.8 的演进是高频追问点，一定要准备
4. **横向对比**：HashMap vs TreeMap vs LinkedHashMap，各自的使用场景' WHERE id = 1;

-- =============================================
-- 4. 完善 HashMap 回答重点
-- =============================================
-- 先删除旧的重点记录，重新插入（因为 solution_id=1）
DELETE FROM t_key_point WHERE solution_id = 1;

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(1, 1, '说出数组+链表+红黑树的复合结构', '数组是主干（O(1)定位），链表解决 Hash 冲突，红黑树防止链表过长退化为 O(n)。当链表 ≥ 8 且 table ≥ 64 时树化，节点 ≤ 6 时链化', 'P0'),
(1, 2, '讲清楚 put 方法的完整流程（5 步）', 'hash → 定位桶位（(n-1)&hash）→ 判空直接放 → 冲突则遍历链表/树 → 检查扩容。每一步都要讲出为什么这么设计', 'P0'),
(1, 3, '解释 hash 函数的扰动设计', '高 16 位异或低 16 位，让高位参与运算减少碰撞。因为 (n-1)&hash 只用低位，不扰动的话高位信息完全浪费', 'P1'),
(1, 4, '说明 JDK 1.8 扩容的 Rehash 优化', '用 hash & oldCap 判断节点在新数组的位置，==0 原地不动，!=0 移到原位置+oldCap。利用 2 的幂特性，避免重复计算 hash', 'P1'),
(1, 5, '对比 JDK 1.7 与 1.8 的核心变化', '头插→尾插（解决死循环）、引入红黑树（解决 hash 碰撞攻击）、hash 算法简化、扩容条件微调', 'P1'),
(1, 6, '指出 HashMap 线程不安全的 4 种表现', '数据覆盖、1.7 扩容死循环（链表成环）、数据丢失、size 不准确。给出替代方案：ConcurrentHashMap 或 Collections.synchronizedMap', 'P2'),
(1, 7, '说明扩容的触发条件和负载因子 0.75 的来历', 'size > capacity × loadFactor 时扩容。0.75 是空间与时间的折中——泊松分布实验表明这个值下链表长度期望最小。太小→频繁扩容，太大→碰撞增加', 'P2');

-- =============================================
-- 5. 完善 HashMap 追问
-- =============================================
DELETE FROM t_follow_up WHERE solution_id = 1;

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(1, NULL, 1, 1, '当你说到"数组+链表+红黑树"时', '为什么选择红黑树而不是 AVL 树或 B+ 树？', '考虑这三种树在插入、删除、查找上的性能差异', '**红黑树 vs AVL 树**：
- AVL 树严格平衡（左右子树高度差 ≤ 1），查找快但插入/删除需要大量旋转
- 红黑树是"大致平衡"（最长路径 ≤ 2×最短路径），旋转次数更少
- HashMap 中插入操作远多于单纯查找——每次 put 都可能触发插入，所以红黑树更合适

**红黑树 vs B+ 树**：
- B+ 树是为磁盘 I/O 设计的——一个节点存多个 key，减少磁盘读取次数
- HashMap 是纯内存操作，不需要考虑磁盘寻道，所以二叉搜索树即可

**面试要点**：一句话总结——"红黑树在插入删除和查找之间取得了最好的平衡，适合 HashMap 这种写操作频繁的场景"', 'Medium'),

(1, NULL, 1, 2, '当你说到扩容机制时', '为什么 HashMap 的容量必须是 2 的幂？', '从 (n-1) & hash 这个运算出发思考', '**核心原因**：为了方便用位运算代替取模。

1. **计算下标**：`index = hash % n` 可以用 `hash & (n-1)` 代替——仅在 n 是 2 的幂时成立（位运算比取模快 5-10 倍）
2. **均匀分布**：n 是 2 的幂时，n-1 的二进制全是 1，hash & (n-1) 的结果均匀分布在 [0, n-1]——如果 n 不是 2 的幂，分布会严重不均
3. **扩容优化**：JDK 1.8 中用 `hash & oldCap` 分流，也依赖 2 的幂特性

**追问自己**：如果构造函数传入初始容量 10，HashMap 会怎么处理？
→ 调用 `tableSizeFor()` 找到 ≥10 的最小 2 的幂，即 16', 'Medium'),

(1, NULL, 1, 3, '当你说到负载因子 0.75 时', '如果我设置负载因子为 0.5 或 2.0，会有什么影响？可以设成 2.0 吗？', '思考空间换时间 vs 时间换空间', '负载因子表示 HashMap 对**空间和时间的取舍**：

| 负载因子 | 优缺点 |
|----------|--------|
| 0.5（偏小） | 扩容频繁（空间换时间），碰撞少，查找快，但浪费内存 |
| 0.75（默认） | 泊松分布计算出的最优折中点 |
| 1.0（偏大） | 空间利用率高，但碰撞概率大增，链表变长，查找退化 |
| 2.0 | 技术上可以设（HashMap 允许 > 1），但极端情况下几乎所有桶都是链表，put/get 接近 O(n) |

**实际建议**：
- 内存敏感（如嵌入式）→ 适当调大
- 性能敏感（如缓存系统）→ 默认 0.75 或调小
- **非常不推荐** 设成 2.0——背离了 HashMap O(1) 的设计初衷', 'Easy'),

(1, 1, 2, 1, '关于红黑树的进一步追问', '红黑树的 5 条性质是什么？为什么这些性质能保证树是"大致平衡"的？', '背出 5 条性质只是第一步，关键是要解释每条性质的作用', '**红黑树 5 条性质**：
1. 每个节点是红色或黑色
2. 根节点是黑色
3. 每个叶子节点（NIL）是黑色
4. 如果一个节点是红色，则它的子节点必须是黑色（不能有两个连续的红节点）
5. 从任一节点到其每个叶子的所有路径包含相同数量的黑色节点

**为什么这些性质保证"大致平衡"？**
- 性质 4 和 5 共同决定了：最长路径 ≤ 2 × 最短路径
- 最短路径（全黑）：黑节点数 = N
- 最长路径（红黑交替）：最多 2N 个节点（N 黑 + N 红）
- 所以树的高度最多是 2log₂(n)，保证 O(log n) 的时间复杂度

**面试加分**：提到红黑树的三种操作——左旋、右旋、变色，插入时最多 2 次旋转即可恢复平衡', 'Hard'),

(1, 1, 2, 2, '关于树化的追问', '链表树化的阈值为什么是 8？为什么链化阈值是 6 而不是 8？', '从概率论和工程权衡两个角度思考', '**为什么树化阈值是 8？**
- 源码注释给出了泊松分布计算：在 hash 均匀的理想情况下，链表长度 k 的概率 ≈ exp(-0.5) × (0.5^k) / k!
- 链表长度 = 8 的概率约为 0.00000006（6 × 10⁻⁸），几乎不可能自然发生
- 如果发生了，大概率是恶意构造的 Hash 碰撞攻击，需要树化来防御

**为什么链化阈值是 6？**
- 不是 8（和树化阈值不同）是为了在 6-8 之间形成**缓冲区**
- 避免在临界值附近频繁树化 ↔ 链化切换（每次转换都有开销）
- 这是一种**工程上的防护设计（hysteresis）**', 'Hard'),

(1, NULL, 1, 4, '当你说完线程不安全后', 'JDK 1.7 扩容时的死循环具体是怎么形成的？画一下过程', '画两个线程同时扩容时，链表指针互相指向的图', '**JDK 1.7 死循环的根本原因**：头插法导致链表在扩容迁移时**反转顺序**。

**场景**：线程 A 和线程 B 同时扩容，A 挂起后 B 完成扩容（链表已反转），A 恢复后继续操作——此时 A 拿到的 `next` 指针指向了已经被 B 移动到新数组的节点，而那个节点的 `next` 又通过 B 的反转指向了原链表中更靠前的节点...最终形成环。

**JDK 1.8 如何修复**：
- 改用**尾插法**，不反转链表顺序
- 通过 `loHead/loTail` 和 `hiHead/hiTail` 两条链，按原顺序迁移
- 不会形成环，但不保证线程安全（数据覆盖仍然存在）

**面试要点**：JDK 1.8 只是修复了死循环，HashMap 仍然不是线程安全的！不要误以为 1.8 的 HashMap 可以安全地在多线程中使用', 'Hard');

-- =============================================
-- 6. 完善 HashMap 拓展知识
-- =============================================
DELETE FROM t_extended_knowledge WHERE solution_id = 1;

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(1, 'RELATED_PROBLEM', 1, 'ConcurrentHashMap 如何保证线程安全', 'HashMap 线程安全问题的终极解决方案 — 分段锁 → CAS+synchronized 的演进', '{"problemId": 2}'),
(1, 'RELATED_CONCEPT', 2, 'Hash 冲突的 4 种解决方案', '开放定址法（ThreadLocal）、链地址法（HashMap）、再哈希法、公共溢出区。每种方法的优缺点和典型应用场景', '{"concepts": ["开放定址法", "链地址法", "再哈希法", "公共溢出区"]}'),
(1, 'JDK_SOURCE', 3, 'HashMap.java — JDK 17 完整源码', 'java.util.HashMap 核心代码约 2400 行，重点关注 putVal/resize/treeifyBin/split 四个方法', '{"className": "java.util.HashMap", "version": "17", "keyMethods": ["putVal", "resize", "treeifyBin", "getNode", "split"]}'),
(1, 'JDK_SOURCE', 4, 'ConcurrentHashMap.java 对比阅读', '对比 CHM 的 putVal/addCount/transfer 实现，理解"线程安全"的代价是如何被最小化的', '{"className": "java.util.concurrent.ConcurrentHashMap", "version": "17"}'),
(1, 'REAL_WORLD', 5, 'MyBatis 一级缓存', 'MyBatis 的 PerpetualCache 默认实现就是 HashMap + 同步块。在 SqlSession 级别，多个查询可能并发读缓存，为什么这里用 HashMap 而不是 ConcurrentHashMap？', '{"scenario": "SqlSession 本身不是线程安全的（由 ThreadLocal 隔离），所以缓存不需要额外的线程安全开销"}'),
(1, 'REAL_WORLD', 6, 'Spring 单例池', 'DefaultSingletonBeanRegistry 使用 ConcurrentHashMap<String, Object> 存储所有单例 Bean。因为 Spring 容器本身就是多线程访问的，需要保证线程安全', '{"scenario": "Spring IoC 容器初始化时多个线程可能同时 getBean()，CHM 保证可见性和原子性"}'),
(1, 'EXTERNAL_LINK', 7, 'An introduction to optimising a hashing strategy', '一篇经典的 Hash 策略优化文章，解释了 Java HashMap hash 函数的设计演变', '{"url": "https://www.javamex.com/tutorials/collections/hash_function_technical_guide.shtml"}');

-- =============================================
-- 7. 为 ConcurrentHashMap 创建第二个题解（多解法）
-- =============================================
DELETE FROM t_key_point WHERE solution_id = 2;
DELETE FROM t_follow_up WHERE solution_id = 2;
DELETE FROM t_extended_knowledge WHERE solution_id = 2;
DELETE FROM t_solution WHERE problem_id = 2;

-- 题解1：JDK 1.8 CAS + synchronized
INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(2, 'JDK 1.8 CAS + synchronized（标准解法）', '# ConcurrentHashMap 线程安全原理 — JDK 1.8

## 1. 为什么放弃分段锁？

JDK 1.7 使用 **Segment 分段锁**（继承自 ReentrantLock），默认 16 个 Segment，每个 Segment 持有一把锁，锁住自己管辖的一小段 Hash 表。

**JDK 1.8 放弃分段锁的原因**：
1. **锁粒度不够细**：Segment 是固定的，如果一个 Segment 内热点数据多，锁竞争仍然严重
2. **内存开销大**：每个 Segment 都是一个 ReentrantLock + 独立的小 Hash 表
3. **JDK 1.8 对 synchronized 做了大量优化**（偏向锁、轻量级锁、锁粗化），性能已经不输 ReentrantLock

## 2. JDK 1.8 的核心设计：CAS + synchronized

### 2.1 数据结构

```java
// 关键常量
static final int MOVED     = -1;  // ForwardingNode 的 hash（表在扩容中）
static final int TREEBIN   = -2;  // TreeBin 的 hash（桶是红黑树）
static final int RESERVED  = -3;  // ReservationNode 的 hash（占位，computeIfAbsent 用）

// 特殊节点类型
static class Node<K,V> {
    final int hash;
    final K key;
    volatile V val;          // volatile 保证可见性
    volatile Node<K,V> next; // volatile 保证可见性
}

static final class ForwardingNode<K,V> extends Node<K,V> {
    final Node<K,V>[] nextTable;  // 指向新表
    // 扩容期间，查找到此节点时自动转发到新表
}

static final class TreeBin<K,V> extends Node<K,V> {
    TreeNode<K,V> root;
    // 红黑树的根节点，对树的读写加锁
}
```

### 2.2 put 方法 — 分段加锁的精髓

```java
final V putVal(K key, V value, boolean onlyIfAbsent) {
    // 1. 计算 hash，spread() = h ^ (h >>> 16) & 0x7fffffff（保证正数）
    int hash = spread(key.hashCode());

    for (Node<K,V>[] tab = table;;) {
        // 2. 数组为空 → CAS 初始化（多线程竞争初始化！）
        if (tab == null || (n = tab.length) == 0)
            tab = initTable();

        // 3. 桶为空 → CAS 放入（不上锁！这是 CHM 高性能的关键）
        else if ((f = tabAt(tab, i = (n - 1) & hash)) == null) {
            if (casTabAt(tab, i, null, new Node<K,V>(hash, key, value, null)))
                break;  // CAS 成功就退出，不阻塞
        }

        // 4. 正在扩容 → 帮助扩容（多线程协同！）
        else if ((fh = f.hash) == MOVED)
            tab = helpTransfer(tab, f);

        // 5. 桶不为空且不在扩容 → synchronized 锁住桶首节点
        else {
            synchronized (f) {   // ❗只锁这一个桶，不是整个表
                if (tabAt(tab, i) == f) {  // 双重检查
                    if (fh >= 0) {      // 链表
                        // ... 遍历链表，找到或尾插 ...
                    } else if (f instanceof TreeBin) {  // 红黑树
                        // ... 树插入 ...
                    }
                }
            }
        }
    }
    // 6. 计数（类似 LongAdder 的设计）
    addCount(1L, binCount);
    return null;
}
```

**设计精髓总结**：
- 桶为空 → **CAS 无锁**写入（最快路径）
- 桶不为空 → **synchronized 锁桶首节点**（只锁一个桶）
- 正在扩容 → **帮助扩容**（多线程协同）
- 初始化表 → **CAS 竞争**，只有一个线程初始化

### 2.3 size() — 如何高效计数？

ConcurrentHashMap 的 size 统计借鉴了 **LongAdder** 的分治思想：

```java
// 两种计数方式
private transient volatile long baseCount;         // 基础计数（无竞争时 CAS 更新）
private transient volatile CounterCell[] counterCells; // 竞争时分散到多个 Cell

final long sumCount() {
    CounterCell[] as = counterCells;
    long sum = baseCount;
    if (as != null) {
        for (int i = 0; i < as.length; ++i) {
            CounterCell a = as[i];
            if (a != null) sum += a.value;
        }
    }
    return sum;
}
```

**设计思路**：
1. 无竞争时，CAS 更新 `baseCount`
2. CAS 失败（有竞争）→ 随机分配到一个 `CounterCell`，CAS 更新那个 Cell
3. `size()` 时累加 baseCount + 所有 CounterCell
4. 和 LongAdder 完全相同的设计哲学：**用空间换竞争**

### 2.4 扩容 — 多线程协同

```java
private final void transfer(Node<K,V>[] tab, Node<K,V>[] nextTab) {
    // stride：每个线程负责迁移的桶区间大小（至少 16）
    int stride = (NCPU > 1) ? (n >>> 3) / NCPU : n;

    // transferIndex 从 n 递减到 0，每个线程领一个区间
    // 线程1: [transferIndex-stride, transferIndex)
    // 线程2: [transferIndex-2*stride, transferIndex-stride)
    // ...

    ForwardingNode<K,V> fwd = new ForwardingNode<K,V>(nextTab);

    while (advance) {
        // CAS 分配迁移区间
        // 线性倒序分配：从数组末尾开始，每个线程认领 stride 个桶
    }

    // 对每个桶：
    //   - 为空 → CAS 放入 ForwardingNode（标记已迁移）
    //   - 已有 ForwardingNode → 跳过（已被其他线程处理）
    //   - 有数据 → synchronized(f) 锁住桶首节点，迁移到新表
}
```

**协同扩容的关键**：
- `transferIndex` 用 CAS 分配，每个线程领一段
- 完成自己负责的区间后，检查是否全部完成
- 如果正在扩容，put 线程会调用 `helpTransfer` 帮忙迁移（**不阻塞等待**！）

## 3. 与 Hashtable 的对比

| 维度 | ConcurrentHashMap (1.8) | Hashtable | Collections.synchronizedMap |
|------|-------------------------|-----------|----------------------------|
| 锁粒度 | 桶级别锁 | 锁整个表（synchronized 方法） | 锁整个包装对象 |
| 读操作 | 无锁（volatile 保证可见性） | 需要锁 | 需要锁 |
| 写操作 | CAS + synchronized（桶） | synchronized | synchronized |
| 并发扩容 | 多线程协同 | 不支持 | 不支持 |
| 迭代器 | 弱一致性（不抛 ConcurrentModificationException） | 强一致性 | 强一致性 |
| null 键值 | **不允许**（防止二义性：get 返回 null 是没找到还是值为 null？） | 不允许 | 取决于原 Map |

## 4. 面试技巧

1. **从 JDK 1.7 → 1.8 的演进切入**：展示你对技术演变的思考，而不是罗列知识点
2. **强调"CAS 无锁"作为最快路径**：这是 CHM 超越 Hashtable 的核心原因
3. **size() 的 LongAdder 思想**：展示你跨组件理解 JDK 并发工具的设计一致性
4. **多线程协同扩容**：面试官最喜欢追问的点，准备画图说明', 'Java', 'O(1) 平均', 'O(n)', 'optimal', 0);

SET @sol2_id = LAST_INSERT_ID();

-- =============================================
-- 8. ConcurrentHashMap 重点
-- =============================================
INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(@sol2_id, 1, '讲出 JDK 1.7→1.8 的锁演进：分段锁→CAS+synchronized', '1.7 用 Segment 继承 ReentrantLock，锁粒度粗、内存开销大。1.8 改为桶首节点加锁，配合 CAS 实现无锁写入。原因是 synchronized 在 1.8 已大幅优化', 'P0'),
(@sol2_id, 2, '说清楚 put 的三种并发路径', '桶为空→CAS 无锁写（最快）；桶不为空→synchronized(f) 锁桶首节点；正在扩容→helpTransfer 协同迁移。三种路径展示了 CHM 对"正确性+性能"的极致追求', 'P0'),
(@sol2_id, 3, '解释 size() 的 LongAdder 分治设计', 'baseCount（无竞争 CAS）+ CounterCell[]（有竞争时分散更新）。size() = 累加 baseCount + 所有 CounterCell。用空间换锁竞争——和 LongAdder 完全一致的思路', 'P1'),
(@sol2_id, 4, '多线程协同扩容（transfer）', 'transferIndex 倒序分配区间，每个线程 CAS 认领 stride 个桶。完成一个桶就放 ForwardingNode 标记。读线程遇到 ForwardingNode 自动转发到新表——读不阻塞、写帮扩容', 'P1'),
(@sol2_id, 5, '对比 Hashtable 和 Collections.synchronizedMap', 'Hashtable 锁全表（读写都阻塞），CHM 锁单桶（读无锁）。从并发度、null 支持、迭代器一致性三个维度对比。一句话："CHM 把锁从方法级降到了桶级别"', 'P1'),
(@sol2_id, 6, '知道 CHM 为什么不允许 null 键值', 'HashMap 允许 null 键值是因为单线程下 get(null) 能区分"找到了 null 值"和"没找到"。CHM 多线程下 get(null) 返回 null 无法区分这两种情况——存在二义性', 'P2');

-- =============================================
-- 9. ConcurrentHashMap 追问
-- =============================================
INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(@sol2_id, NULL, 1, 1, '当你说到 CAS 时', 'CAS 的 ABA 问题是什么？ConcurrentHashMap 中有 ABA 问题吗？', '思考哪些场景需要"值从 A 变 B 再变回 A"的检测', '**CAS 的 ABA 问题**：线程 1 读到值 A，准备 CAS 设为 C。但在 CAS 之前，线程 2 将 A 改为 B 再改回 A。线程 1 的 CAS 仍然成功——但它不知道中间发生过变化。

**ConcurrentHashMap 中通常没有 ABA 问题**，因为：
- CHM 中用 CAS 更新的主要是**引用类型**（Node/链表头），不是基本类型
- 每次创建新 Node 对象，引用地址都是新的——即使内容相同，引用也不同
- `casTabAt` 对比的是对象引用，不是内容

**唯一要注意的场景**：`addCount` 中 `baseCount` 的 CAS（基本类型 long），理论上存在 ABA 风险，但计数操作不要求精确的"变化感知"，只需要最终数值正确。而且在高并发下 ABA 概率极低，工程上可以接受。

**经典 ABA 问题的场景**：`AtomicStampedReference` 或 `AtomicMarkableReference` 解决的是**资源池**类场景（如连接池复用），需要知道"这个对象是否被用过又还回来了"', 'Hard'),

(@sol2_id, NULL, 1, 2, '当你说到扩容时', '扩容过程中如果有读请求怎么办？', '想想 ForwardingNode 的作用', '**读请求不会阻塞！** 这就是 ForwardingNode 的巧妙之处：

1. 扩容开始：在新表创建好后，旧表的第一个桶被放入一个 **ForwardingNode**（hash 值为 MOVED=-1）
2. 读请求到达时：
   - 如果桶是普通 Node → 正常读
   - 如果桶是 ForwardingNode → 自动调用 `ForwardingNode.find()` 去**新表**查找
   - 如果桶已迁移完成变为 ForwardingNode → 同上
3. **全程无锁**：读操作不获取任何锁，只是多一次新表的查找

**这就是"辅助扩容"（helpTransfer）的配套设计**——写线程帮忙迁移，读线程自动转发，双方协作而不阻塞', 'Medium'),

(@sol2_id, NULL, 1, 3, '当你说到 synchronized 锁桶首节点时', '既然 JDK 1.8 用了 synchronized，为什么不直接用 ReentrantLock？', 'synchronized 在 JDK 1.8 之后经历了什么优化？', '**核心原因：synchronized 在 JDK 1.6-1.8 做了大量优化后，性能已超越 ReentrantLock。**

| 优化 | 说明 |
|------|------|
| 偏向锁 | 第一个获取锁的线程，CAS 记录线程 ID，之后该线程再进入直接通过 |
| 轻量级锁 | 无竞争时用 CAS 代替系统调用（mutex），避免内核态切换 |
| 锁粗化 | JIT 将连续的 synchronized 块合并，减少加解锁次数 |
| 锁消除 | JIT 分析逃逸，对象不会逃逸线程则消除锁 |

**CHM 非常适合这些优化**：
- 桶首节点加锁后，一个线程大概率会连续操作同一个桶——**偏向锁收益最大**
- 竞争通常不激烈（hash 均匀分布），**轻量级锁即可满足**

**另外**：synchronized 是 JVM 内置的，不需要额外代码，代码更简洁（不需要 try-finally 释放锁），而且 JVM 可以跨方法做全局优化——这是 ReentrantLock 做不到的', 'Medium'),

(@sol2_id, NULL, 1, 4, '关于 size() 的深入', 'ConcurrentHashMap 的 size() 为什么是 O(n) 而不是 O(1)？在高并发场景下频繁调用 size() 有什么问题？', '想想 baseCount + CounterCell 的统计方式', '**size() 是 O(n) 的**：需要遍历所有 CounterCell 并对 baseCount 求和。这里的 n 是 CounterCell 数组的长度（通常很小，≈ CPU 核心数 × 2），不是 Map 的元素数量。

**高并发下频繁 size() 的问题**：
1. **性能开销**：每次遍历 CounterCell 数组——虽然不是遍历整个 Map，但如果 CounterCell 扩容到很多，开销也很大
2. **结果不精确**：遍历过程中其他线程仍在并发修改——size() 返回的是一个"近似值"，不是精确快照
3. **实际场景**：CHM 的 size() 不像 HashMap 那样常用——因为 CHM 适用于高并发读写，size() 的结果拿到手就可能已经变了
4. **JDK 官方建议**：如果需要精确计数且频繁查询，应该用 `mappingCount()` 方法（返回 long）——它返回的是 sumCount 的原子快照

**面试要点**：理解 ConcurrentHashMap 的"弱一致性"设计哲学——不追求强一致性，而是保证每个操作的可见性和最终一致性', 'Hard'),

(@sol2_id, 1, 2, 1, '关于 ABA 问题的进一步追问', '如果 ConcurrentHashMap 确实遇到了 ABA 问题（比如用了自定义的 value 比较逻辑），怎么解决？', 'JDK 并发包里有什么带"版本号"的工具？', '虽然有理论上的可能，但在标准 CHM 使用中 ABA 几乎不会成为问题。如果真的遇到：

1. **使用 AtomicStampedReference**：给引用加一个版本号戳，CAS 时同时比较引用和版本号
2. **使用 AtomicMarkableReference**：类似但只用一个 boolean 标记
3. **在 value 中嵌入版本号**：比如 `VersionedValue<V>` 包装类，CAS 时比较整体对象
4. **最直接的方案**：如果发现真正的 ABA 问题，说明用错了数据结构——考虑是否应该用 CopyOnWriteArrayList 或数据库乐观锁

**但面试中要强调**：CHM 的 Node 引用是每次新建的，天然避免了 ABA。`baseCount` 的计数场景对 ABA 不敏感。所以"CHM 的 ABA 问题"实际上是个伪命题——面试官问这个更多是考察你是否理解 ABA 的本质', 'Hard');

-- =============================================
-- 10. ConcurrentHashMap 拓展知识
-- =============================================
INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(@sol2_id, 'RELATED_PROBLEM', 1, 'HashMap 底层实现原理', 'CHM 的基础——先理解 HashMap 的数据结构和 put 流程，再学 CHM 的并发增强', '{"problemId": 1}'),
(@sol2_id, 'RELATED_CONCEPT', 2, 'LongAdder — size() 计数的灵感来源', 'CHM 的 baseCount + CounterCell 设计与 LongAdder 几乎一致。理解 LongAdder 为何比 AtomicLong 吞吐量高 10 倍——用空间换竞争', '{"concepts": ["LongAdder", "AtomicLong", "Striped64", "伪共享"]}'),
(@sol2_id, 'JDK_SOURCE', 3, 'ConcurrentHashMap.java — JDK 17 完整源码', '核心代码约 6300 行，重点关注 putVal/initTable/addCount/transfer/helpTransfer 五个方法。尤其是 transfer——多线程协同扩容的精髓', '{"className": "java.util.concurrent.ConcurrentHashMap", "version": "17", "keyMethods": ["putVal", "initTable", "addCount", "transfer", "helpTransfer", "sumCount"]}'),
(@sol2_id, 'JDK_SOURCE', 4, 'LongAdder.java / Striped64.java', 'CHM 的 CounterCell 直接继承自 Striped64（LongAdder 的父类）。阅读 Striped64 能深入理解"分治计数"的设计模式', '{"className": "java.util.concurrent.atomic.Striped64", "version": "17"}'),
(@sol2_id, 'RELATED_CONCEPT', 5, 'synchronized 锁升级全过程', '无锁 → 偏向锁 → 轻量级锁 → 重量级锁。每一步的触发条件、Mark Word 的变化。理解了这个才能真正理解 CHM 为什么选择 synchronized', '{"concepts": ["偏向锁", "轻量级锁", "重量级锁", "锁消除", "锁粗化", "Mark Word"]}'),
(@sol2_id, 'EXTERNAL_LINK', 6, 'The java.util.concurrent Synchronizer Framework', 'Doug Lea 的经典论文——AQS 框架的设计思想，CHM 虽然没有直接使用 AQS，但其分治和 CAS 思路一脉相承', '{"url": "https://gee.cs.oswego.edu/dl/papers/aqs.pdf"}');

-- =============================================
-- 完成
-- =============================================
SELECT 'HashMap 和 ConcurrentHashMap 题目内容已完善！' AS message;
