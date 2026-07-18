USE interview_question_bank;

-- ============================
-- BATCH 1: Java 集合框架 (8题)
-- ============================

-- 1. ArrayList 底层原理
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('ArrayList 底层实现原理', '# ArrayList 底层实现原理\n\n## 面试官考察意图\nArrayList 是 Java 中最常用的集合类之一，面试官通过这道题判断你对动态数组实现的理解深度以及对源码细节的关注程度。\n\n## 核心考点\n1. 底层数据结构：Object[] 数组 + 动态扩容\n2. 扩容机制：`grow()` 方法的扩容策略（1.5 倍），为什么不是 2 倍？\n3. 增删改查的时间复杂度分析\n4. 序列化机制：为什么 elementData 用 transient 修饰？\n5. fail-fast 机制：modCount 的作用和 ConcurrentModificationException\n6. 与 LinkedList / Vector 的对比\n7. 线程安全问题：如何获取线程安全的 List？\n\n## 期望回答时长\n6-8 分钟', 'Medium', 4, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='ArrayList'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# ArrayList 底层实现原理\n\n## 1. 数据结构\n\n```java\n// 核心就是一个 Object 数组\npublic class ArrayList<E> {\n    transient Object[] elementData;  // transient! 为什么?\n    private int size;                // 实际元素个数\n    private static final int DEFAULT_CAPACITY = 10;\n    private static final Object[] EMPTY_ELEMENTDATA = {};\n    private static final Object[] DEFAULTCAPACITY_EMPTY_ELEMENTDATA = {};\n}\n```\n\n**两个空数组的区别**：\n- `EMPTY_ELEMENTDATA`：`new ArrayList(0)` 时使用\n- `DEFAULTCAPACITY_EMPTY_ELEMENTDATA`：`new ArrayList()` 时使用\n- 区分两者的目的是**在第一次添加元素时用不同的扩容策略**\n\n## 2. 扩容机制\n\n```java\nprivate Object[] grow(int minCapacity) {\n    int oldCapacity = elementData.length;\n    if (oldCapacity > 0 || elementData != DEFAULTCAPACITY_EMPTY_ELEMENTDATA) {\n        int newCapacity = ArraysSupport.newLength(oldCapacity,\n            minCapacity - oldCapacity,  // 最小增长量\n            oldCapacity >> 1);          // 首选增长量 = oldCap/2 → 1.5 倍\n        return elementData = Arrays.copyOf(elementData, newCapacity);\n    } else {\n        return elementData = new Object[Math.max(DEFAULT_CAPACITY, minCapacity)];\n    }\n}\n```\n\n**为什么是 1.5 倍而不是 2 倍？**\n- 1.5 倍在空间浪费和扩容频率之间取得了更好的平衡\n- 2 倍扩容虽然扩容次数少，但数组越大浪费越严重\n- 1.5 倍配合 `ArraysSupport.newLength` 可以防止溢出（最大 Integer.MAX_VALUE - 8）\n\n## 3. add/remove/get 源码\n\n**add(E e)**：size++ → 检查扩容 → `elementData[size++] = e`（O(1) 均摊）\n**add(int index, E e)**：`System.arraycopy()` 整体后移 → 插入（O(n)）\n**remove(int index)**：`System.arraycopy()` 整体前移 → `elementData[--size] = null`（帮助 GC，O(n)）\n**get(int index)**：`elementData[index]`（O(1)，无范围检查时更快）\n\n## 4. 为什么 elementData 用 transient？\n\n```java\nprivate void writeObject(ObjectOutputStream s) {\n    // 只序列化前 size 个元素，不是整个 elementData\n    for (int i = 0; i < size; i++) s.writeObject(elementData[i]);\n}\n```\n\n- elementData 长度 = capacity，实际元素只有 size 个\n- 如果直接序列化，会浪费 (capacity - size) 个 null 的空间\n- 自定义序列化可以只保存实际元素，反序列化时重建数组\n\n## 5. fail-fast 机制\n\n```java\n// 每次结构性修改（add/remove）都会 modCount++\n// 迭代器在创建时记录 expectedModCount = modCount\n// 每次 next()/remove() 都会检查 expectedModCount == modCount\n// 不相等 → ConcurrentModificationException\n```\n\n**为什么需要**：防止多线程/迭代过程中并发修改导致不可预期的行为\n**局限性**：只是尽力检测（best-effort），不能保证一定抛出异常\n\n## 6. 对比表\n\n| 维度 | ArrayList | LinkedList | Vector |\n|------|-----------|------------|--------|\n| 数据结构 | Object[] | 双向链表 | Object[] |\n| 随机访问 | O(1) | O(n) | O(1) |\n| 插入删除 | O(n) | O(1)（定位后） | O(n) |\n| 内存占用 | 连续内存，有预留 | 每个节点有 prev/next 开销 | 连续内存，有预留 |\n| 线程安全 | 否 | 否 | 是（synchronized） |\n| 扩容 | 1.5 倍 | 无（链表） | 2 倍 |', 'Java', 'O(1) 均摊（add）', 'O(n)', 'general', 0);

SET @s_id = LAST_INSERT_ID();

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(@s_id, 1, '说出 Object[] + 动态扩容的核心结构', '底层是 Object 数组，初始容量 10（延迟到首次 add），扩容 1.5 倍，用 Arrays.copyOf 复制', 'P0'),
(@s_id, 2, '解释扩容为什么是 1.5 倍', '空间和时间的折中：太大浪费内存，太小频繁扩容。1.5 倍比 2 倍减少了数组越大时的空间浪费', 'P1'),
(@s_id, 3, '说明 elementData 用 transient 的原因', '自定义序列化只写前 size 个元素，避免序列化 null 值。反序列化时重建合适大小的数组', 'P1'),
(@s_id, 4, '讲清楚 fail-fast 机制', 'modCount 记录结构性修改次数，迭代器检测不一致则抛 ConcurrentModificationException。是尽力检测，不是绝对保证', 'P2'),
(@s_id, 5, '对比 ArrayList、LinkedList、Vector', '从数据结构、随机访问、插入删除、内存、线程安全五个维度对比。选择场景：查多用 ArrayList，频繁头插用 LinkedList', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(@s_id, NULL, 1, 1, '说到扩容时', 'ArrayList 最大容量是多少？为什么是 Integer.MAX_VALUE - 8？', '考虑 JVM 的对象头和对齐', '理论上最大容量是 Integer.MAX_VALUE（约 21 亿），但源码限制了 `MAX_ARRAY_SIZE = Integer.MAX_VALUE - 8`。\n\n原因：JVM 规范中数组对象头占用一定空间（Mark Word + Class Pointer + 数组长度），某些 JVM 实现需要额外的 8 字节来存储数组长度。减去 8 是为了确保数组在 JVM 中能成功分配。\n\n`hugeCapacity` 方法中：如果 minCapacity > MAX_ARRAY_SIZE，返回 Integer.MAX_VALUE；否则返回 MAX_ARRAY_SIZE。这给了 OOM 之前最后一个机会。', 'Medium'),
(@s_id, NULL, 1, 2, '说到 fail-fast 时', '如何在迭代中安全地删除元素？', '别用 list.remove()，用迭代器的 remove()', '1. **Iterator.remove()**：迭代器调用 remove 后会同步 expectedModCount = modCount，不会抛异常\n2. **removeIf()**（JDK 8+）：用 Lambda 条件删除，内部正确处理 modCount\n3. **CopyOnWriteArrayList**：迭代器是 snapshot 的，永远不会抛 ConcurrentModificationException\n4. **倒序 for-i 删除**：从 size-1 到 0 遍历，删除不影响前面元素的索引\n\n**错误做法**：for-each 中直接 list.remove() —— 必抛异常', 'Easy');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(@s_id, 'JDK_SOURCE', 1, 'ArrayList.java — JDK 17 源码', '核心方法：grow() / add() / remove() / fastRemove() / batchRemove()', '{"className":"java.util.ArrayList","version":"17"}'),
(@s_id, 'RELATED_CONCEPT', 2, 'Vector 与 Stack', 'Vector 用 synchronized 保证线程安全（已过时），Stack 继承 Vector 实现栈（用 Deque 替代）', NULL);


-- 2. LinkedList 底层原理
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('LinkedList 底层实现原理', '# LinkedList 底层实现原理\n\n## 面试官考察意图\n考察对链表结构的理解深度，以及是否知道 LinkedList 同时实现了 List 和 Deque 接口——这决定了它的适用场景远超普通 List。\n\n## 核心考点\n1. 双向链表的数据结构：Node（item + prev + next）\n2. add/remove/get 的实现和复杂度\n3. 为什么同时实现 List 和 Deque？当队列和栈用\n4. 与 ArrayList 的选择：频繁头插/删除用 LinkedList，随机访问用 ArrayList\n5. LinkedList 内存占用分析：每个元素有两个引用开销\n\n## 期望回答时长\n5-7 分钟', 'Easy', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='ArrayList'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# LinkedList 底层实现\n\n## 1. 数据结构\n\n```java\n// 双向链表节点\nprivate static class Node<E> {\n    E item;\n    Node<E> next;   // 后继\n    Node<E> prev;   // 前驱\n}\n\n// LinkedList 持有头尾指针\npublic class LinkedList<E> {\n    transient Node<E> first;  // 头节点\n    transient Node<E> last;   // 尾节点\n    transient int size = 0;   // 元素个数\n}\n```\n\n双向链表 + 头尾指针 = 既可以从头操作（FIFO 队列），也可以从尾操作（LIFO 栈），还可以从任意位置插入删除。\n\n## 2. 核心操作时间复杂度\n\n| 操作 | 复杂度 | 说明 |\n|------|--------|------|\n| add(E) / addLast() | O(1) | 尾插，直接挂到 last 后面 |\n| addFirst() | O(1) | 头插，直接挂到 first 前面 |\n| add(int index, E) | O(n) | 先遍历到 index，再插入 |\n| get(int index) | O(n) | 遍历，但会优化：index < size/2 从头找，否则从尾找 |\n| remove(int index) | O(n) | 同 get，找到后解除前后指针 |\n| removeFirst() / removeLast() | O(1) | 直接操作 first/last |\n\n## 3. 双接口设计\n\n```java\n// 作为队列（FIFO）\nQueue<String> queue = new LinkedList<>();\nqueue.offer(\"A\");    // 入队\nqueue.poll();        // 出队\n\n// 作为栈（LIFO）\nDeque<String> stack = new LinkedList<>();\nstack.push(\"A\");     // 压栈\nstack.pop();         // 弹栈\n```\n\n## 4. 选择指南\n\n| 场景 | 推荐 |\n|------|------|\n| 频繁随机访问（get(i)） | ArrayList |\n| 频繁头插/头删 | LinkedList |\n| 遍历全部元素 | ArrayList（内存连续，CPU 缓存友好） |\n| 作为队列/双端队列 | ArrayDeque（比 LinkedList 快） |\n| 内存敏感 | ArrayList（每个元素省了 prev/next 指针） |', 'Java', 'O(1) 头尾操作', 'O(n)', 'general', 0);

SET @s_id = LAST_INSERT_ID();

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(@s_id, 1, '双向链表 + 头尾指针的数据结构', 'Node 有三个字段：item + prev + next。LinkedList 持有 first/last 两个指针，支持双端操作', 'P0'),
(@s_id, 2, '说清各操作的时间复杂度', '头尾 O(1)，中间 O(n)。get(i) 有二分优化（先判断离头近还是尾近）。插入前必须先遍历定位', 'P0'),
(@s_id, 3, '双接口设计：List + Deque', '同时实现 List（列表）和 Deque（双端队列），可当队列、栈、双端队列使用。实际开发更推荐 ArrayDeque 当队列', 'P1'),
(@s_id, 4, '与 ArrayList 的选择原则', '随机访问多用 ArrayList，头插/头删多用 LinkedList。但遍历大量元素时 ArrayList 更快（连续内存）', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(@s_id, NULL, 1, 1, '说到当队列用时', '为什么推荐用 ArrayDeque 而不是 LinkedList 当队列？', '考虑内存布局和 GC', '1. **内存连续性**：ArrayDeque 用循环数组，比 LinkedList 的离散节点对 CPU 缓存更友好\n2. **GC 压力**：LinkedList 每次插入新建 Node，频繁 GC；ArrayDeque 数组扩容一次用很久\n3. **指针开销**：LinkedList 每个元素多 2 个引用（prev/next），内存占用更大\n4. **均摊 O(1)**：ArrayDeque 扩容是均摊的，实际吞吐量高于 LinkedList\n\n**例外**：如果需要从中间插入/删除，LinkedList 仍有优势', 'Medium');


-- 3. TreeMap 底层原理
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('TreeMap 底层实现原理', '# TreeMap 底层实现原理\n\n## 面试官考察意图\n考察对有序 Map 的理解，尤其是红黑树的实现细节、自然排序与比较器排序的区别，以及和 HashMap 的选择场景。\n\n## 核心考点\n1. TreeMap 基于红黑树实现，key 必须可比较\n2. 自然排序（Comparable）vs 比较器排序（Comparator），Comparator 优先级更高\n3. 时间复杂度：O(log n)，比 HashMap 的 O(1) 慢但有序\n4. NavigableMap 接口：floorKey/ceilingKey/subMap 等有序操作\n5. 与 HashMap/LinkedHashMap 的选择场景\n\n## 期望回答时长\n5-7 分钟', 'Medium', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) SELECT @p_id, id FROM t_tag WHERE name IN ('HashMap', 'ConcurrentHashMap');

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# TreeMap 底层实现\n\n## 1. 数据结构\n\nTreeMap 基于**红黑树**（自平衡二叉搜索树）实现。每个节点（Entry）包含 key、value、left、right、parent、color。\n\n```java\nstatic final class Entry<K,V> {\n    K key;\n    V value;\n    Entry<K,V> left;\n    Entry<K,V> right;\n    Entry<K,V> parent;\n    boolean color = BLACK;\n}\n```\n\n## 2. 排序规则\n\n```java\n// 方式1：key 实现 Comparable\nTreeMap<User, String> map1 = new TreeMap<>();\n\n// 方式2：传入 Comparator（优先级更高）\nTreeMap<User, String> map2 = new TreeMap<>((a, b) -> a.name.compareTo(b.name));\n```\n\n**Comparator 优先级 > Comparable**：源码中 `getEntry` 先用 comparator，为 null 才用 comparable。\n\n## 3. 核心方法复杂度\n\n| 操作 | 复杂度 | 说明 |\n|------|--------|------|\n| put | O(log n) | 二叉搜索 + 红黑树平衡 |\n| get | O(log n) | 二分查找 |\n| remove | O(log n) | 删除 + 调整 |\n| firstKey/lastKey | O(log n) | 最左/最右叶子 |\n| subMap | O(log n) | 找到起始节点后迭代 |\n\n## 4. NavigableMap 接口\n\n```java\nTreeMap<Integer, String> map = new TreeMap<>();\nmap.floorKey(5);   // ≤ 5 的最大 key\nmap.ceilingKey(5); // ≥ 5 的最小 key\nmap.lowerKey(5);   // < 5 的最大 key\nmap.higherKey(5);  // > 5 的最小 key\nmap.subMap(2, true, 8, true); // 范围视图\n```\n\n## 5. 对比 HashMap / LinkedHashMap\n\n| 维度 | HashMap | TreeMap | LinkedHashMap |\n|------|---------|---------|---------------|\n| 数据结构 | 数组+链表+红黑树 | 红黑树 | HashMap + 双向链表 |\n| 顺序 | 无序 | 按 key 排序 | 按插入/访问顺序 |\n| get/put | O(1) | O(log n) | O(1) |\n| null key | 允许 | 不允许 | 允许 |\n| 适用场景 | 通用 | 需要排序 | LRU 缓存 |', 'Java', 'O(log n)', 'O(n)', 'general', 0);

SET @s_id = LAST_INSERT_ID();

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(@s_id, 1, 'TreeMap 基于红黑树 + key 必须可比较', '红黑树保证 O(log n)。key 要么实现 Comparable，要么构造时传入 Comparator。Comparator 优先级更高', 'P0'),
(@s_id, 2, '讲出 NavigableMap 的有序操作', 'floorKey/ceilingKey/lowerKey/higherKey/subMap——这些是 TreeMap 独有的竞争力，HashMap 做不到', 'P1'),
(@s_id, 3, '三 Map 对比', 'HashMap 无序 O(1)、LinkedHashMap 按插入/访问顺序 O(1)、TreeMap 按 key 排序 O(log n)。场景选择是面试高频问', 'P1');


-- 4. HashSet 底层原理
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('HashSet 底层实现原理', '# HashSet 底层实现原理\n\n## 核心考点\n1. HashSet 底层就是 HashMap：add(e) → map.put(e, PRESENT)\n2. PRESENT 是什么？一个 static final 的 Object 占位符\n3. 为什么只用一个 PRESENT 而不是 null？HashMap 允许 null value，用 PRESENT 区分"有值"和"没找到"\n4. LinkedHashSet → LinkedHashMap, TreeSet → TreeMap\n\n## 期望回答时长\n3-4 分钟', 'Easy', 2, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='HashMap'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# HashSet 底层实现\n\n## 一句话总结\n**HashSet 底层就是 HashMap，元素存在 key 上，value 是一个共享的占位对象 PRESENT。**\n\n```java\npublic class HashSet<E> {\n    private transient HashMap<E, Object> map;\n    private static final Object PRESENT = new Object();\n\n    public boolean add(E e) {\n        return map.put(e, PRESENT) == null;  // null 说明之前没有这个 key\n    }\n\n    public boolean remove(Object o) {\n        return map.remove(o) == PRESENT;\n    }\n\n    public boolean contains(Object o) {\n        return map.containsKey(o);\n    }\n}\n```\n\n## 设计要点\n- **PRESENT 为什么不是 null？** HashMap.put 返回旧值。如果是 null，无法区分"key 不存在"和"key 存在但 value 是 null"\n- **LinkedHashSet** = LinkedHashMap（维护插入顺序）\n- **TreeSet** = TreeMap（按 key 排序）\n\n## 口诀\n> Set 家族都是 Map 的马甲——把 value 藏起来，只给你看 key。', 'Java', 'O(1)', 'O(n)', 'general', 0);


-- 5. LinkedHashMap 实现原理
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('LinkedHashMap 实现原理与 LRU 缓存', '# LinkedHashMap 实现原理\n\n## 面试官考察意图\n考察对"有序 HashMap"的理解，尤其是双向链表如何维护访问顺序——这是实现 LRU 缓存的基础。\n\n## 核心考点\n1. 继承 HashMap，增加了双向链表维护顺序\n2. 两种模式：插入顺序（默认）vs 访问顺序（accessOrder=true）\n3. removeEldestEntry：实现 LRU 的关键方法\n4. LRU 缓存实现：一行代码搞定\n\n## 期望回答时长\n5-7 分钟', 'Medium', 4, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='HashMap'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# LinkedHashMap 原理\n\n## 1. 数据结构 = HashMap + 双向链表\n\n```java\n// Entry 继承 HashMap.Node，增加了 before/after 指针\nstatic class Entry<K,V> extends HashMap.Node<K,V> {\n    Entry<K,V> before, after;\n}\n\n// 双向链表头尾\npublic class LinkedHashMap<K,V> extends HashMap<K,V> {\n    transient Entry<K,V> head;  // 最老的节点\n    transient Entry<K,V> tail;  // 最新的节点\n    final boolean accessOrder;  // false=插入顺序, true=访问顺序\n}\n```\n\n## 2. 两种顺序模式\n\n```java\n// 插入顺序（默认）：节点顺序 = put 的先后\nLinkedHashMap<K,V> map1 = new LinkedHashMap<>();\n\n// 访问顺序：get 过的节点移到链表末尾\nLinkedHashMap<K,V> map2 = new LinkedHashMap<>(16, 0.75f, true);\n```\n\n访问顺序模式中，`afterNodeAccess()` 在每次 get 时把节点移到 tail。\n\n## 3. LRU 缓存实现（一行代码！）\n\n```java\npublic class LRUCache<K, V> extends LinkedHashMap<K, V> {\n    private final int capacity;\n\n    public LRUCache(int capacity) {\n        super(capacity, 0.75f, true);  // accessOrder = true!\n        this.capacity = capacity;\n    }\n\n    @Override\n    protected boolean removeEldestEntry(Map.Entry<K, V> eldest) {\n        return size() > capacity;  // 超过容量就删最老的\n    }\n}\n\n// 使用\nLRUCache<String, String> cache = new LRUCache<>(3);\ncache.put(\"a\", \"1\");\ncache.put(\"b\", \"2\");\ncache.put(\"c\", \"3\");\ncache.get(\"a\");            // a 被移到链表末尾\ncache.put(\"d\", \"4\");       // b 是最老的，被自动删除\n// 此时缓存：c, a, d（按访问时间排序）\n```\n\n## 4. 面试要点\n- `removeEldestEntry` 在 `afterNodeInsertion` 中被调用，每次 put 后触发\n- 默认返回 false（不删除），重写返回 true 则删除 head', 'Java', 'O(1)', 'O(n)', 'general', 0);


-- 6. fail-fast vs fail-safe
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('快速失败（fail-fast）和安全失败（fail-safe）的区别', '# fail-fast vs fail-safe\n\n## 核心考点\n1. fail-fast：modCount 检测，遍历时修改抛 ConcurrentModificationException\n2. fail-safe：遍历副本（snapshot），不会抛异常但数据可能不是最新的\n3. 各自代表：ArrayList/HashMap vs CopyOnWriteArrayList/ConcurrentHashMap\n4. 使用场景：单线程/低并发用 fail-fast（及早暴露 bug），高并发用 fail-safe\n\n## 期望回答时长\n3-4 分钟', 'Easy', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) SELECT @p_id, id FROM t_tag WHERE name IN ('HashMap', 'ConcurrentHashMap');

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# fail-fast vs fail-safe\n\n| 维度 | fail-fast | fail-safe |\n|------|-----------|-----------|\n| 机制 | modCount 检查 | 操作副本（snapshot） |\n| 异常 | ConcurrentModificationException | 不抛异常 |\n| 数据 | 实时数据 | 可能是旧数据 |\n| 代表 | ArrayList, HashMap, HashSet | CopyOnWriteArrayList, ConcurrentHashMap |\n| 适用 | 单线程/迭代中不应修改 | 高并发/迭代中允许修改 |\n\n**fail-fast 原理**：\n```java\nfinal void checkForComodification() {\n    if (modCount != expectedModCount)\n        throw new ConcurrentModificationException();\n}\n```\n\n**fail-safe 原理**：CopyOnWriteArrayList 的迭代器持有创建时数组的快照引用，后续写操作复制新数组，不影响迭代器。\n\n**一句话总结**：fail-fast 宁可报错也不让你在错误状态下继续；fail-safe 宁可给你过期数据也不阻塞你。', 'Java', '-', '-', 'general', 0);


-- 7. 红黑树详解
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('红黑树原理与在 Java 中的应用', '# 红黑树详解\n\n## 核心考点\n1. 红黑树 5 条性质及其保证"大致平衡"的数学原理\n2. 三种操作：左旋、右旋、变色\n3. 插入/删除后的自平衡过程\n4. Java 中的应用：HashMap、TreeMap、ConcurrentHashMap\n5. 与 AVL 树、B/B+ 树的对比\n\n## 期望回答时长\n5-7 分钟', 'Hard', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) SELECT @p_id, id FROM t_tag WHERE name IN ('HashMap', 'ConcurrentHashMap');

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# 红黑树详解\n\n## 1. 五条性质\n\n1. 每个节点是红色或黑色\n2. 根节点是黑色\n3. 叶子节点（NIL）是黑色\n4. 红色节点的子节点必须是黑色（无连续红）\n5. 从任一节点到其每个叶子，所有路径黑色节点数相同（**黑高一致**）\n\n## 2. 为什么大致平衡？\n\n性质 4 + 5 → 最长路径 ≤ 2 × 最短路径：\n- 最短路径：全黑，长度 = 黑高 h\n- 最长路径：红黑交替，长度 ≤ 2h\n\n高度 ≤ 2log₂(n+1)，保证 O(log n) 操作。\n\n## 3. 插入修复\n\n插入节点**默认红色**（不违反性质 5，只可能违反性质 4）：\n\n| 父节点 | 叔节点 | 操作 |\n|--------|--------|------|\n| 黑 | - | 无需修复 |\n| 红 | 红 | 父和叔变黑，祖父变红，对祖父递归 |\n| 红 | 黑（外侧） | 旋转父+祖父，变色 |\n| 红 | 黑（内侧） | 先旋成外侧，再同上 |\n\n**最多 2 次旋转即可恢复**（AVL 最坏需要 O(log n) 次旋转）——这就是红黑树胜出的关键。\n\n## 4. Java 中的应用\n\n| 类 | 用途 |\n|----|------|\n| HashMap | 链表 ≥ 8 且 table ≥ 64 时树化 |\n| ConcurrentHashMap | 同上，用 TreeBin 包装 |\n| TreeMap | 整个 Map 是一棵红黑树 |\n| TreeSet | 基于 TreeMap |', 'Java', 'O(log n)', 'O(n)', 'general', 0);


-- 8. Collections 工具类
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('Collections 工具类常用方法', '# Collections 工具类\n\n## 核心考点\n1. 同步包装器：synchronizedList/Map/Set\n2. 不可变集合：unmodifiableList/Map/Set\n3. 排序与查找：sort/reverse/binarySearch\n4. 线程安全集合：synchronizedXxx vs java.util.concurrent 的区别\n5. 检查型包装器：checkedList 的类型安全\n\n## 期望回答时长\n4-5 分钟', 'Easy', 2, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) SELECT @p_id, id FROM t_tag WHERE name IN ('HashMap', 'ArrayList');

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# Collections 工具类\n\n## 1. 线程安全包装\n\n```java\nList<String> syncList = Collections.synchronizedList(new ArrayList<>());\nMap<String, String> syncMap = Collections.synchronizedMap(new HashMap<>());\n```\n\n**缺点**：锁粒度粗（锁整个对象），性能不如 ConcurrentHashMap / CopyOnWriteArrayList。\n\n**迭代时仍需手动加锁**：\n```java\nsynchronized (syncList) {\n    for (String s : syncList) { ... }\n}\n```\n\n## 2. 不可变集合\n\n```java\nList<String> list = Collections.unmodifiableList(originalList);\n// list.add("x") → UnsupportedOperationException\n```\n\n**注意**：只是视图，原 list 变了它也跟着变。完全不可变用 `List.of()`（JDK 9+）。\n\n## 3. 排序\n\n```java\nCollections.sort(list);                    // 自然排序\nCollections.sort(list, Comparator.reverseOrder());\nCollections.reverse(list);\nCollections.shuffle(list);\n```\n\n## 4. Collections.synchronizedXxx vs ConcurrentXxx\n\n| 维度 | synchronizedXxx | ConcurrentXxx |\n|------|-----------------|---------------|\n| 锁粒度 | 整个对象 | 桶级别 / 分段 |\n| 读性能 | 需要锁 | 不需要锁 |\n| 迭代器 | 需要手动加锁 | 弱一致性、不抛异常 |\n| 适用 | 低并发 | 高并发 |', 'Java', '-', '-', 'general', 0);


SELECT 'Batch 1: 集合框架 8 题导入完成!' AS message;
