USE interview_question_bank;

-- ============================================================
-- Batch 1: 题目 3-10 集合框架剩余题
-- 包含: ArrayList, LinkedList, TreeMap, HashSet, LinkedHashMap,
--       fail-fast/safe, 红黑树, Collections 工具类
-- 题目 1-2 (HashMap, ConcurrentHashMap) 已完成，无需重复
-- ============================================================

-- ============================================================
-- 题目 3: ArrayList 底层实现原理 (solution_id=4)
-- ============================================================

-- 回答重点 (5条)
INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(4, 1, '底层数据结构是 Object 数组', 'ArrayList 核心是一个 transient Object[] elementData，size 记录实际元素个数。默认初始容量为 10（JDK 8+ 是空数组，首次 add 时才扩容到 10）。', 'P0'),
(4, 2, '扩容机制：1.5 倍增长 + Arrays.copyOf', '当 size == elementData.length 时触发扩容，新容量 = oldCapacity + (oldCapacity >> 1)，即 1.5 倍。通过 Arrays.copyOf 创建新数组并拷贝引用（浅拷贝）。', 'P0'),
(4, 3, '随机访问 O(1)，插入删除 O(n)', '基于数组下标可直接访问任意位置。但中间插入/删除需要移动后续元素（System.arraycopy），平均 O(n)。尾部插入（不扩容时）O(1)。', 'P0'),
(4, 4, 'elementData 用 transient 修饰的原因', '避免序列化时浪费空间。实际容量可能大于 size（预留空间），通过 writeObject 自定义序列化，仅序列化 [0, size) 范围的元素。', 'P1'),
(4, 5, '线程不安全与替代方案', 'ArrayList 所有方法均非同步。并发场景可使用 Collections.synchronizedList 包装，或使用 CopyOnWriteArrayList（读多写少场景）。', 'P1'),
(4, 6, 'modCount 与快速失败', '每次结构性修改（add/remove）都会 modCount++。迭代器初始化时记录 expectedModCount，遍历时检查是否一致，不一致抛 ConcurrentModificationException。', 'P2'),
(4, 7, 'subList 的坑', 'subList 返回的是原列表的视图，对 subList 的修改会影响原列表，反之亦然。原列表结构性修改后 subList 不可再用（会抛 ConcurrentModificationException）。', 'P2');

-- 面试官追问 (4条)
INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(4, NULL, 1, 1, '你提到扩容是 1.5 倍，为什么不是 2 倍？', '扩容因子为什么选 1.5？', '从内存利用率和扩容频率两个角度思考', '1.5 倍是空间与时间的折中。2 倍扩容虽然扩容次数更少，但内存浪费严重（每次扩容后可能有近 50% 空间空闲）。1.5 倍让扩容更平滑，且经过多次扩容后，前面扩容浪费的空间可以被后续扩容复用（数学上 1.5 倍使得历史空洞累积可被下次扩容填满）。HashMap/HashSet 用 2 倍是因为它们基于 hash 桶，需要容量为 2 的幂以优化取模运算。', 'medium'),
(4, NULL, 1, 2, 'ArrayList 和 Vector 有什么区别？', '详细对比 ArrayList 和 Vector', '从线程安全、性能、扩容策略三个角度回答', '1. 线程安全：Vector 所有方法用 synchronized 修饰，线程安全但性能差；ArrayList 非线程安全。2. 扩容策略：Vector 默认 2 倍扩容（可设置 capacityIncrement），ArrayList 是 1.5 倍。3. 遗留类：Vector 是 JDK 1.0 引入的遗留类，现已基本被 ArrayList 取代，需要线程安全时应使用 Collections.synchronizedList 或 CopyOnWriteArrayList。', 'easy'),
(4, NULL, 1, 3, 'ArrayList 的 add 方法时间复杂度到底是多少？', 'add(E e) 的复杂度分析', '分情况讨论：尾部追加 vs 触发扩容', '分情况：1. 尾部追加不扩容 - O(1)。2. 尾部追加触发扩容 - 单次 O(n)，但均摊分析（Amortized Analysis）下仍是 O(1)。因为每次扩容后，接下来 n 次 add 都不需要扩容，均摊下来每次操作约 3 次赋值。3. 指定位置插入 - 始终 O(n)，因为需要 System.arraycopy 移动元素。', 'medium'),
(4, NULL, 1, 4, '如何在遍历 ArrayList 时安全删除元素？', '面试官可能会让你写代码', 'iterator.remove() 是正解', '必须使用 Iterator.remove()，它会同步 expectedModCount = modCount。三种错误方式：1. for-each 中 list.remove() → ConcurrentModificationException（因为 for-each 本质是 iterator，remove 导致 modCount 变化但 expectedModCount 未更新）。2. 普通 for 循环 list.remove(i) → 可能漏删或下标越界。3. Stream filter + collect 创建新列表 → 正确但创建了新对象。另外 Java 8+ 可用 removeIf(Predicate)，内部也是 Iterator。', 'medium');

-- 拓展知识 (5条)
INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(4, 'RELATED_PROBLEM', 1, 'HashMap 底层实现原理', '同为面试高频考点，理解数组+链表+红黑树的数据结构，与 ArrayList 的纯数组结构对比学习。', '{"problemId": 1}'),
(4, 'JDK_SOURCE', 2, 'ArrayList 源码中的 modCount 设计', 'modCount 定义在 AbstractList 中，ArrayList 每次 add/remove 都会 modCount++。关键源码在 Itr 内部类的 checkForComodification() 方法中。', '{"classPath": "java.util.ArrayList", "keyMethod": "Itr.checkForComodification()"}'),
(4, 'RELATED_PROBLEM', 3, 'LinkedList 底层实现原理', '与 ArrayList 对比：数组 vs 链表，不同场景性能差异明显，常作为 ArrayList 的对比对象出现。', '{"problemId": 4}'),
(4, 'JDK_SOURCE', 4, 'Arrays.copyOf 与 System.arraycopy 的区别', '两者都是浅拷贝。System.arraycopy 是 native 方法，直接将源数组复制到目标数组（需预先分配目标数组）。Arrays.copyOf 内部调用 System.arraycopy，额外做了创建新数组的工作，更方便但稍多一次内存分配。', '{"classPath": "java.util.Arrays", "keyMethod": "copyOf()"}'),
(4, 'RELATED_PROBLEM', 5, 'CopyOnWriteArrayList 原理', '写时复制，写操作加 ReentrantLock 后复制整个数组，适合读多写少场景（如监听器列表）。', '{"problemId": null}');


-- ============================================================
-- 题目 4: LinkedList 底层实现原理 (solution_id=5)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(5, 1, '底层数据结构是双向链表', 'LinkedList 内部使用静态内部类 Node<E> 实现双向链表，每个节点包含 item（数据）、next（后继指针）、prev（前驱指针）。LinkedList 持有 first 和 last 两个引用指向头尾节点。', 'P0'),
(5, 2, '实现了 List 和 Deque 双接口', 'LinkedList 同时实现 List 和 Deque 接口，因此既可作为列表使用，也可作为双端队列、栈使用。这带来丰富的 API：addFirst/addLast、offer/poll、push/pop 等。', 'P0'),
(5, 3, '插入删除 O(1)，随机访问 O(n)', '在已定位节点的情况下，插入/删除仅需修改指针，O(1)。但定位节点本身需要从头/尾遍历（可基于索引与 size/2 比较决定从头还是尾遍历），O(n/2) 即 O(n)。因此随机访问性能远差于 ArrayList。', 'P0'),
(5, 4, '通过 node(index) 方法定位节点', '核心优化：根据 index 与 size/2 的大小关系，决定从头还是从尾开始遍历。index < size/2 则从 first 出发，否则从 last 出发，将遍历次数优化到最多 size/2。', 'P1'),
(5, 5, '内存开销大但无扩容开销', '每个节点额外存储两个引用（prev + next），是 ArrayList 内存开销的约 4 倍（数组只存引用）。但无需预留空间，不存在扩容问题，添加元素时直接 new Node，无内存浪费。', 'P1'),
(5, 6, '不擅长随机访问，擅长头尾操作', 'get(index) 需要遍历，不适合随机访问场景。但 addFirst/addLast、pollFirst/pollLast 等头尾操作是 O(1)，非常适合实现队列和栈。', 'P2'),
(5, 7, '迭代器使用 expectedModCount 检测并发修改', '与 ArrayList 类似，LinkedList 也使用 modCount 机制，迭代时结构性修改会抛 ConcurrentModificationException。LinkedList 的 ListItr 还提供了 add/set 等更多操作。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(5, NULL, 1, 1, 'ArrayList 和 LinkedList 如何选择？', '面试高频：对比两者的使用场景', '从随机访问、插入删除、内存三个维度分析', '选择标准：1. 随机访问多 → ArrayList（get 是 O(1) vs O(n)）。2. 频繁在头部/中间插入删除 → LinkedList（但要注意，LinkedList 的 add(index, e) 也需要先遍历到位置，并非总是更快！尾部插入两者差不多）。3. 内存敏感 → ArrayList（ArrayList 只存引用，LinkedList 每个元素多 2 个指针，约 24 字节额外开销）。4. 需要队列/栈功能 → LinkedList（实现了 Deque）。实际开发中 ArrayList 使用更广泛，LinkedList 的优势场景有限。', 'medium'),
(5, NULL, 1, 2, 'LinkedList 可以用作栈吗？和 ArrayDeque 比如何？', 'LinkedList 实现栈的问题', '对比 ArrayDeque 的实现方式', '可以用作栈（push/pop 方法），但不推荐。原因：1. ArrayDeque 基于循环数组，内存连续，缓存友好，性能优于 LinkedList。2. LinkedList 每个节点有额外内存开销，且节点分散在堆中，CPU 缓存命中率低。3. Java 官方文档明确推荐："ArrayDeque 用作栈时比 Stack 快，用作队列时比 LinkedList 快"。结论：需要栈或队列时优先使用 ArrayDeque，需要同时支持 List 操作时才考虑 LinkedList。', 'medium'),
(5, NULL, 1, 3, 'LinkedList 的 add(index, element) 是先定位再插入，总复杂度是多少？', '详细分析 add(index, e) 的性能', '分定位和插入两步', '总复杂度 O(n)。虽然插入（修改指针）本身是 O(1)，但在此之前需要调用 node(index) 遍历到目标位置，这是 O(n/2) 即 O(n)。因此，中间插入 ArrayList 用 System.arraycopy 移动元素也是 O(n)，两者在中间插入场景性能差距并不大。LinkedList 只在头尾操作（有 first/last 直接引用）时才是真正的 O(1)。', 'hard'),
(5, NULL, 1, 4, '为什么 LinkedList 没有实现 RandomAccess 接口？', 'RandomAccess 接口的含义', '这是一个标记接口', 'RandomAccess 是标记接口（Marker Interface），表明实现类支持快速随机访问（通常指 O(1) 的 get 操作）。ArrayList 实现了该接口，Collections 的工具方法（如 binarySearch）会根据是否实现 RandomAccess 选择不同算法：实现则用 index-based 循环，未实现则用 iterator 循环。LinkedList get 是 O(n)，不适合随机访问，因此不实现该接口。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(5, 'RELATED_PROBLEM', 1, 'ArrayList 底层实现原理', 'ArrayList 是 LinkedList 最重要的对比对象，数组 vs 链表是数据结构基础中的基础。', '{"problemId": 3}'),
(5, 'RELATED_PROBLEM', 2, 'ArrayDeque 源码分析', 'ArrayDeque 基于循环数组实现双端队列，头尾操作 O(1)，无扩容时的数组拷贝开销，性能优于 LinkedList。', '{"problemId": null}'),
(5, 'JDK_SOURCE', 3, 'Node<E> 内部类设计', 'LinkedList.Node 是 private static 内部类。static 是关键：意味着 Node 不持有外部类引用，节省内存且避免内存泄漏。', '{"classPath": "java.util.LinkedList", "keyMethod": "Node"}'),
(5, 'REAL_WORLD', 4, 'LinkedHashMap 的 LRU 实现依赖双向链表', 'LinkedHashMap 在 HashMap 基础上加了双向链表维护插入/访问顺序，LRU 缓存的实现原理与 LinkedList 的双向链表操作一致。', '{"problemId": 7}'),
(5, 'RELATED_CONCEPT', 5, '跳表（SkipList）—— 另一种有序链表优化', 'Redis 的 ZSet 和 ConcurrentSkipListMap 使用跳表实现有序集合，通过多层索引将链表查找从 O(n) 优化到 O(log n)。', '{"concept": "SkipList"}');


-- ============================================================
-- 题目 5: TreeMap 底层实现原理 (solution_id=6)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(6, 1, '基于红黑树实现的有序 Map', 'TreeMap 的 Entry 节点包含 key、value、left、right、parent、color 六个字段。红黑树是一棵近似平衡的二叉搜索树，确保查找、插入、删除的时间复杂度都是 O(log n)。', 'P0'),
(6, 2, '排序规则：自然排序或 Comparator', '构造时可传入 Comparator 自定义排序，若不传则要求 key 实现 Comparable 接口。所有 key 必须可互相比较，否则抛 ClassCastException。Key 不允许为 null（若使用自然排序）。', 'P0'),
(6, 3, '红黑树五条性质保证平衡', '1. 节点非红即黑 2. 根节点黑色 3. 叶子（NIL）黑色 4. 红节点子必黑（无连续红）5. 任意节点到叶子所有路径黑节点数相同。性质 4+5 保证最长路径不超过最短路径的 2 倍。', 'P0'),
(6, 4, '插入后修复：变色 + 旋转', '新插入节点默认为红色。若父节点为黑色，无需修复。若父节点为红色（违反性质 4），分三种 case：叔叔红色（变色上溯）、叔叔黑色且当前是内侧孙子（旋转到外侧）、叔叔黑色且当前是外侧孙子（旋转+变色）。最多 2 次旋转即可恢复平衡。', 'P1'),
(6, 5, '删除后修复：更复杂的变色+旋转', '删除比插入更复杂。若删除的是红色节点，直接删除。若删除的是黑色节点，需要从兄弟节点"借"黑色，最多 3 次旋转恢复平衡。核心是保证黑高不变。', 'P1'),
(6, 6, '与 HashMap 对比', 'TreeMap 按 key 有序，操作 O(log n)；HashMap 无序，操作 O(1)。空间上 TreeMap 每个节点需额外存颜色和三个指针（parent/left/right），内存开销更大。选型：需要排序/范围查询时用 TreeMap，否则用 HashMap。', 'P1'),
(6, 7, 'subMap/tailMap/headMap 返回视图', '这三个方法返回的是原 TreeMap 的视图，对视图的修改会反映到原 Map，反之亦然。但视图有范围限制，插入超出范围的 key 会抛 IllegalArgumentException。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(6, NULL, 1, 1, '为什么 TreeMap 用红黑树而不用 AVL 树？', '红黑树 vs AVL 树的选择', '从插入删除的旋转次数考虑', 'AVL 树是严格平衡（高度差 ≤1），查询更快但插入删除旋转次数多。红黑树是弱平衡（最长 ≤ 2× 最短），插入最多旋转 2 次，删除最多旋转 3 次，而 AVL 删除可能旋转 O(log n) 次。TreeMap 需要频繁插入删除，红黑树的综合性能更优。简单记忆：读多用 AVL，写多用红黑树。', 'medium'),
(6, NULL, 1, 2, 'TreeMap 的 key 为什么通常要实现 Comparable？', '深入理解排序机制', '可以不用 Comparable 吗', '可以不实现 Comparable，但构造时必须传入 Comparator。TreeMap 的排序优先级：构造时 Comparator > key 的 Comparable 自然排序。如果两者都没有，put 时会抛 ClassCastException。一个技巧：可以传入 (a, b) -> 0 的 Comparator 来让 TreeMap 退化成只存一个元素的"废 Map"。', 'medium'),
(6, NULL, 1, 3, 'TreeMap 的 containsKey 和 get 时间复杂度是多少？', '分析操作时间复杂度', '从红黑树的查找过程分析', '都是 O(log n)。底层通过 getEntry(key) 方法，从根节点开始逐层比较，根据 Comparable/Comparator 的比较结果决定向左还是向右。红黑树高度不超过 2log(n+1)，所以查找时间复杂度是 O(log n)。相比 HashMap 的 O(1) 慢很多，但好处是可以做范围查询。', 'easy'),
(6, NULL, 1, 4, 'HashMap 的 TreeNode 也是红黑树，和 TreeMap 的 Entry 有什么关系？', 'HashMap 和 TreeMap 中红黑树的区别', '两者都是红黑树，但设计目的不同', 'HashMap.TreeNode 继承自 LinkedHashMap.Entry（间接继承 HashMap.Node），在链表和红黑树之间转换。TreeMap.Entry 是独立定义的红黑树节点。主要区别：1. TreeNode 保留了 next 引用（用于链表化/树化转换），TreeMap.Entry 没有。2. TreeNode 的颜色判断用 hash >= 0（利用 hash 的正负替代颜色标记），Entry 有独立的 boolean color 字段。3. TreeNode 存储的是 hash，比较时先比较 hash 再调用 compareTo；Entry 直接调用 compare/compareTo。', 'hard'),
(6, NULL, 1, 5, '如何在 TreeMap 中找到大于某个 key 的最小 key？', '范围查询的实际应用', 'ceilingKey 方法', '使用 ceilingKey(K key) 方法返回 >= key 的最小 key。对应方法还有 higherKey(> key)、floorKey(<= key)、lowerKey(< key)。这些方法底层都基于 BST 的查找逻辑，时间复杂度 O(log n)。这是 HashMap 无法高效实现的功能。', 'easy');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(6, 'RELATED_PROBLEM', 1, '红黑树原理与在 Java 中的应用', '深入理解红黑树的五条性质、旋转操作，以及与 AVL 树、B 树的区别。', '{"problemId": 9}'),
(6, 'JDK_SOURCE', 2, 'TreeMap.put 方法源码分析', 'fixAfterInsertion 方法实现了红黑树插入后的平衡修复，包含左旋(rotateLeft)、右旋(rotateRight)和变色操作。', '{"classPath": "java.util.TreeMap", "keyMethod": "fixAfterInsertion()"}'),
(6, 'RELATED_PROBLEM', 3, 'HashMap 底层实现原理', 'HashMap 在 JDK 8 中引入了红黑树（链表长度 >= 8 且数组容量 >= 64 时树化），与 TreeMap 的红黑树实现有相似之处也有区别。', '{"problemId": 1}'),
(6, 'RELATED_CONCEPT', 4, 'B 树与 B+ 树', 'MySQL InnoDB 索引使用 B+ 树而非红黑树，因为 B+ 树是多路搜索树，扇出高、高度低，适合磁盘 IO 场景。红黑树是二叉树，高度较高，适合内存场景。', '{"concept": "B+Tree"}'),
(6, 'REAL_WORLD', 5, '一致性哈希中的 TreeMap 应用', '一致性哈希环的实现中，可以用 TreeMap<Long, Node> 来存储虚拟节点，利用 tailMap(hashValue) 查找最近的节点，实现 O(log n) 的虚拟节点定位。', '{"scenario": "ConsistentHash"}');


-- ============================================================
-- 题目 6: HashSet 底层实现原理 (solution_id=7)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(7, 1, 'HashSet 底层就是 HashMap', 'HashSet 内部持有一个 HashMap 实例。add(E e) 调用 map.put(e, PRESENT)，其中 PRESENT 是 static final Object 占位符。所有元素作为 HashMap 的 key 存储，value 都是同一个 PRESENT 对象。', 'P0'),
(7, 2, '基于 HashMap 的 key 唯一性保证去重', 'HashMap 的 key 不能重复（equals 判断），HashSet 天然获得去重能力。contains 方法调用 map.containsKey，remove 调用 map.remove，时间复杂度均为 O(1)。', 'P0'),
(7, 3, '元素需要重写 hashCode 和 equals', '与 HashMap 一致：自定义对象作为元素时，必须重写 hashCode() 和 equals()。hashCode 决定桶位置，equals 在桶内判断是否重复。只重写 equals 不重写 hashCode 会导致"相同"对象放入不同桶，破坏去重语义。', 'P0'),
(7, 4, '允许 null 元素，无序', 'HashSet 允许一个 null 元素。迭代顺序不保证（由 HashMap 内部 hash 分布决定），且不保证随时间保持不变。需要有序 Set 可使用 LinkedHashSet 或 TreeSet。', 'P1'),
(7, 5, '线程不安全', 'HashSet 所有方法非同步。需要线程安全的 Set 可使用 Collections.synchronizedSet 包装，或用 ConcurrentHashMap 的 newKeySet() 方法创建并发 Set。', 'P1'),
(7, 6, '构造函数的"背靠大树"设计模式', 'HashSet 提供了包私有的构造函数 HashSet(int initialCapacity, float loadFactor, boolean dummy)，dummy 参数没有实际用途，仅用于区分构造函数签名，底层创建的是 LinkedHashMap（用于 LinkedHashSet 子类）。这体现了模板方法/钩子模式。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(7, NULL, 1, 1, 'HashSet 是如何保证元素不重复的？', '从底层机制讲清楚', 'HashMap 的 put 方法逻辑', '底层调用 HashMap.put(e, PRESENT)。HashMap.put 分四步：1. 计算 key 的 hash 值。2. 定位桶位置。3. 在桶内遍历，用 hash == other.hash && (key == other || key.equals(other)) 判断是否存在。4. 存在则覆盖 value 并返回旧值，不存在则插入并返回 null。HashSet.add 检查 put 返回值是否 null 来判断是否新增成功。如果 equals 相同、hashCode 也相同，put 返回非 null（PRESENT），add 返回 false。如果只重写了一个，同一对象可能放入不同桶，HashSet 无法识别重复。', 'medium'),
(7, NULL, 1, 2, 'LinkedHashSet 和 TreeSet 的区别？', '有序 Set 的对比', '从底层实现和排序方式对比', 'LinkedHashSet 继承 HashSet，内部使用 LinkedHashMap 维护插入顺序（或访问顺序）。迭代顺序 = 插入顺序。TreeSet 基于 TreeMap（红黑树），元素按自然顺序或 Comparator 排序。性能：LinkedHashSet O(1)（和 HashSet 一样，稍多一点链表维护开销），TreeSet O(log n)。选型：需要排序用 TreeSet，需要保持插入顺序用 LinkedHashSet，都不需要直接用 HashSet。', 'easy'),
(7, NULL, 1, 3, 'HashSet 的 add 方法时间复杂度到底是多少？', '分析时间复杂度', 'HashMap 的 put 决定复杂度', '与 HashMap.put 一致：平均 O(1)，最坏 O(log n)（JDK 8+，桶内链表树化后）。HashMap 内部是数组+链表/红黑树：hash 均匀分布时直接定位 O(1)；hash 冲突严重时，链表长度 > 8 且数组容量 >= 64 会转为红黑树，查找降为 O(log n)。Java 8 之前最坏是 O(n)。', 'medium'),
(7, NULL, 1, 4, '如果想用 HashSet 存储自定义对象，但不想改 hashCode/equals 怎么办？', '实际开发中的替代方案', '可以考虑 TreeSet', '方案一：用 TreeSet 并传入自定义 Comparator（但 TreeSet 是 O(log n)）。方案二：包装一层，创建 Wrapper 类并重写 hashCode/equals，包装原始对象。方案三：使用 Map<关键字段, 原始对象> 手动管理去重逻辑。但最佳实践还是重写 hashCode/equals，这是 Java 对象的基本契约。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(7, 'RELATED_PROBLEM', 1, 'HashMap 底层实现原理', 'HashSet 完全基于 HashMap，理解 HashMap 的 hash 算法、扩容机制、红黑树树化是理解 HashSet 的前提。', '{"problemId": 1}'),
(7, 'RELATED_PROBLEM', 2, 'LinkedHashMap 实现原理与 LRU 缓存', 'LinkedHashSet 继承 HashSet，底层使用 LinkedHashMap，理解双链表维护顺序的原理。', '{"problemId": 7}'),
(7, 'JDK_SOURCE', 3, 'HashSet 的特殊构造函数', 'HashSet(int initialCapacity, float loadFactor, boolean dummy) 是包私有的钩子构造函数，dummy 参数仅用于区分签名，底层创建 LinkedHashMap 而非 HashMap，供 LinkedHashSet 使用。', '{"classPath": "java.util.HashSet", "keyMethod": "HashSet(int, float, boolean)"}'),
(7, 'REAL_WORLD', 4, 'ORM 中 Set 的应用：防止 N+1 查询结果重复', 'Hibernate/MyBatis 使用 Set 存储关联查询结果可自动去重。例如一对多查询时，如果不使用 DISTINCT，SQL 返回的有重复主记录，用 HashSet 收集可天然去重。', '{"scenario": "ORM去重"}'),
(7, 'RELATED_PROBLEM', 5, 'ConcurrentHashMap 的 newKeySet() 并发 Set', 'JDK 8 提供 ConcurrentHashMap.newKeySet() 创建并发的 Set，本质是 ConcurrentHashMap 的 keySet 视图，支持并发操作。', '{"problemId": 2}');


-- ============================================================
-- 题目 7: LinkedHashMap 实现原理与 LRU 缓存 (solution_id=8)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(8, 1, 'HashMap + 双向链表 = LinkedHashMap', 'LinkedHashMap.Entry 继承 HashMap.Node，增加 before/after 两个指针。同时维护一个独立于桶数组的双向链表，连接所有 Entry，保证可预测的迭代顺序。', 'P0'),
(8, 2, 'accessOrder 控制迭代顺序', '构造函数的 accessOrder 参数：false（默认）= 插入顺序，迭代顺序与 put 顺序一致；true = 访问顺序，每次 get/put 都会将节点移到链表末尾（afterNodeAccess 回调）。这是 LRU 缓存的基础。', 'P0'),
(8, 3, 'LRU 缓存的实现：重写 removeEldestEntry', '继承 LinkedHashMap 并重写 removeEldestEntry(Map.Entry eldest)，返回 true 时自动删除最老的条目（链表头部）。配合 accessOrder=true，每次访问后节点移到尾部，头部自然就是"最久未使用"的节点，达到 LRU 效果。', 'P0'),
(8, 4, 'afterNodeAccess 和 afterNodeInsertion 钩子', 'HashMap 预留了三个回调方法供 LinkedHashMap 重写：afterNodeAccess（访问节点后，将节点移至链表尾部）、afterNodeInsertion（插入节点后，调用 removeEldestEntry 判断是否删除最老节点）、afterNodeRemoval（删除节点后，从链表中移除）。这是模板方法模式的应用。', 'P1'),
(8, 5, 'containsValue 比 HashMap 快', 'HashMap 的 containsValue 需要双重遍历（遍历桶数组 + 桶内链表），O(n*m)。LinkedHashMap 通过双向链表遍历，只需一次遍历，O(n)。因为链表连接所有 Entry，不需要跨越空的桶位。', 'P1'),
(8, 6, '迭代时修改的注意事项', 'LinkedHashMap 的迭代器也是 fail-fast 的。但遍历双向链表时不受哈希桶表扩容影响（链表独立），因此迭代过程中若发生扩容不会抛出异常（前提是没有结构性增删），相比 HashMap 有微弱优势。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(8, NULL, 1, 1, '你用 LinkedHashMap 实现过 LRU 缓存吗？写出关键代码', '面试高频手写题', 'accessOrder=true + removeEldestEntry', '关键三步：1. 继承 LinkedHashMap 并构造时设置 accessOrder=true（在 super 构造函数中传参）。2. 重写 removeEldestEntry：return size() > maxSize。3. 考虑线程安全：用 Collections.synchronizedMap 包装，或用 ConcurrentHashMap 自己实现。面试中建议说出完整代码结构，并补充：生产环境通常用 Caffeine 或 Guava Cache，而不是手写 LinkedHashMap 实现。', 'medium'),
(8, NULL, 1, 2, 'LinkedHashMap 的双向链表和 HashMap 的桶数组链表/红黑树是什么关系？', '理清两种链表结构', '两套独立结构', '它们是独立的。桶数组中的链表/红黑树用于解决哈希冲突（纵向），而 LinkedHashMap 的双向链表贯穿所有 Entry（横向），用于维护插入/访问顺序。一个 Entry 同时存在于两个结构中：hash 冲突链（通过 next 指针）和顺序链（通过 before/after 指针）。修改操作需要同时维护两套结构，因此 LinkedHashMap 的 put 稍慢于 HashMap。', 'hard'),
(8, NULL, 1, 3, 'LinkedHashMap 的 removeEldestEntry 默认返回什么？为什么？', '理解钩子方法的设计', '模板方法模式的开放-封闭原则', '默认返回 false，即永不过期。这是模板方法模式的设计：HashMap.putVal 中调用 afterNodeInsertion(evict)，LinkedHashMap 的 afterNodeInsertion 调用 removeEldestEntry。父类提供默认行为（不删除），子类可按需重写。Spring 的事务管理、MyBatis 的插件拦截都是类似思想。', 'medium'),
(8, NULL, 1, 4, 'ConcurrentLinkedHashMap 或 Caffeine 是如何实现线程安全的 LRU 的？', '生产级别的 LRU 方案', 'W-TinyLFU 算法', 'LinkedHashMap 实现 LRU 的主要问题是：1. 非线程安全。2. 全局锁效率低。3. LRU 在某些场景下命中率不如 LFU。Caffeine 使用 W-TinyLFU（Window TinyLFU）算法，结合了 LRU 和 LFU 的优点，使用 Count-Min Sketch（CMS）做频率统计，Striped Ring Buffer 做淘汰策略，性能远超 Guava Cache 和 LinkedHashMap。核心是：用概率数据结构近似记录访问频率，内存开销极小。', 'hard');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(8, 'RELATED_PROBLEM', 1, 'HashMap 底层实现原理', 'LinkedHashMap 继承自 HashMap，重写了 newNode 等方法来创建带 before/after 指针的 Entry，理解 HashMap 是理解 LinkedHashMap 的前提。', '{"problemId": 1}'),
(8, 'JDK_SOURCE', 2, 'HashMap 中的三个钩子方法', 'afterNodeAccess、afterNodeInsertion、afterNodeRemoval 是 HashMap 预留给 LinkedHashMap 实现的回调钩子，在 putVal、removeNode 等核心方法中调用，体现了模板方法模式。', '{"classPath": "java.util.HashMap", "keyMethod": "afterNodeAccess()"}'),
(8, 'RELATED_CONCEPT', 3, 'Caffeine 缓存框架', 'Caffeine 是当前 Java 生态最优秀的内存缓存框架，使用 W-TinyLFU 淘汰策略，性能比 Guava Cache 高 5-6 倍。Spring Boot 2.x+ 已默认集成。', '{"concept": "Caffeine"}'),
(8, 'REAL_WORLD', 4, 'MyBatis 二级缓存的 LRU 实现', 'MyBatis 的 LruCache 类直接继承了 LinkedHashMap 来实现 LRU 淘汰策略，代码非常简洁，是 LinkedHashMap 在生产环境中的典型应用。', '{"scenario": "MyBatis LruCache"}'),
(8, 'RELATED_CONCEPT', 5, 'Redis 的 LRU 与 LFU 淘汰策略', 'Redis 的 volatile-lru/allkeys-lru 使用近似 LRU（采样淘汰），Redis 4.0 新增 LFU 模式。对比 Java 的 LinkedHashMap LRU 实现，可加深对缓存淘汰算法的理解。', '{"concept": "Redis LRU/LFU"}');


-- ============================================================
-- 题目 8: 快速失败（fail-fast）和安全失败（fail-safe）的区别 (solution_id=9)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(9, 1, 'fail-fast：基于 modCount 检查', 'Java 集合类（ArrayList, HashMap 等）的迭代器在初始化时记录 expectedModCount，每次 next/remove 时检查 expectedModCount == modCount。若不等，说明集合在迭代期间被结构性修改，立即抛出 ConcurrentModificationException 终止迭代。', 'P0'),
(9, 2, 'fail-safe：操作快照（snapshot）', 'java.util.concurrent 包下的集合（CopyOnWriteArrayList, ConcurrentHashMap 等）的迭代器遍历的是原始数据的快照或弱一致性视图。迭代期间集合修改不影响迭代器，不会抛 ConcurrentModificationException，但可能读到旧数据。', 'P0'),
(9, 3, '代表集合与实现方式对比', 'fail-fast 代表：ArrayList、HashMap、HashSet（通过 modCount）。fail-safe 代表：CopyOnWriteArrayList（复制整个数组）、ConcurrentHashMap（分段/节点级锁，弱一致性迭代器）。', 'P1'),
(9, 4, 'fail-fast 不一定保证能检测到', 'modCount 检查是"尽力而为"的：如果并发修改发生在迭代器的两次检查之间且在同一个"检查窗口"内完成了多次修改且 modCount 恰好回到初始值，则可能漏检。因此 fail-fast 不能用于实现正确性，仅用于快速暴露 bug。', 'P1'),
(9, 5, '单线程下的 fail-fast', '单线程中使用增强 for 循环（for-each）或 forEach 遍历时直接调用集合的 remove/add 也会触发 ConcurrrentModificationException。必须使用 Iterator.remove() 来安全删除，因为 Iterator.remove 会同步 expectedModCount。', 'P1'),
(9, 6, 'foreach 与 Iterator 的关系', 'Java 的增强 for 循环（for (T t : collection)）编译后等价于通过 Iterator 遍历。因此 foreach 同样受到 fail-fast 机制约束，不能在遍历中直接修改集合。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(9, NULL, 1, 1, 'fail-safe 一定比 fail-fast 好吗？', '辩证看待两种机制', '没有绝对的好坏，各有取舍', '不是。fail-fast 是"尽早发现问题"的思想，在开发/测试阶段暴露并发修改 bug，避免数据不一致导致更难排查的线上问题。fail-safe 的代价：1. 内存开销大（CopyOnWriteArrayList 每次修改都复制整个数组）。2. 数据可能不一致（迭代器看到的是旧快照）。选型：对数据一致性要求高、希望尽早暴露问题的单线程/低并发场景用 fail-fast；对可用性要求高、允许短暂不一致的高并发场景用 fail-safe。', 'medium'),
(9, NULL, 1, 2, 'HashMap 在迭代过程中如果触发了扩容，会抛异常吗？', '深入理解 fail-fast 的边界', '扩容会修改 modCount', '会。HashMap 的 resize 方法会 modCount++（虽然注释说这是结构性修改，实际上 resize 确实改变了内部结构）。如果迭代期间另一位线程触发了扩容，迭代器检测到 modCount 变化会抛 ConcurrentModificationException。但 HashMap 本身线程不安全，多线程同时操作可能导致死循环（JDK 7）或数据丢失（JDK 8），异常是较轻的后果。', 'hard'),
(9, NULL, 1, 3, 'ConcurrentHashMap 的迭代器是强一致性还是弱一致性？', '深入 ConcurrentHashMap 的 fail-safe', '弱一致性', 'ConcurrentHashMap 的迭代器是弱一致性（weakly consistent）：1. 创建迭代器时不会抛 CME。2. 迭代器遍历的是创建时的快照（实际是分段遍历，可能看到创建后的部分更新）。3. size() 方法返回的是近似值（不是精确值，因为计数分片）。这种设计是为了避免全局锁，提升并发性能。需要精确计数的场景应使用 AtomicLong 配合业务流程。', 'medium'),
(9, NULL, 1, 4, '如何在多线程环境下安全地遍历一个 List？', '实际开发中的解决方案', 'CopyOnWriteArrayList 或加锁', '方案有三：1. CopyOnWriteArrayList（读多写少，写操作代价高）。2. 遍历时对原集合加锁（Collections.synchronizedList + synchronized 块），但需手动管理锁。3. 使用并发安全的集合 + toArray() 获取快照再遍历。没有万能方案，需要根据读写比例、数据量、一致性要求综合选择。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(9, 'JDK_SOURCE', 1, 'AbstractList.modCount 的设计', 'modCount 是 AbstractList 中的 protected transient int 字段。每次结构性修改（add/remove）自增。子类的迭代器（Itr/ListItr）通过 checkForComodification() 方法比对 expectedModCount 和 modCount。', '{"classPath": "java.util.AbstractList", "keyMethod": "modCount"}'),
(9, 'RELATED_PROBLEM', 2, 'CopyOnWriteArrayList 原理', '写时复制（COW）思想：每次修改（add/set/remove）都加 ReentrantLock，复制整个数组，修改新数组，最后替换引用。读操作无锁。适合读多写少的场景如事件监听器列表。', '{"problemId": null}'),
(9, 'RELATED_PROBLEM', 3, 'ConcurrentHashMap 如何保证线程安全', 'ConcurrentHashMap 的迭代器弱一致性设计，是与 fail-fast 集合的重要区别之一。', '{"problemId": 2}'),
(9, 'RELATED_CONCEPT', 4, 'COW（Copy-On-Write）设计思想', '写时复制不仅用于 CopyOnWriteArrayList，还广泛应用于：Linux fork() 进程创建、Redis BGSAVE 持久化、Docker 镜像分层存储、JVM ZGC 的染色指针页面重映射。核心是：读共享，写复制。', '{"concept": "Copy-On-Write"}'),
(9, 'REAL_WORLD', 5, 'Android 开发中 Cursor 的 fail-fast', 'Android 的 Cursor 也有类似 fail-fast 机制。当底层数据变更时，Cursor 可能触发重新查询或关闭，防止使用过期的数据引用。了解这一思想可迁移到各种数据访问场景。', '{"scenario": "Android Cursor"}');


-- ============================================================
-- 题目 9: 红黑树原理与在 Java 中的应用 (solution_id=10)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(10, 1, '五条核心性质', '1. 节点非红即黑。2. 根节点黑色。3. NIL 叶子节点黑色。4. 红色节点子节点必须是黑色（不能连续红）。5. 从根到任意叶子，经过的黑色节点数相同（黑高一致）。性质 4+5 保证最长路径 ≤ 2 × 最短路径。', 'P0'),
(10, 2, '红黑树 vs AVL 树', 'AVL 严格平衡（高度差 ≤ 1），查询更快但插入删除旋转多。红黑树弱平衡，插入最多旋转 2 次，删除最多旋转 3 次，综合写性能更优。Java 选择红黑树是因为 HashMap/TreeMap 需要频繁插入删除。', 'P0'),
(10, 3, '三种基本操作：变色、左旋、右旋', '变色：改变节点颜色。左旋：将右子节点提升为父节点，原父节点变为左子节点（逆时针）。右旋：对称操作（顺时针）。旋转保持 BST 性质不变，用于调整树的结构以恢复红黑树性质。', 'P0'),
(10, 4, '插入修复：先标红，再修复', '新插入节点永远是红色。分情况：Case 1 - 叔叔红色（父叔都变黑，祖父变红，问题上溯）。Case 2 - 叔叔黑色，当前是内侧孙子（旋转到外侧变为 Case 3）。Case 3 - 叔叔黑色，当前是外侧孙子（旋转父节点 + 变色）。', 'P1'),
(10, 5, '删除修复：兄弟借黑', '删除比插入复杂。关键：删除红色节点直接删；删除黑色节点需要从兄弟"借"一个黑色。分四种 case：兄弟红色、兄弟黑色且侄子全黑、兄弟黑色且远侄子黑近侄子红、兄弟黑色且远侄子红。', 'P1'),
(10, 6, '在 Java 中的三处应用', '1. TreeMap/TreeSet：直接用红黑树实现有序容器。2. HashMap（JDK 8+）：链表长度 >= 8 且数组容量 >= 64 时转为红黑树，退化为 <= 6 时转回链表。3. ConcurrentHashMap：与 HashMap 类似的树化策略。', 'P0'),
(10, 7, '时间复杂度分析', '查找、插入、删除均为 O(log n)。红黑树高度最多 2log(n+1)，旋转操作是 O(1) 的常数时间。空间开销：每个节点需额外存储颜色（1 bit）和父引用（相比 BST 多一个指针）。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(10, NULL, 1, 1, '为什么 HashMap 链表长度到 8 才转红黑树？', '理解树化的阈值设计', '泊松分布 + 性能权衡', '理想情况下 HashMap 中桶内元素数量服从 λ=0.5 的泊松分布。根据泊松分布，桶内元素达到 8 的概率约为 0.00000006（千万分之六），概率极低。如果真达到了，说明 hash 算法有问题或遭到哈希碰撞攻击。此时用红黑树的 O(log n) 替代链表的 O(n) 以防退化。为什么不更低（如 4）转？因为红黑树节点占用内存约是链表节点的 2 倍（TreeNode 约 56 字节 vs Node 约 32 字节），过早树化浪费内存。8 是内存与性能的平衡点。', 'hard'),
(10, NULL, 1, 2, '红黑树在 HashMap 中的树化和退链的阈值为什么不同？', '树化阈值 8，退链阈值 6', '避免频繁转换的震荡', '树化阈值 8，退链阈值 6，中间留了一个缓冲区。如果设成一样的（如都是 8），当 size 在 7-9 之间波动时，会频繁在链表和红黑树间切换，每次切换都要重建结构，开销巨大。差异设计避免了这种"震荡"现象。', 'medium'),
(10, NULL, 1, 3, '手写红黑树的插入修复过程', '面试可能要求白板推演', '一步步画图演示', '以插入序列 [10, 5, 15, 3, 8, 12, 18, 6] 为例（假定 8 为红色需要修复）。插入 6 作为 8 的左子节点（红色），此时 8 和 5 都是红色违反性质 4：父(8)红、叔(null=黑)、当前是外侧孙子 → Case 3：对祖父 5 右旋，5 变红、8 变黑，恢复平衡。建议面试时带画板逐步演示。', 'hard'),
(10, NULL, 1, 4, '除了红黑树还有哪些自平衡二叉搜索树？', '拓展知识广度', 'AVL, Splay Tree, Treap', '主要自平衡 BST：1. AVL 树：严格平衡，查询更快（常用于读多写少的场景）。2. Splay Tree（伸展树）：访问元素后通过旋转将其移至根，适合局部性强的场景（如缓存）。3. Treap：Tree + Heap，随机优先级保证期望平衡，实现简单。4. 替罪羊树（Scapegoat Tree）：不做旋转，不平衡时直接拍扁重建。Java 选择红黑树是因为综合读写场景最平衡。', 'medium'),
(10, NULL, 1, 5, '为什么数据库索引用 B+ 树而不使用红黑树？', '树结构的应用场景对比', '磁盘 IO 是关键', '核心原因是磁盘 IO 开销。B+ 树是多路搜索树，每个节点可以存数百个 key，树的高度通常只有 2-4 层（百万级数据也只需 3 层）。红黑树是二叉树，100 万数据树高约 20 层，意味着最多需要 20 次磁盘 IO（每次查找一个节点）。而 B+ 树 3 层只需 3 次磁盘 IO。磁盘 IO 是主要瓶颈，因此数据库选择矮胖的 B+ 树而非瘦高的红黑树。', 'hard');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(10, 'RELATED_PROBLEM', 1, 'TreeMap 底层实现原理', 'TreeMap 直接用红黑树实现，是红黑树在 Java 中最典型的应用。', '{"problemId": 5}'),
(10, 'RELATED_PROBLEM', 2, 'HashMap 底层实现原理（JDK 8 红黑树部分）', 'HashMap 链表树化是面试中必问的红黑树应用场景，理解树化/退链的阈值设计和震荡防护。', '{"problemId": 1}'),
(10, 'JDK_SOURCE', 3, 'HashMap.TreeNode 源码', 'TreeNode 继承 LinkedHashMap.Entry，约 550 行代码。关键方法：treeify（链表转树）、untreeify（树转链表）、putTreeVal、removeTreeNode、balanceInsertion（插入修复）、balanceDeletion（删除修复）、rotateLeft、rotateRight。', '{"classPath": "java.util.HashMap", "keyMethod": "TreeNode.treeify()"}'),
(10, 'RELATED_CONCEPT', 4, 'B+ 树与 MySQL InnoDB 索引', 'B+ 树是多路平衡搜索树，与红黑树的对比可深入理解"内存数据结构 vs 磁盘数据结构"的设计差异。', '{"concept": "B+Tree"}'),
(10, 'RELATED_CONCEPT', 5, 'LSM Tree（Log-Structured Merge-Tree）', 'LSM 树是另一种重要的树结构，用于 RocksDB、LevelDB、HBase 等写密集型存储引擎。通过顺序写 + 后台合并优化写性能，与 B+ 树、红黑树形成对比。', '{"concept": "LSM-Tree"}'),
(10, 'REAL_WORLD', 6, 'Linux CFS 调度器的红黑树应用', 'Linux 完全公平调度器（CFS）使用红黑树管理进程的虚拟运行时间（vruntime）。最左边的节点是 vruntime 最小的进程，即下一个要被调度的进程。这是红黑树在操作系统内核中的经典应用。', '{"scenario": "Linux CFS Scheduler"}');


-- ============================================================
-- 题目 10: Collections 工具类常用方法 (solution_id=11)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(11, 1, '线程安全包装方法', 'synchronizedXxx 系列：synchronizedList、synchronizedMap、synchronizedSet 等。内部使用 synchronized 代码块包装原始集合的每个方法，返回一个同步包装器。遍历时需手动用 synchronized 块包裹。', 'P0'),
(11, 2, '不可变集合', 'unmodifiableXxx 系列：unmodifiableList、unmodifiableMap 等。返回一个只读视图，对视图的任何修改操作（add/remove/clear）都会抛 UnsupportedOperationException。常用于方法返回值，保护内部数据不被外部修改。', 'P0'),
(11, 3, '排序与查找', 'sort(List) 使用 TimSort（归并排序的改进版），O(n log n)，稳定排序。binarySearch(List, key) 二分查找，要求列表已排序。reverse、shuffle、swap 等辅助方法。', 'P0'),
(11, 4, '获取极值与填充', 'min/max(Collection) 返回集合中最值元素。frequency(Collection, Object) 返回元素出现次数。fill(List, T) 用指定元素填充整个列表。copy、replaceAll、indexOfSubList 等。', 'P1'),
(11, 5, '空集合与单元素集合', 'emptyList()、emptySet()、emptyMap() 返回不可变的空集合实例（单例），避免返回 null，减少 NPE 风险。singletonList、singletonMap 同理。这些方法返回的集合不可变。', 'P1'),
(11, 6, '类型安全集合', 'checkedXxx 系列：checkedList、checkedMap 等。在运行时检查插入元素的类型，防止泛型擦除后插入错误类型的元素（如通过原始类型绕过编译期检查）。主要用于与遗留代码交互的场景。', 'P2'),
(11, 7, 'Collections.synchronizedList 的局限性', 'synchronizedList 包装的集合虽然每个方法都是同步的，但复合操作（如 if(!list.contains(x)) list.add(x)）不是原子的，需要外部加锁。另外迭代时必须手动用 synchronized 块包裹整个迭代过程。JDK 5+ 更推荐使用 java.util.concurrent 下的并发集合。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(11, NULL, 1, 1, 'Collections.synchronizedList 和 Vector 有什么区别？', '新旧同步方式对比', '从实现方式和灵活性对比', 'Vector 是 JDK 1.0 遗留类，直接在方法上加 synchronized。synchronizedList 是包装器模式，可以包装任意 List 实现（ArrayList、LinkedList 等），更灵活。但本质都是方法级同步，性能相当。主要区别：1. Vector 是自己实现的，synchronizedList 是包装。2. 迭代时都需要手动加锁。3. Vector 可以设置 capacityIncrement，synchronizedList 不行。现在应该优先使用 CopyOnWriteArrayList 或并发集合。', 'medium'),
(11, NULL, 1, 2, 'Collections.unmodifiableList 返回的列表真的不可变吗？', '浅层不可变性', '引用的不可变 vs 元素的不可变', '列表引用本身不可变（不能 add/remove），但列表中的元素是可变的。如果元素是可变对象（如自定义 JavaBean），仍可通过 get(index).setXxx() 修改元素状态。要彻底不可变需元素本身也是不可变对象（如 String、Integer、或通过 record/不可变类）。另一点：原列表修改后，unmodifiableList 视图会"看到"变化（因为只是视图，没有复制数据）。', 'medium'),
(11, NULL, 1, 3, 'Collections.sort 底层用的是什么排序算法？', 'TimSort 详解', '归并排序 + 插入排序组合', 'JDK 7 开始默认使用 TimSort（源自 Python）。TimSort 的核心思想：1. 扫描数组找已经有序的连续子序列（run）。2. 短 run（< 32）用二分插入排序扩充。3. 用归并排序合并各个 run。TimSort 是稳定的排序算法，时间复杂度 O(n log n)，对部分有序的数组尤其快（接近 O(n)）。比传统的归并排序和快速排序在实际数据上表现更好。', 'hard'),
(11, NULL, 1, 4, 'Collections.emptyList() vs new ArrayList<>() 有什么区别？', '空集合的使用场景', '不可变单例 vs 空可变集合', '核心区别：1. Collections.emptyList() 返回的是一个不可变单例（全局只有一个实例），节省内存，但不能修改。new ArrayList<>() 每次都创建新对象，可修改。2. 最佳实践：方法返回值若无元素应返回 Collections.emptyList() 而非 null（避免调用方 NPE）。3. 注意 emptyList() 返回的是 List<T> 类型擦除后的对象，可赋值给任意泛型 List。4. JDK 9+ 可用 List.of() 替代。', 'easy'),
(11, NULL, 1, 5, 'Collections.synchronizedMap 和 ConcurrentHashMap 如何选择？', '并发 Map 的选型', '锁粒度、性能、功能的权衡', '优先选 ConcurrentHashMap。原因：1. 锁粒度：synchronizedMap 对整个 Map 加锁，ConcurrentHashMap 分段/节点级锁，并发度更高。2. 功能：synchronizedMap 需要外部同步复合操作，CHM 提供了 putIfAbsent、computeIfAbsent 等原子复合操作。3. 迭代：synchronizedMap 迭代需手动加锁，CHM 弱一致性迭代器无需额外同步。4. null：CHM 不存储 null key/value，synchronizedMap 可以。仅在需要 null 值、或与遗留代码兼容时选 synchronizedMap。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(11, 'JDK_SOURCE', 1, 'Collections.SynchronizedList 源码', 'SynchronizedList 是一个静态内部类，通过 final Object mutex 作为互斥锁。每个方法都包裹在 synchronized(mutex) 块中。注意：iterator() 返回的迭代器没有加锁，需要调用方手动同步。', '{"classPath": "java.util.Collections", "keyMethod": "SynchronizedList"}'),
(11, 'RELATED_CONCEPT', 2, 'TimSort 排序算法', 'TimSort 是归并排序和插入排序的混合排序算法，稳定、自适应（利用数据已有的顺序）。Python、Java、Android Dalvik 都使用 TimSort 作为默认排序算法。', '{"concept": "TimSort"}'),
(11, 'RELATED_PROBLEM', 3, 'CopyOnWriteArrayList 原理', '与 Collections.synchronizedList 对比：COW 读无锁但写开销大，synchronizedList 读需加锁但写开销小，选型取决于读写比例。', '{"problemId": null}'),
(11, 'REAL_WORLD', 4, 'Guava 的 ImmutableList.of() vs Collections.unmodifiableList', 'Guava 的 ImmutableList 是真正不可变的（内部类 final + 所有修改方法抛异常 + 类本身 final 不能被继承），而 Collections.unmodifiableList 只是视图。Guava 提供了 ImmutableList、ImmutableMap 等完整的不可变集合体系。', '{"scenario": "Guava ImmutableCollections"}'),
(11, 'RELATED_CONCEPT', 5, 'Java 9+ List.of() / Set.of() / Map.of()', 'JDK 9 引入了便捷的不可变集合工厂方法。List.of("a", "b", "c") 比 Arrays.asList() 更简洁，且返回的集合真正不可变。但 Arrays.asList 返回值可变（可 set 不可 add/remove），仍是常用的快速创建方式。', '{"concept": "Java9-ImmutableCollections"}');

-- Batch 1 完成
SELECT 'Batch 1: 题目 3-10 (8道题) 补全完成' AS result;
