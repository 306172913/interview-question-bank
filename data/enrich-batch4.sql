USE interview_question_bank;

-- ============================================================
-- Batch 4: 题目 31-40 MySQL
-- 包含: InnoDB索引, 事务隔离, MVCC, 锁机制, 日志系统,
--       SQL优化, 分库分表, Buffer Pool, 主从复制, 慢查询分析
-- ============================================================

-- ============================================================
-- 题目 31: MySQL InnoDB 索引原理（B+ 树）(solution_id=32)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(32, 1, 'B+ 树的结构特点', '1. 数据只存储在叶子节点（非叶子节点只存索引 key+指针）。2. 叶子节点通过双向链表连接（支持范围查询）。3. 每个节点可存多个 key（多路搜索，扇出率可达 1000+）。4. 所有叶子节点在同一层（绝对平衡，任何数据访问的 IO 次数相同）。', 'P0'),
(32, 2, 'B+ 树 vs B 树 vs 二叉树 vs Hash', 'B+ 树优势：非叶节点不存数据，扇出率更高，树高更矮（百万数据仅 3 层）；叶子节点链表支持高效范围查询。B 树：非叶也存数据，范围查询需要中序遍历。二叉树/红黑树：树高太高（百万数据约 20 层），磁盘 IO 多。Hash：等值查询 O(1) 但无序，无法范围查询和排序。', 'P0'),
(32, 3, '聚簇索引 vs 二级索引', '聚簇索引（Clustered Index）：叶子节点存完整行数据，InnoDB 主键索引即聚簇索引。二级索引（Secondary Index）：叶子节点存主键值，查询需回表（覆盖索引除外）。InnoDB 表必须要有聚簇索引：有主键用主键，无主键用第一个唯一非空索引，都没有用隐藏 ROW_ID（6 字节）。', 'P0'),
(32, 4, '回表与覆盖索引', '回表：通过二级索引查到主键，再回聚簇索引查完整行。覆盖索引：查询列都在索引中，不需要回表（Extra 显示 Using index）。这是重要的 SQL 优化手段：尽量使用覆盖索引减少回表 IO。', 'P0'),
(32, 5, '最左前缀原则', '联合索引 (a, b, c) 会创建三个"虚拟"索引：a、(a, b)、(a, b, c)。查询条件从最左列开始匹配：a=? 走索引，a=? AND b=? 走索引，b=? 不走索引（断开最左）。范围查询（> < between like）后的列不走索引。这就是为什么联合索引的列顺序很重要——区分度高的列放最左边。', 'P1'),
(32, 6, '索引下推（ICP - Index Condition Pushdown）', 'MySQL 5.6+ 特性。普通查询：引擎层查出数据 → Server 层过滤。ICP：引擎层先用索引中的列过滤（即使不满足最左前缀），减少回表次数和返回到 Server 层的数据量。如联合索引 (name, age)，查询 name like ''张%'' and age=20，ICP 在引擎层就过滤 age，只回表满足条件的行。', 'P1'),
(32, 7, '为什么推荐使用自增主键？', '自增 ID 插入总是在 B+ 树最右侧追加，页分裂概率低，磁盘 IO 少。UUID/雪花 ID：无序插入导致频繁页分裂（将满页分裂为两个半页），页填充率低（约 65% vs 自增 95%+），浪费空间且影响查询性能。这也是为什么 InnoDB 推荐自增 ID。', 'P1');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(32, NULL, 1, 1, 'B+ 树一个节点能存多少条数据？如何计算？', 'B+ 树的扇出率', '页大小 / 单条索引大小', '以 InnoDB 默认页 16KB 为例。非叶节点存 key + 子节点指针。假设 bigint 主键（8 字节）+ 指针（6 字节）= 14 字节/条。扣除页头尾（约 1KB），15KB / 14 ≈ 1000+。即一个非叶节点可存 1000+ 个分支。三层 B+ 树：1000^2 个非叶节点索引 × 1000 个叶子数据 = 约 10 亿行。所以实际百万级数据通常 3 层就够。', 'medium'),
(32, NULL, 1, 2, '联合索引 (a,b,c)，查询 where b=1 and a=2 会走索引吗？', '最左前缀的细节', 'MySQL 优化器会自动调整顺序', '会。MySQL 查询优化器会分析条件，自动将 a=2 和 b=1 的顺序调整为符合联合索引的最左前缀。但 where b=1 and c=2 不走索引（因为缺少 a）。where a>1 and b=1 只有 a 走索引（范围查询后的列不走）。where a=1 order by b 走索引且避免 filesort。where a=1 group by b 同理。', 'medium'),
(32, NULL, 1, 3, '为什么 MySQL 索引用 B+ 树而不用 B 树？', 'B+ 树的设计优势', '数据位置 + 范围查询', '三个核心原因：1. B+ 树非叶不存数据，扇出率更高，树高更矮，磁盘 IO 更少。2. B+ 树叶子节点链表支持高效范围查询（order by、between、>），B 树需要中序遍历效率低。3. B+ 树所有数据都在叶子层，查询稳定性好（每次查询 IO 次数相同）。唯一 B 树的优势是：如果访问的数据恰好在非叶子节点，可以"提前"返回（但概率极低且不稳定）。', 'easy'),
(32, NULL, 1, 4, '页分裂（Page Split）是怎么回事？如何优化？', 'B+ 树的维护代价', '页满时插入', '当一个 B+ 树页（默认 16KB）满了又要插入新数据时，需要页分裂：分配新页 → 将原页 50% 数据移到新页 → 更新父节点指针。页分裂导致磁盘 IO 翻倍、页填充率下降、树可能变高。优化：1. 自增主键（永远在最后插入，不分裂）。2. 适当设置页填充度（MERGE_THRESHOLD，默认 50%）。3. 选择合适的主键类型（int > bigint > UUID）。4. 定期 OPTIMIZE TABLE 重建表。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(32, 'RELATED_PROBLEM', 1, 'SQL 优化实战技巧', '索引是 SQL 优化的核心，理解索引结构才能理解 explain 输出和优化策略。', '{"problemId": 36}'),
(32, 'JDK_SOURCE', 2, 'InnoDB 存储引擎的 B+ 树源码参考', 'MySQL 源码中 dict0dict.h 定义了 B+ 树的节点结构。每个索引对应一棵 B+ 树（dict_index_t），根节点页号存储在数据字典中。', '{"classPath": "MySQL:storage/innobase/include/dict0dict.h"}'),
(32, 'RELATED_CONCEPT', 3, 'LSM Tree vs B+ Tree', 'LSM Tree（RocksDB/LevelDB）通过顺序写 + 后台合并优化写性能，牺牲读性能。B+ Tree 读写平衡。这是"写优化"vs"读优化"引擎的根本差异。', '{"concept": "LSM-Tree"}'),
(32, 'REAL_WORLD', 4, '索引选择性与 Cardinality', 'SHOW INDEX 中的 Cardinality 是索引区分度的近似值。Cardinality/总行数 越接近 1，索引区分度越好。低区分度（如性别字段）建索引意义不大。MySQL 优化器根据 Cardinality 决定是否使用索引。', '{"scenario": "Cardinality"}'),
(32, 'RELATED_CONCEPT', 5, '全文索引与倒排索引', 'MySQL InnoDB 5.6+ 支持全文索引（FULLTEXT），底层是倒排索引。适用于文本搜索场景，但功能弱于 Elasticsearch（ES 基于 Lucene 的倒排索引，支持更复杂的相关性评分和分词）。', '{"concept": "Fulltext-Index"}');


-- ============================================================
-- 题目 32: MySQL 事务隔离级别与并发问题 (solution_id=33)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(33, 1, '四种隔离级别与三大并发问题', 'READ UNCOMMITTED（读未提交）：脏读 ✓、不可重复读 ✓、幻读 ✓。READ COMMITTED（RC，读已提交）：脏读 ✗、不可重复读 ✓、幻读 ✓。REPEATABLE READ（RR，可重复读，InnoDB 默认）：脏读 ✗、不可重复读 ✗、幻读 ✗（InnoDB 用 Next-Key Lock 解决了幻读）。SERIALIZABLE（串行化）：全部 ✗。', 'P0'),
(33, 2, '脏读、不可重复读、幻读的定义与区别', '脏读：读到其他事务未提交的数据（回滚则读到脏数据）。不可重复读：同一事务两次读同一行，值不同（其他事务 update 并提交了）。幻读：同一事务两次范围查询，行数不同（其他事务 insert 并提交了）。区别：不可重复读是同一行值变了（update），幻读是行数变了（insert/delete）。', 'P0'),
(33, 3, 'InnoDB RR 级别如何解决幻读？', 'Next-Key Lock（临键锁）= Record Lock + Gap Lock。RR 级别下，普通查询使用快照读（无幻读），当前读（SELECT ... FOR UPDATE / UPDATE / DELETE）使用 Next-Key Lock 锁住查询范围和间隙，阻止其他事务插入，从而避免幻读。', 'P0'),
(33, 4, '快照读 vs 当前读', '快照读（Snapshot Read）：普通 SELECT，读 MVCC 快照（ReadView），不加锁，RR 级别下事务内多次读结果一致。当前读（Current Read）：SELECT...FOR UPDATE / UPDATE / DELETE / INSERT，读最新数据并加锁。RR 级别的幻读解决方案（Next-Key Lock）是针对当前读的；快照读天然无幻读（MVCC）。', 'P1'),
(33, 5, '事务隔离级别的实现方式', '读未提交：直接读最新数据，无 MVCC。读已提交 + 可重复读：通过 MVCC（ReadView 创建时机不同，RC 每次查询新建，RR 事务开始时创建）。串行化：所有读写加锁，退化到基于锁的并发控制。MVCC 是实现 RC 和 RR 的核心技术。', 'P1'),
(33, 6, 'Oracle 默认 RC vs MySQL 默认 RR', 'Oracle 默认 READ COMMITTED，MySQL InnoDB 默认 REPEATABLE READ。原因：MySQL 早期 binlog 基于 STATEMENT 格式，RC 级别可能导致主从不一致（如 update where 条件的行顺序依赖）。虽然现在 binlog 默认 ROW 格式已避免此问题，但 InnoDB 默认 RR 已成为历史习惯。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(33, NULL, 1, 1, 'MySQL InnoDB 的 RR 级别真的完全解决了幻读吗？', 'RR 幻读的边界情况', '快照读无幻读，当前读有保护但仍有极限情况', '大部分场景下解决了但有限制：1. 快照读：无幻读（MVCC 保证）。2. 当前读：Next-Key Lock 阻止了大部分幻读。但有一种边界场景：事务 A 先快照读（无锁），事务 B insert 并提交，事务 A 再当前读更新刚插入的行——此时会更新到"幻影行"。严格说这是因为快照读没加锁导致的，不是 Next-Key Lock 失败。所以 RR 解决了"加锁查询"的幻读，不能 100% 说解决所有幻读。SERIALIZABLE 才是严格的无幻读。', 'hard'),
(33, NULL, 1, 2, '为什么互联网公司多用 RC 而不是 RR？', '隔离级别的选择', 'RC vs RR 的工程权衡', '原因：1. RC 锁粒度更小（无 Gap Lock），并发度高（RR 的 Gap Lock 容易造成死锁和锁等待）。2. RC 配合 binlog ROW 格式已保证主从一致（消除了历史 RC 的主从不一致风险）。3. 互联网场景读多写少，RC 减少锁冲突。4. 许多场景用分布式锁/乐观锁替代了数据库 Innodb 锁。5. 死锁概率更低（RC 不使用 Next-Key Lock）。结论：RC + ROW binlog = 现代 MySQL 最佳实践。', 'medium'),
(33, NULL, 1, 3, '事务隔离级别如何设置和查看？', '基本操作', '全局 / 会话级', '查看：SELECT @@transaction_isolation（8.0）/ SELECT @@tx_isolation（5.7）。设置全局：SET GLOBAL transaction_isolation=READ-COMMITTED（重启后生效，或写配置文件）。设置会话：SET SESSION transaction_isolation=READ-COMMITTED（当前连接生效）。MySQL 8.0 的配置文件参数名是 transaction-isolation（注意是横线）。', 'easy'),
(33, NULL, 1, 4, 'SERIALIZABLE 和 RR+SELECT FOR UPDATE 有什么区别？', '串行化对比', '锁的范围和类型不同', 'SERIALIZABLE 下，所有普通 SELECT 自动转为 SELECT ... FOR SHARE（加共享锁），本质上是把快照读变成当前读。而 RR 下 SELECT 默认是快照读（无锁）。所以 SERIALIZABLE 是全锁方案，并发度极低，性能差。生产环境通常用乐观锁+CAS/版本号替代 SERIALIZABLE 的串行化需求。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(33, 'RELATED_PROBLEM', 1, 'MVCC 多版本并发控制原理', 'MVCC 是实现 RC 和 RR 隔离级别的核心技术，理解 ReadView 的创建时机和可见性判断。', '{"problemId": 33}'),
(33, 'RELATED_PROBLEM', 2, 'InnoDB 锁机制：行锁、间隙锁、临键锁', 'RR 级别解决幻读依赖于 Next-Key Lock，理解锁机制是理解隔离级别的基础。', '{"problemId": 34}'),
(33, 'RELATED_CONCEPT', 3, 'PostgreSQL 的隔离级别', 'PG 只有三种隔离级别（没有 READ UNCOMMITTED），默认 RC。PG 用 SSI（Serializable Snapshot Isolation）实现真正的可串行化，是业界最强的事务实现之一。', '{"concept": "PostgreSQL-Isolation"}'),
(33, 'RELATED_CONCEPT', 4, '分布式事务与隔离级别', '跨数据库的分布式事务（XA/Seata）中，隔离级别的语义变得更复杂。全局一致性读需要借助外部协调器。', '{"concept": "Distributed-Transaction"}'),
(33, 'REAL_WORLD', 5, 'Spring @Transactional 的 isolation 属性', 'Spring 提供 DEFAULT（使用数据库默认）、READ_UNCOMMITTED、READ_COMMITTED、REPEATABLE_READ、SERIALIZABLE。注意：不同数据库默认不同（MySQL=RR，Oracle=RC），跨数据库迁移时需关注。', '{"scenario": "Spring-Transaction"}');


-- ============================================================
-- 题目 33: MVCC 多版本并发控制原理 (solution_id=34)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(34, 1, '三个隐藏字段', 'DB_TRX_ID（6 字节）：最近一次修改本行的事务 ID。DB_ROLL_PTR（7 字节）：指向 undo log 中上一个版本的指针（回滚指针）。DB_ROW_ID（6 字节）：隐藏主键（无主键和唯一索引时使用）。这三个字段是实现 MVCC 的基础数据结构。', 'P0'),
(34, 2, 'ReadView：决定可见性的快照', 'ReadView 是事务进行快照读时创建的视图，包含四个关键信息：m_ids（创建时活跃事务 ID 列表）、min_trx_id（最小活跃事务 ID）、max_trx_id（下一个将分配的事务 ID）、creator_trx_id（创建该 ReadView 的事务 ID）。通过 ReadView 判断行的哪个版本对本事务可见。', 'P0'),
(34, 3, '可见性判断规则', '从最新版本沿 undo log 回滚指针向上找：1. DB_TRX_ID == creator_trx_id → 本事务修改的，可见。2. DB_TRX_ID < min_trx_id → 创建 ReadView 前已提交，可见。3. DB_TRX_ID >= max_trx_id → 创建 ReadView 后开始的事务，不可见。4. min_trx_id <= DB_TRX_ID < max_trx_id → 若在 m_ids 中（活跃未提交）→ 不可见；若不在（已提交）→ 可见。', 'P0'),
(34, 4, 'RC vs RR 的 ReadView 创建时机', 'RC（读已提交）：每次 SELECT 都创建新的 ReadView，所以能看到其他事务提交后的新数据。RR（可重复读）：事务中第一次 SELECT 时创建 ReadView，后续 SELECT 复用同一个 ReadView，所以读取结果一致（即使其他事务已提交）。这是两者实现差异的核心。', 'P0'),
(34, 5, 'undo log 的多版本链', '每次行被更新时，InnoDB 将旧版本写入 undo log（记录逆向操作），新行包含指向旧版本的 DB_ROLL_PTR。undo log 形成从新到旧的版本链。MVCC 的可见性判断就是沿着这个版本链找到第一个"对本事务可见"的版本。长事务导致 undo log 链过长且无法清理（purge），占用磁盘空间。', 'P1'),
(34, 6, 'purge 线程清理旧版本', '当 undo log 中的某个版本对所有活跃事务都不可见时，后台 purge 线程会清理该版本回收磁盘空间。长事务（长时间未提交）会阻止 purge，导致 undo log 堆积、表空间膨胀。', 'P1');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(34, NULL, 1, 1, 'MVCC 能解决幻读吗？', 'MVCC 与幻读', '快照读可以，当前读不能', 'MVCC 在快照读（普通 SELECT）时天然能避免幻读：因为 ReadView 在事务开始就确定了可见性，其他事务 insert 的行对本事务不可见。但当前读（SELECT...FOR UPDATE/UPDATE）需要读最新数据，MVCC 不适用，所以需要 Next-Key Lock 来解决幻读。总结：MVCC 解决了快照读的幻读，Next-Key Lock 解决了当前读的幻读。', 'medium'),
(34, NULL, 1, 2, '为什么说 MVCC 是"读不加锁"？', 'MVCC 的无锁读', '多版本避免读写冲突', '传统的并发控制：读加共享锁，写加排他锁 → 读写互斥。MVCC 的"读"是快照读（读历史版本），不涉及加锁；写操作写新版本。读写操作不同的版本 → 读不阻塞写，写不阻塞读。这就是 MVCC 的核心优势：读操作不需要锁，并发性能高。Oracle、PostgreSQL、MySQL InnoDB 都基于 MVCC。', 'medium'),
(34, NULL, 1, 3, '长事务对 MVCC 有什么影响？', '长事务的危害', 'undo log 堆积 + 主从延迟', '1. undo log 无法 purge：长事务的 ReadView 持有最老的活跃事务 ID，该 ID 之前的 undo log 都不能清理 → 磁盘空间膨胀。2. 主从延迟：长事务产生的 binlog 必须在事务提交时才写入 binlog，期间 binlog 延迟累积。3. 锁等待：长事务持有的锁不释放，阻塞其他事务。4. 从库延迟：长事务提交后从库回放时间长。因此 DBA 通常会监控并 kill 超过 N 秒的长事务。', 'medium'),
(34, NULL, 1, 4, 'MVCC 中为什么需要 DB_ROLL_PTR 指向 undo log 而不是直接在行记录中存多个版本？', 'MVCC 的物理存储', '行记录只存最新版本', '存多个版本会让每行数据急剧膨胀（大部分版本都不会被读）。当前方案：行记录只存最新版本 + 回滚指针，旧版本按需从 undo log 构建。undo log 是 append-only（顺序写），效率高。读旧版本时才沿指针链回溯（通常只需回溯 1-2 步），额外开销小。这是"空间换时间" vs "时间换空间"的权衡中选择后者。', 'hard');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(34, 'RELATED_PROBLEM', 1, 'MySQL 事务隔离级别与并发问题', 'MVCC 是实现 RC 和 RR 隔离级别的核心技术，两者密不可分。', '{"problemId": 32}'),
(34, 'RELATED_PROBLEM', 2, 'MySQL 日志系统：redolog、undolog、binlog', 'undo log 是 MVCC 多版本链的物理载体，理解 undo log 的生命周期才能理解 MVCC 的版本管理。', '{"problemId": 35}'),
(34, 'JDK_SOURCE', 3, 'InnoDB 的 ReadView 源码', 'ReadView 类在 read0read.h 中定义，包含 m_ids、m_low_limit_id、m_up_limit_id 等字段。changes_visible() 方法实现了完整的可见性判断逻辑。', '{"classPath": "MySQL:storage/innobase/include/read0read.h"}'),
(34, 'RELATED_CONCEPT', 4, 'PostgreSQL 的 MVCC vs MySQL 的 MVCC', 'PG 的 MVCC 在行中直接存储多个版本（新版 insert + 旧版标记过期），没有 undo log 概念。好处是回滚快，坏处是表容易膨胀需 VACUUM。MySQL 用 undo log 方式，旧版本在 undo 表中，膨胀影响更可控。', '{"concept": "PostgreSQL-MVCC"}'),
(34, 'RELATED_PROBLEM', 5, 'InnoDB 锁机制：行锁、间隙锁、临键锁', 'MVCC 和锁是互补的：MVCC 负责快照读的并发，锁负责当前读的互斥。', '{"problemId": 34}');


-- ============================================================
-- 题目 34: InnoDB 锁机制：行锁、间隙锁、临键锁 (solution_id=35)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(35, 1, '三种行级锁及其关系', 'Record Lock（记录锁）：锁住单个索引记录。Gap Lock（间隙锁）：锁住索引记录之间的间隙（防止插入），开区间。Next-Key Lock（临键锁）：Record Lock + Gap Lock，前开后闭区间，InnoDB RR 级别的默认行锁。Next-Key Lock = 当前记录前的 Gap Lock + 当前记录的 Record Lock。', 'P0'),
(35, 2, 'Next-Key Lock 解决幻读的原理', '当使用当前读（SELECT...FOR UPDATE）时，InnoDB 对扫描到的索引记录加 Next-Key Lock，既锁住已有记录，又锁住它们之间的间隙。其他事务无法在查询范围内 insert 新数据，从而避免了幻读。如 WHERE id > 10 AND id < 20：锁住 (10, 15] + (15, 20) 间隙，[10,20) 范围内的插入都被阻止。', 'P0'),
(35, 3, '加锁规则（两条基础原则+两条优化）', '原则 1：加锁的基本单位是 Next-Key Lock（前开后闭）。原则 2：查找过程中访问到的对象才加锁。优化 1：等值查询唯一索引命中时，Next-Key Lock 退化为 Record Lock。优化 2：等值查询向右遍历且最后一个值不满足时，Next-Key Lock 退化为 Gap Lock。', 'P1'),
(35, 4, '意向锁（Intention Lock）', '表级锁：IS（意向共享锁）和 IX（意向排他锁）。在加行锁之前，先加对应的意向锁（表级）。意向锁之间不互斥（IS 和 IX 可以共存），意向锁只与表级锁互斥（如 LOCK TABLES）。作用是：加表锁时不需要逐行检查行锁，只需检查意向锁。', 'P1'),
(35, 5, '死锁与自动检测', 'InnoDB 有死锁检测机制（innodb_deadlock_detect），通过等待图（wait-for graph）检测死锁环。检测到死锁后回滚持有最少行锁的事务（事务回滚代价最小）。SHOW ENGINE INNODB STATUS 可查看最近一次死锁的详细信息（LATEST DETECTED DEADLOCK）。高并发下死锁检测本身也有性能开销（抢全局锁），可考虑关闭检测 + 设置 innodb_lock_wait_timeout。', 'P1'),
(35, 6, 'RC 级别下为什么没有 Gap Lock？', '目的：RC 级别不要求解决幻读，不需要 Gap Lock。结果：锁范围更小，并发度更高，但存在幻读。这是互联网公司常用 RC + binlog ROW 格式的原因之一。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(35, NULL, 1, 1, '为什么加锁的时候要锁住间隙？不锁会怎样？', 'Gap Lock 的必要性', '防止幻读', '如果不锁间隙，在 RR 级别下：事务 A 执行 SELECT * FROM t WHERE id BETWEEN 1 AND 10 FOR UPDATE，返回 5 行。事务 B 随后 INSERT INTO t VALUES (3, xxx) 并提交。事务 A 再次执行同样的 SELECT FOR UPDATE，返回 6 行——这就是当前读的幻读。Gap Lock 阻止了事务 B 在 [1,10] 间隙插入，解决了这个问题。', 'medium'),
(35, NULL, 1, 2, '如果 where 条件没有索引，加什么锁？', '无索引的加锁', '全表扫描 → 锁所有行', '如果没有可用索引，InnoDB 通过全表扫描查找，主键索引的每条记录都被扫描到，因此每条记录都加 Next-Key Lock（相当于锁全表）。虽然 InnoDB 在 Server 层过滤后释放不满足条件的锁，但在扫描过程中这些锁会短暂存在。这是"更新未走索引"导致大面积锁等待的常见原因。解决方案：给 where 条件加索引。', 'medium'),
(35, NULL, 1, 3, 'Insert 和 Update/Delete 的加锁过程有什么不同？', 'Insert 的特殊性', 'Insert 不加 Gap Lock', 'Insert 操作不加 Gap Lock（它要插入的那个间隙如果被 Gap Lock 锁住，Insert 就等待）。Insert 在插入成功后对插入的行加 Record Lock 并持有到事务提交。Update/Delete 在扫描到匹配行时直接加 Next-Key Lock。特别的：Insert 可能触发"插入意向锁"（Insert Intention Lock），它是一种特殊的 Gap Lock（标记"我想在这里插入"），Insert Intention Lock 之间不互斥（允许多个事务在同一间隙的不同位置插入）。', 'hard'),
(35, NULL, 1, 4, '如何分析和解决死锁？', '死锁排查', 'SHOW ENGINE INNODB STATUS + 日志', '1. SHOW ENGINE INNODB STATUS（LATEST DETECTED DEADLOCK 部分）查看死锁详情：涉及的事务、持有的锁、等待的锁。2. 开启 innodb_print_all_deadlocks 将死锁信息输出到 MySQL 错误日志。3. 分析死锁日志中的锁等待链，找到导致死锁的 SQL。4. 常见解决方案：固定加锁顺序、减少事务范围、加索引避免锁升级、使用 RC 隔离级别（无 Gap Lock 减少死锁）。5. 应用层做重试机制（死锁回滚后重新执行业务逻辑）。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(35, 'RELATED_PROBLEM', 1, 'MySQL 事务隔离级别与并发问题', 'RR 级别的幻读解决方案就是 Next-Key Lock，锁机制与隔离级别密不可分。', '{"problemId": 32}'),
(35, 'RELATED_PROBLEM', 2, 'MVCC 多版本并发控制原理', 'MVCC 处理快照读并发，锁处理当前读互斥。两者互补构成了 InnoDB 的完整并发控制体系。', '{"problemId": 33}'),
(35, 'JDK_SOURCE', 3, 'InnoDB 锁系统的源码结构', 'lock0lock.h/cc 是 InnoDB 锁系统的核心实现。lock_rec_lock() 决定对某条记录加什么锁（LOCK_X/LOCK_S/LOCK_REC_NOT_GAP/LOCK_GAP），lock_rec_has_to_wait() 判断是否需要等待。', '{"classPath": "MySQL:storage/innobase/lock/lock0lock.h"}'),
(35, 'RELATED_CONCEPT', 4, '乐观锁与悲观锁', '悲观锁（Pessimistic Lock）：先锁再操作（SELECT FOR UPDATE）。乐观锁（Optimistic Lock）：先操作，提交时检查版本号/时间戳是否变更（CAS 思想）。MySQL 的 InnoDB 锁是悲观锁，应用层的 version 字段更新是乐观锁。', '{"concept": "Optimistic-vs-Pessimistic-Lock"}'),
(35, 'REAL_WORLD', 5, '分布式锁 vs InnoDB 行锁', 'MySQL 行锁只保护单库单表行级互斥，分布式场景需要 Redis/ZooKeeper 分布式锁。Seata AT 模式用全局锁（seata 表 + InnoDB 行锁）实现分布式事务的写隔离。', '{"scenario": "DistributedLock"}');


-- ============================================================
-- 题目 35: MySQL 日志系统：redolog、undolog、binlog (solution_id=36)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(36, 1, '三种日志的分工', 'redo log（重做日志）：InnoDB 层，物理日志，记录"数据页的修改"，保证 crash-safe（崩溃恢复）。undo log（回滚日志）：InnoDB 层，逻辑日志，记录"修改前的数据"，用于事务回滚和 MVCC。binlog（归档日志）：Server 层，逻辑日志，记录"SQL 语句的原始逻辑"，用于主从复制和基于时间点的恢复。', 'P0'),
(36, 2, 'redo log 的 WAL 机制与两阶段提交', 'WAL（Write-Ahead Log）：先写日志再写磁盘，保证持久性。redo log 循环写（固定大小，写满触发 checkpoint）。两阶段提交（2PC）：prepare 阶段写 redo log（置为 prepare 状态）→ commit 阶段写 binlog → 再写 redo log commit 标记。这是保证 redo log 和 binlog 一致性的关键机制。', 'P0'),
(36, 3, 'redo log 的物理结构：LSN 与 checkpoint', 'LSN（Log Sequence Number）：redo log 的字节偏移量，单调递增。checkpoint：已刷盘的最新 LSN，checkpoint 之前的 redo log 可被覆盖。崩溃恢复时，从 checkpoint 开始应用 redo log 到最新的 LSN。ib_logfile0 和 ib_logfile1 轮流写，大小由 innodb_log_file_size 配置。', 'P1'),
(36, 4, 'binlog 的三种格式', 'STATEMENT（语句级）：记录 SQL 语句本身，日志小，但不确定函数（NOW()/UUID()）可能导致主从不一致。ROW（行级，默认推荐）：记录每行数据的变更，日志大但精确，保证主从一致。MIXED（混合）：默认 STATEMENT，不确定时用 ROW。binlog 文件可通过 mysqlbinlog 工具解析为可读的 SQL。', 'P1'),
(36, 5, 'undo log 的生命周期', 'undo log 在事务开始时就写入（INSERT 的 undo 在事务提交后立即清理，UPDATE 的 undo 要等 purge 线程清理）。undo log 不直接持久化——它通过 redo log 保证持久性（undo log 也是数据页，修改它会产生 redo log）。所以崩溃恢复时：先通过 redo log 恢复所有数据页（包括 undo 页），再通过 undo log 回滚未提交的事务。', 'P1'),
(36, 6, '为什么需要两阶段提交？', '假设先写 redo log 再写 binlog：写完 redo log 后崩溃，binlog 没写 → 主库 redo log 恢复了修改，但从库 binlog 没这条记录 → 主从数据不一致。反过来先写 binlog：写 binlog 成功后崩溃，redo log 没写 → 从库有 binlog 回放了，主库没恢复 → 同样不一致。两阶段提交通过事务协调保证 redo log 和 binlog 同时成功或同时失败。', 'P1');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(36, NULL, 1, 1, 'redo log 和 binlog 的区别是什么？（高频面试题）', '两者的定位', '层、记录方式、用途不同', '1. 所属层：redo log 是 InnoDB 引擎层的，binlog 是 MySQL Server 层的（所有引擎都有）。2. 记录方式：redo log 是物理日志（记录数据页的修改），binlog 是逻辑日志（记录 SQL 原始逻辑或行变更）。3. 写入方式：redo log 循环写（固定大小），binlog 追加写（无限增长）。4. 用途：redo log 用于崩溃恢复（crash-safe），binlog 用于主从复制和 PITR（基于时间点恢复）。5. 写入时机：redo log 在事务执行过程中持续写，binlog 在事务提交时一次性写。', 'easy'),
(36, NULL, 1, 2, 'binlog 刷盘策略怎么配置？', 'binlog 持久化', 'sync_binlog 参数', 'sync_binlog=0：每次提交只写到文件系统缓存（不 fsync），由 OS 决定何时刷盘。性能最高，但崩溃可能丢日志。sync_binlog=1：每次提交都 fsync（默认推荐）。安全但性能有影响。sync_binlog=N：每 N 次提交 fsync 一次。双一配置（innodb_flush_log_at_trx_commit=1 + sync_binlog=1）是最安全的配置（金融级），代价是每次事务提交有两次 fsync。', 'medium'),
(36, NULL, 1, 3, 'redo log 满了怎么办？', 'redo log 的容量问题', 'checkpoint 和日志阻塞', 'redo log 是循环写的固定大小文件。当所有 redo log 文件都写满时（没有空闲空间），InnoDB 必须推进 checkpoint——将 LSN 最老的脏页刷盘，释放 redo log 空间。如果 checkpoint 推进慢（脏页多），所有写操作会阻塞等待。这就是"redo log 的组提交压力"。解决方案：增大 innodb_log_file_size（如 512M→2G），或提高刷盘效率（innodb_io_capacity）。', 'medium'),
(36, NULL, 1, 4, 'undo log 是如何保证 rollback 的？', 'undo log 的回滚', '存储逆向操作', 'undo log 记录的是数据的"逆向操作"：INSERT → 记录 DELETE（回滚时删掉插入的行）；DELETE → 记录 INSERT（回滚时插回被删的行）；UPDATE → 记录旧值（回滚时恢复旧值）。undo log 本身也是通过 redo log 保证持久性的。注意：undo log 是"逻辑"日志而非物理日志——它记录的是逆操作 SQL 而非数据页的变化。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(36, 'RELATED_PROBLEM', 1, 'MVCC 多版本并发控制原理', 'undo log 是 MVCC 多版本链的物理载体，undo log 中的旧版本通过 DB_ROLL_PTR 串联。', '{"problemId": 33}'),
(36, 'RELATED_PROBLEM', 2, '主从复制原理与读写分离', 'binlog 是主从复制的数据源，三种格式（STATEMENT/ROW/MIXED）直接影响主从一致性和复制延迟。', '{"problemId": 39}'),
(36, 'JDK_SOURCE', 3, 'InnoDB 的 redo log 管理源码', 'log0log.h/cc 管理 redo log buffer 和刷盘。log_write_up_to 函数将 redo log 写入磁盘，mtr（mini-transaction）确保原子性。', '{"classPath": "MySQL:storage/innobase/log/log0log.h"}'),
(36, 'RELATED_CONCEPT', 4, 'WAL（Write-Ahead Logging）', 'WAL 是数据库领域的通用技术：PostgreSQL 的 WAL、RocksDB 的 WAL、etcd 的 WAL 都是类似思想。先写日志保证持久性，延迟写数据页提高性能。', '{"concept": "Write-Ahead-Logging"}'),
(36, 'REAL_WORLD', 5, '使用 mysqlbinlog 恢复误删数据', 'mysqlbinlog --start-datetime --stop-datetime binlog.000001 | mysql -u root。通过 binlog 定位误操作时间点，提取并回放误操作之前的 binlog，恢复数据。也可用 -d database 过滤指定库。', '{"scenario": "Binlog-Recovery"}');


-- ============================================================
-- 题目 36: SQL 优化实战技巧 (solution_id=37)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(37, 1, 'EXPLAIN 解读：从 type 到 Extra', 'type（访问类型，优劣顺序）：system > const > eq_ref > ref > range > index > ALL（全表扫描）。key：实际使用的索引。rows：估计扫描行数（越小越好）。Extra：Using index（覆盖索引，好）、Using filesort（需额外排序，差）、Using temporary（临时表，差）、Using where（Server 层过滤）。', 'P0'),
(37, 2, '索引优化的五大原则', '1. 最左前缀原则（联合索引列顺序很重要）。2. 覆盖索引（避免回表）。3. 避免索引失效（函数/计算/类型转换/OR/!=/IS NULL/前导模糊）。4. 选择区分度高的列（Cardinality 高）。5. 联合索引列数不宜过多（3-5 列，索引大小和更新开销平衡）。', 'P0'),
(37, 3, '导致索引失效的典型场景', '1. WHERE 条件中对索引列用函数/表达式（WHERE YEAR(create_time)=2026）。2. 隐式类型转换（WHERE phone=13800138000，phone 是 varchar）。3. LIKE ''%xxx''（前导模糊，后导模糊 LIKE ''xxx%'' 走索引）。4. OR 条件中有一个列无索引。5. != 或 <> 或 NOT IN（某些情况）。6. IS NULL / IS NOT NULL（某些情况）。7. 联合索引不满足最左前缀。', 'P0'),
(37, 4, '慢查询的常见原因与优化', '1. 未建索引或索引失效 → EXPLAIN 分析。2. 返回数据量过大 → LIMIT 分页优化（延迟关联/子查询先取 ID）。3. JOIN 过多 → 反范式化/宽表/ES。4. 锁等待 → 减少事务范围、优化加锁顺序。5. 大事务 → 拆分小事务提交。6. 硬件瓶颈 → 升级 SSD/内存/CPU。', 'P1'),
(37, 5, '大分页优化方案', 'SELECT * FROM t ORDER BY id LIMIT 1000000, 10 这种深分页扫描 100 万行。优化：1. 子查询定位 ID → SELECT * FROM t WHERE id >= (SELECT id FROM t ORDER BY id LIMIT 1000000, 1) LIMIT 10。2. 延迟关联 → SELECT * FROM t INNER JOIN (SELECT id FROM t LIMIT 1000000, 10) tmp USING(id)。3. 游标分页 → 记录上次最大 ID，WHERE id > last_id LIMIT 10（但不可跳页）。', 'P1'),
(37, 6, 'JOIN 优化', '1. 小表驱动大表（驱动表的 rows 越小越好）。2. 被驱动表的 JOIN 列必须有索引。3. 避免 SELECT * 减少回表。4. 超过 3 个表 JOIN 考虑拆分或冗余。5. LEFT JOIN 时把条件放 ON 子句而非 WHERE（避免逻辑差异）。6. 使用 STRAIGHT_JOIN 固定驱动表顺序（优化器可能选错）。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(37, NULL, 1, 1, 'count(*) 和 count(1)、count(列名) 有什么区别？哪个快？', 'COUNT 优化', 'InnoDB 的 COUNT 实现', 'count(*)：统计所有行（含 NULL 行），InnoDB 选最小的索引扫描（通常是二级索引，因为更小）。count(1)：同 count(*)，优化器会优化为 count(*)。count(列名)：统计该列非 NULL 的行数，如果列有索引则用索引。性能：count(*) ≈ count(1) > count(无索引列)。注意：MyISAM 的 count(*) 是 O(1)（存了总行数），InnoDB 是 O(n)（需要扫描）。大表频繁 count 可用额外的计数器表或 Redis。', 'medium'),
(37, NULL, 1, 2, 'order by 为什么会产生 filesort？怎么优化？', '排序优化', '索引排序 vs 文件排序', 'filesort 产生原因：排序列没有可用索引（或排序顺序与索引不一致、多表 JOIN、排序+范围查询导致索引不能同时满足排序和查找）。优化：1. 建立合适的联合索引让索引自动排序（WHERE a=? ORDER BY b → 索引(a,b)）。2. 增大 sort_buffer_size。3. LIMIT 分页减少排序数据量。4. 利用覆盖索引避免回表后再排序。', 'medium'),
(37, NULL, 1, 3, 'MySQL 如何优化 IN 查询？', 'IN 查询的坑', '大量 IN 值的优化', '问题：IN 的值太多（如几千个 ID），优化器可能选择全表扫描（觉得走索引+回表代价更大）。优化：1. 控制 IN 列表元素个数（< 1000）。2. 改用 EXISTS 或 INNER JOIN 替代。3. 分批查询。4. MySQL 8.0 的 eq_range_index_dive_limit 自动调整 IN 的评估策略。5. 确保 IN 列表列有索引。', 'medium'),
(37, NULL, 1, 4, 'EXPLAIN 中 type=index 和 type=ALL 有什么区别？', 'EXPLAIN type 详解', 'index 是全索引扫描', 'type=ALL：全表扫描，扫聚簇索引的所有数据页。type=index：全索引扫描，扫整个二级索引（索引通常比表小，且覆盖索引不需要回表时效率高于 ALL）。例如：SELECT indexed_col FROM t（只用索引范围即可拿到所有结果），就是 index。虽然都是"全扫"，index 比 ALL 快（索引体积小、覆盖索引无需回表）。', 'easy');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(37, 'RELATED_PROBLEM', 1, 'MySQL InnoDB 索引原理', 'SQL 优化的核心是索引优化，理解 B+ 树、聚簇索引、覆盖索引是做好优化的前提。', '{"problemId": 31}'),
(37, 'RELATED_PROBLEM', 2, 'MySQL 慢查询分析与优化流程', '慢查询分析是 SQL 优化的实践入口，两者结合构成完整的 SQL 性能优化体系。', '{"problemId": 40}'),
(37, 'REAL_WORLD', 3, 'pt-query-digest：慢查询分析工具', 'Percona Toolkit 的 pt-query-digest 是慢查询日志分析利器，能聚合相似查询、统计执行时间/次数、给出优化建议。', '{"scenario": "pt-query-digest"}'),
(37, 'JDK_SOURCE', 4, 'MySQL 优化器的代价模型', 'MySQL 优化器基于 CBO（Cost-Based Optimization），估算各执行计划的 IO 和 CPU 代价，选择代价最小的。统计信息（InnoDB 的持久化统计信息）直接影响优化器的决策。', '{"classPath": "MySQL:sql/sql_optimizer.cc"}'),
(37, 'RELATED_CONCEPT', 5, 'NoSQL 与反范式化', '当单表 SQL 优化到达瓶颈时，考虑垂直拆分、冗余字段（反范式化）、或引入 Redis/ES 等 NoSQL。这是从 SQL 优化到架构优化的演进路径。', '{"concept": "Denormalization"}');


-- ============================================================
-- 题目 37: 分库分表方案设计 (solution_id=38)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(38, 1, '垂直拆分 vs 水平拆分', '垂直分库：按业务将不同表分到不同库（用户库、订单库、商品库），降低库间耦合。垂直分表：按列拆分（高频字段放主表，低频/大字段放扩展表），减少单行大小提高缓存命中率。水平分库分表（sharding）：按行拆分（如 user_id % 64），将数据分布到多个库/表，突破单库单表容量和性能瓶颈。', 'P0'),
(38, 2, '四种分片算法', '1. 取模/哈希：key % N，简单，但扩容时数据迁移量大（N 变了 map 全变）。2. 一致性哈希：环状分布，扩容时仅迁移部分数据（1/N）。3. 范围分片：按 ID 范围分段，扩容简单但可能热点（最新数据集中一个分片）。4. 自定义路由表：维护 key→分片 的映射表，灵活但需额外维护。', 'P0'),
(38, 3, '分片键（Sharding Key）的选择', '选择原则：1. 区分度高（避免数据倾斜）。2. 查询大多能带上分片键（避免全分片扫描）。3. 尽量避免跨分片事务和 JOIN。常见做法：用户 ID、订单 ID（雪花算法中嵌入用户维度保证亲和性）。', 'P1'),
(38, 4, '分库分表后的核心挑战', '1. 全局唯一 ID：雪花算法（Snowflake）、美团 Leaf、数据库号段模式。2. 跨分片查询：使用 ES/数据仓库做聚合查询。3. 跨分片事务：Seata AT/TCC、基于 MQ 的最终一致性。4. 数据迁移与扩容：双写 + 历史数据迁移 + 灰度切换。5. 分布式 JOIN 和子查询受限。', 'P0'),
(38, 5, 'ShardingSphere 的架构', 'ShardingSphere-JDBC：JDBC 层拦截 SQL，轻量级客户端分片（无代理）。ShardingSphere-Proxy：独立的数据库代理中间件（类似 MyCat）。核心组件：SQL 解析 → 路由 → 改写 → 执行 → 归并。支持分片、读写分离、数据脱敏、分布式治理。', 'P1'),
(38, 6, '数据迁移方案', '方案一（停机迁移）：停服 → 导出 → 导入分片集群 → 校验 → 上线。方案二（双写不丢数据）：业务双写新旧库 → 历史数据离线迁移 → 校验一致后切读流量 → 下线旧库。方案三（基于 binlog）：监听 binlog 增量同步（Canal/DTS）→ 全量迁移 + 增量追平 → 数据校验 → 流量切换。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(38, NULL, 1, 1, '分库分表后如何生成全局唯一 ID？', '分布式 ID 方案', '雪花算法 + 号段模式', '方案：1. 雪花算法（Snowflake）：64 位 = 1 位符号 + 41 位时间戳 + 10 位机器 ID + 12 位序列号。优点：本地生成、趋势递增、性能高。缺点：依赖时钟回拨（可禁用 NTP 或用美团 Leaf 的时钟回拨处理）。2. 数据库号段模式（美团 Leaf）：从 DB 批量获取号段（如一次取 1000 个 ID），应用内存中分配，用完再取。号段用完后再取，DB 压力小。3. Redis 自增：单点瓶颈。4. UUID：无序导致页分裂。', 'medium'),
(38, NULL, 1, 2, '分库分表后跨分片查询怎么办？', '跨分片解决方案', '避免或使用中间件', '1. 设计阶段尽量让查询带分片键（如根据 user_id 分片，查询总带 user_id）。2. 不可避免的跨分片查询：使用 ShardingSphere 的归并引擎（内存聚合/排序），但数据量大时内存压力大。3. 建立 ES/Solr 做全局索引（通过 binlog 同步到 ES）。4. 非实时查询走离线数仓（Hive/ClickHouse）。5. 业务层面改造（如订单表按 user_id 分片 + 按 merchant_id 冗余一份 → 双写）。', 'hard'),
(38, NULL, 1, 3, '什么时候该分库分表？数据量多大才需要？', '分库分表的时机', '不要过度设计', '判断指标：1. 单表数据量超过 2000 万行（B+ 树 3 层边界，性能开始下降）。2. 单库磁盘容量接近上限。3. 单库 QPS 接近 MySQL 瓶颈（通常 2000-5000 QPS，取决于硬件和 SQL）。4. 数据量增速快且业务持续增长。结论：2000 万行是常见参考值但不是绝对标准（SSD + 好 SQL 可以到 5000 万+）。先做 SQL 优化、索引优化、读写分离，这些都不够了再分库分表。', 'medium'),
(38, NULL, 1, 4, '分库分表后数据迁移，怎么保证不丢数据？', '数据迁移的可靠性', '双写 + 灰度切换', '方案（零停机迁移）：1. 双写阶段：旧库和新分片同时写入（同步双写或异步 MQ 双写），保证新数据两处都有。2. 历史数据迁移：离线任务将历史数据按分片规则写入新库。3. 数据校验：对比新旧库每条记录（按主键逐行校验 MD5 或关键字段）。4. 灰度切读：先切 1% 读流量到新库验证，逐步放大到 100%。5. 旧库下线：观察一段时间（如一周）确认无误后停止双写旧库。全流程需要自动化脚本和监控告警支撑。', 'hard');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(38, 'REAL_WORLD', 1, '美团 Leaf：分布式 ID 生成服务', '美团开源的两段式 ID 生成方案：号段模式（Segment）和雪花模式（Snowflake）。解决了时钟回拨、号段预加载、双 buffer 优化等问题。', '{"scenario": "Meituan-Leaf"}'),
(38, 'REAL_WORLD', 2, 'ShardingSphere 实战', 'Apache ShardingSphere 是目前最主流的 Java 分库分表中间件。它的分片策略、读写分离、数据脱敏、分布式治理等功能覆盖了分库分表的大部分需求。', '{"scenario": "ShardingSphere"}'),
(38, 'RELATED_CONCEPT', 3, 'NewSQL（TiDB/CockroachDB）', 'NewSQL 数据库（如 TiDB）天然支持分布式，无需业务层分库分表。底层用 Raft 做数据副本和自动分裂（Region/Split），业务看到的是一个逻辑大表。这是分库分表的高级解决方案。', '{"concept": "NewSQL"}'),
(38, 'RELATED_PROBLEM', 4, 'MySQL 主从复制原理与读写分离', '分库分表常与读写分离配合使用：主库承担写入，从库承担读 + BI 查询。ShardingSphere 支持分片 + 读写分离一体化配置。', '{"problemId": 39}'),
(38, 'RELATED_CONCEPT', 5, 'Canal 基于 binlog 的增量同步', '阿里 Canal 监听 MySQL binlog 将数据变更推送到下游（ES/Kafka/Redis/其他 DB），常用于分库分表后的跨数据源同步和缓存更新。', '{"concept": "Canal"}');


-- ============================================================
-- 题目 38: InnoDB 架构：Buffer Pool 与 Change Buffer (solution_id=39)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(39, 1, 'Buffer Pool：InnoDB 最重要的内存结构', '缓存数据页和索引页的内存区域，占 InnoDB 内存的 70-80%（innodb_buffer_pool_size）。命中率应 > 99%（通过 SHOW ENGINE INNODB STATUS 查看）。使用 LRU 变种算法管理页淘汰：新读入的页不是放头部而是放 midpoint（默认 LRU 链表的 5/8 位置），防止一次全表扫描冲掉整个热缓存。', 'P0'),
(39, 2, 'Buffer Pool 的 LRU 变种算法', '传统 LRU：新页放头部 → 全表扫描会把热数据全挤出去（缓冲池污染）。InnoDB 改进：1. 新读入页放 midpoit（5/8 位置，由 innodb_old_blocks_pct 控制）。2. 在 old 区停留时间 > innodb_old_blocks_time（默认 1000ms）的页才能移到 young 区。3. 全表扫描的页在 old 区短暂停留后很快被淘汰，不会污染 young 区。', 'P1'),
(39, 3, 'Change Buffer（写缓冲）', '当更新的二级索引页不在 Buffer Pool 中时，不立即读入页修改，而是将修改操作暂存在 Change Buffer 中。等该页被读入 Buffer Pool 时再合并（merge）。适用于写多读少场景（如账单流水表二级索引更新），大幅减少磁盘随机读。但若该页很快被读，则无优化效果（反而多了一次 merge 开销）。', 'P0'),
(39, 4, '脏页刷盘机制', '脏页（Dirty Page）：Buffer Pool 中被修改但未写入磁盘的页。刷盘时机：1. redo log 满时（需要推进 checkpoint）。2. Buffer Pool 满需要淘汰页时（淘汰的若是脏页需先刷盘）。3. 后台 Master Thread 周期性刷盘（innodb_io_capacity 控制刷盘速度）。4. 慢速关闭 MySQL。5. 自适应刷盘（Adaptive Flushing）根据 redo log 生成速度动态调整。', 'P1'),
(39, 5, 'Adaptive Hash Index（自适应哈希索引）', 'InnoDB 自动观察 B+ 树索引的查询模式，对热点数据页中的记录自动构建哈希索引。加速等值查询（B+ 树 O(log n) → Hash O(1)）。但哈希索引有如下限制：只支持等值查询、占用额外内存、对某些负载反而降低性能（如范围查询为主的场景）。可通过 innodb_adaptive_hash_index 开关控制。', 'P1'),
(39, 6, 'Doublewrite Buffer（双写缓冲）', '解决"页部分写"（partial page write）问题：InnoDB 页是 16KB，OS 写入 4KB 页时，如果中间崩溃可能写了半页 → 数据页损坏。双写缓冲：先将脏页写入 doublewrite buffer（连续的 1MB 区域），再写到真实数据文件。崩溃恢复时：若数据页损坏，从 doublewrite buffer 的副本恢复。保证数据页的完整性。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(39, NULL, 1, 1, 'Buffer Pool 设多大合适？设太大有什么问题？', 'Buffer Pool 的容量规划', '物理内存的 50-80%', '建议：专用 DB 服务器设物理内存的 70-80%（留内存给 OS + 连接 + 排序缓冲区）。设太大的问题：1. 内存竞争（OS 缺内存时会 swap，性能骤降）。2. Buffer Pool 管理 overhead（LRU 链表、Mutex 竞争）。3. 崩溃恢复时间长（需要扫描的 buffer pool 大）。一般建议 8G-64G 之间，再大需要考虑 Buffer Pool 多实例（innodb_buffer_pool_instances）减少竞争。', 'medium'),
(39, NULL, 1, 2, 'Change Buffer 在什么场景下反而会降低性能？', 'Change Buffer 的坑', '读密集型场景不适用', 'Change Buffer 适用于"写后不立即读"的场景（如秒杀订单流水表）。不适用场景：1. 写后立即读（刚 update 完就 select 这行）→ merge 的开销 + 原本就要读的开销，反而更慢。2. 唯一索引（需要检查唯一性，必须读入页）。3. 二级索引更新非常频繁且之后立刻被读的场景。判断标准：看 SHOW ENGINE INNODB STATUS 中 Change Buffer 的 usage 和 merge 比例，如果 merge 很多说明效果不好。', 'medium'),
(39, NULL, 1, 3, '什么是"预热"Buffer Pool？怎么做？', 'Buffer Pool 预热', 'MySQL 重启后立即可用的优化', 'MySQL 重启后 Buffer Pool 是空的，所有查询都要从磁盘读（性能骤降）。预热方案：1. MySQL 5.6+：关闭时 dump buffer pool 页号到文件（innodb_buffer_pool_dump_at_shutdown=ON），启动时加载（innodb_buffer_pool_load_at_startup=ON）。2. 手动预热：用 pt-warmup 或自定义脚本将高频 SQL 跑一遍。3. 应用层：启动后逐步放开流量（小流量 → Buffer Pool 热起来 → 大流量）。', 'medium'),
(39, NULL, 1, 4, 'InnoDB 如何保证 Buffer Pool 中的脏页不丢失？', 'Buffer Pool 的持久性保证', 'redo log 的 WAL', 'Buffer Pool 是内存，断电即失。脏页通过 redo log 保证持久性：1. 修改数据页前先写 redo log（WAL）。2. redo log 根据 innodb_flush_log_at_trx_commit 配置决定刷盘策略（=1 每次提交刷盘，最安全）。3. 崩溃恢复时，通过 redo log 重做已提交事务的修改，恢复 Buffer Pool 中丢失的脏页。所以即使脏页未刷到数据文件，只要 redo log 已刷盘，数据就不会丢失。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(39, 'RELATED_PROBLEM', 1, 'MySQL 日志系统：redolog、undolog、binlog', 'redo log 是 Buffer Pool 持久性的保障，也是脏页刷盘的协调者。两者的配合是 InnoDB 核心架构。', '{"problemId": 35}'),
(39, 'JDK_SOURCE', 2, 'InnoDB buf0buf.h：Buffer Pool 核心数据结构', 'buf_pool_t 结构体包含 LRU 链表、Free 链表、Flush 链表、Mutex 锁、Chunk 内存块等。Buf0lru.cc 实现了 LRU 淘汰算法。', '{"classPath": "MySQL:storage/innobase/include/buf0buf.h"}'),
(39, 'RELATED_CONCEPT', 3, '操作系统 Page Cache vs Buffer Pool', 'MySQL 绕过 OS 的 Page Cache，使用 O_DIRECT 方式读写磁盘（双层缓存浪费内存）。但 redo log 和 binlog 仍经过 OS Page Cache（通过 fsync 强制刷盘）。', '{"concept": "O_DIRECT"}'),
(39, 'REAL_WORLD', 4, '大表 DDL 与 Buffer Pool 的冲突', 'MySQL 5.6 之前 ALTER TABLE 会重建表，期间大量 IO 可能冲掉 Buffer Pool 中的热数据。MySQL 5.6+ 的 Online DDL 和 pt-online-schema-change 缓解了这个问题。8.0 的 INSTANT DDL 完全避免了表重建。', '{"scenario": "OnlineDDL"}'),
(39, 'RELATED_PROBLEM', 5, 'MySQL InnoDB 索引原理', 'Buffer Pool 缓存的正是索引页和数据页。理解 B+ 树的页结构才能理解 Buffer Pool 缓存的内容。', '{"problemId": 31}');


-- ============================================================
-- 题目 39: 主从复制原理与读写分离 (solution_id=40)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(40, 1, '三大线程 + 两个日志', 'Master：Binlog Dump Thread 将 binlog 发送给 Slave。Slave：I/O Thread 接收 binlog 写入 relay log；SQL Thread 从 relay log 读取并回放。组件：binlog（Master 端）+ relay log（Slave 端，格式与 binlog 相同）。', 'P0'),
(40, 2, '三种复制模式', '异步复制（默认）：Master 提交事务后立即返回，不等待 Slave 确认。性能最好但可能丢数据。半同步（Semi-Sync，5.5+）：Master 提交后等待至少一个 Slave 收到 binlog 并写入 relay log 后才返回。平衡了性能和可靠性。全同步（Group Replication，5.7+）：所有节点都确认后才提交（Paxos/Raft 协议），强一致性。', 'P0'),
(40, 3, '主从延迟的原因与解决方案', '延迟原因：1. Slave 单线程回放（5.6 前）。2. Master 并发高、Slave 跟不上。3. 大事务（binlog 在事务提交才写，回放时间长）。4. Slave 硬件不如 Master。解决：1. MySQL 5.7 并行复制（LOGICAL_CLOCK / WRITESET）。2. 大事务拆小。3. 读写分离在应用层做容忍度处理（刚写的读 Master）。', 'P1'),
(40, 4, 'MySQL 5.7 并行复制', '基于组提交（Group Commit）的并行复制：同一组提交（prepare 阶段相同）的事务在 Slave 端可并行回放，因为它们之间无锁冲突。基于 WRITESET 的并行复制（8.0 增强）：根据事务修改行的主键/唯一键计算依赖关系，冲突更精确，并行度更高。', 'P1'),
(40, 5, 'GTID（全局事务标识）', '传统复制依赖 binlog 文件名 + 位置定位，切换 Master 时需要手动计算偏移量。GTID 为每个事务分配全局唯一 ID（server_uuid:transaction_id），Slave 自动根据 GTID 定位。简化了故障切换和主从切换流程。MySQL 5.6+ 引入，8.0 推荐使用。', 'P1'),
(40, 6, '读写分离的实现层面', '1. 客户端层：应用代码中手动区分数据源（如 ShardingSphere-JDBC 的读写分离规则）。2. 中间件层：ShardingSphere-Proxy、MyCat、ProxySQL。3. DNS/VIP 层：主从切换时漂移 VIP。4. 数据库驱动层：MySQL Connector/J 的 ReplicationDriver 支持多数据源配置。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(40, NULL, 1, 1, '主从延迟导致"写后立即读"读不到怎么办？', '读写分离的核心痛点', '强制走主库', '解决方案：1. 刚写入的关键数据（如刚创建的订单），后续查询强制走主库（通过 ThreadLocal 标记）。2. 延迟容忍法：前端显示"订单处理中，请稍候"（用 loading 态）。3. 延迟等待法：读从库如果发现数据不存在（如订单号查不到），等 50ms 再查一次。4. ShardingSphere 的 Hint 机制：HintManager.getInstance().setMasterRouteOnly() 强制走主库。5. 关键业务的读也走主库（如支付结果查询）。', 'medium'),
(40, NULL, 1, 2, 'MySQL 主从切换（Failover）如何实现？', '高可用的主从切换', 'MHA / Orchestrator', '传统方案：MHA（Master High Availability）自动检测 Master 存活，选举新 Master（最新数据的 Slave），补齐 relay log，VIP 漂移。现代方案：Orchestrator（GitHub 开源）管理拓扑 + VIP/ProxySQL 自动切流。MySQL Group Replication + MySQL Router（官方方案）：内置自动选举和读写分离，MySQL 8.0 的原生高可用方案。注意：自动切换有脑裂风险（需要额外的仲裁机制）。', 'medium'),
(40, NULL, 1, 3, '从库的 relay log 和 Master 的 binlog 是什么关系？', 'relay log 的作用', '中继日志', 'I/O Thread 从 Master 接收 binlog event 并写入 relay log（格式与 binlog 完全一致）。SQL Thread 从 relay log 读取 event 并执行。relay log 相当于 binlog 在 Slave 端的本地缓存。relay log 文件也是轮转的（max_relay_log_size），SQL Thread 执行完后 relay log 可被清理。', 'easy'),
(40, NULL, 1, 4, '一主多从 vs 双主 vs MGR 如何选型？', '复制架构选型', '根据一致性和可用性需求', '一主多从：最常见的方案，读写分离，Master 单点但有从库 failover 能力。适合大部分场景。双主（Master-Master）：两个节点都可写，但存在数据冲突风险（需业务保证不同主写不同数据范围）。风险高，不推荐。MGR（Group Replication）：多主都可写，基于 Paxos 协议保证数据一致，MySQL 8.0 推荐的高可用方案。但性能开销较大（需要共识协议）。选型：一般业务选一主多从 + 半同步；强一致性选 MGR。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(40, 'RELATED_PROBLEM', 1, 'MySQL 日志系统：redolog、undolog、binlog', 'binlog 是主从复制的基础，理解 binlog 的三种格式和刷盘策略是理解复制的前提。', '{"problemId": 35}'),
(40, 'REAL_WORLD', 2, 'Orchestrator：MySQL 复制拓扑管理', 'GitHub 开源的 MySQL 高可用和复制管理工具。自动检测 Master 故障、选举新主、拓扑调整。支持 Web UI 可视化操作。被广泛用于生产环境。', '{"scenario": "Orchestrator"}'),
(40, 'RELATED_CONCEPT', 3, 'MySQL Group Replication（MGR）', 'MySQL 5.7.17 引入的官方高可用方案，基于 Paxos 协议的组复制。单主/多主模式，自动选举、自动故障转移。8.0+ 更成熟。', '{"concept": "MySQL-Group-Replication"}'),
(40, 'REAL_WORLD', 4, 'ProxySQL：智能读写分离中间件', 'ProxySQL 是高性能 MySQL 代理，支持读写分离、查询路由、查询缓存、连接池。与 Orchestrator 配合可自动感知主从切换并调整路由规则。', '{"scenario": "ProxySQL"}'),
(40, 'RELATED_PROBLEM', 5, '分库分表方案设计', '主从复制解决"读"的扩展，分库分表解决"写+数据量"的扩展。两者常组合使用。', '{"problemId": 37}');


-- ============================================================
-- 题目 40: MySQL 慢查询分析与优化流程 (solution_id=41)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(41, 1, '慢查询日志配置', '核心参数：slow_query_log=ON（开启）、long_query_time（阈值，默认 10s，OLTP 建议 0.1s-1s）、log_queries_not_using_indexes（记录未使用索引的查询）、log_slow_admin_statements（记录 DDL 慢语句）、min_examined_row_limit（扫描行数阈值）。', 'P0'),
(41, 2, '慢查询分析工具链', 'mysqldumpslow：MySQL 自带，按执行时间/次数/锁时间等排序聚合慢日志。pt-query-digest：Percona Toolkit 核心工具，生成详细分析报告（响应时间分布、查询指纹、优化建议等），是 DBA 标配。MySQL Workbench：可视化 EXPLAIN 和分析。', 'P1'),
(41, 3, '标准化排查流程', '1. 确认：查看 QPS/慢查询数量/Dashboard 确认问题。2. 定位：从慢查询日志/pt-query-digest 找到 TOP N 问题 SQL。3. 分析：EXPLAIN 查看执行计划（type、key、rows、Extra）。4. 优化：加索引/改写 SQL/调整参数。5. 验证：压测/上线验证优化效果。6. 监控：持续监控慢查询趋势。', 'P0'),
(41, 4, 'Profile 分析：SHOW PROFILE', '用于分析单条 SQL 的各阶段耗时：Sending data（数据读取和发送到客户端的时间，通常是瓶颈）、Creating tmp table、Sorting result、locking 等。已废弃（5.7 deprecated），推荐用 Performance Schema。', 'P1'),
(41, 5, 'Performance Schema：精细化诊断', 'Performance Schema 提供详细的运行时性能数据：events_statements_summary_by_digest（按 SQL 指纹聚合的统计，支持按总耗时/平均耗时/锁时间排序）。sys schema 基于 Performance Schema 提供了更友好的视图（如 sys.statement_analysis 列出 TOP SQL）。', 'P1'),
(41, 6, '优化结果验证', '1. 对比 EXPLAIN 前后（type 从 ALL→range→ref）。2. 压测 QPS 对比（最好在从库/测试库模拟）。3. 上线后观察慢查询日志（目标 SQL 是否消失）。4. 观察系统指标（CPU/IO/锁等待变化）。5. 关注副作用（新索引的写入性能影响、磁盘空间增长）。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(41, NULL, 1, 1, '线上紧急慢查询导致数据库 CPU 100%，你怎么处理？', '应急处理', '先止血，再排查', '应急步骤：1. SHOW PROCESSLIST 或 SHOW FULL PROCESSLIST 查看当前执行中的 SQL。2. 找到长时间 Running 的 SQL，评估影响后 KILL QUERY。3. 如果没有可 kill 的单条 SQL，但整体压力大 → 快速限流（应用层降级/熔断）。4. 紧急扩容（增加从库分担读压力）。事后复盘：导出慢查询日志 → pt-query-digest 分析 → 找到问题 SQL → EXPLAIN → 加索引/优化 → 重新上线。绝不能线上直接 ALTER TABLE 加索引（会锁表）。', 'medium'),
(41, NULL, 1, 2, 'long_query_time 设多少合适？设太小会怎样？', '慢查询阈值', 'OLTP vs OLAP', 'OLTP（在线交易）：建议 0.1s-1s。用户感知延迟 > 1s 影响体验。设太小（如 0.01s）的问题：1. 慢查询日志爆炸（几乎所有查询都被记录）。2. 日志写入 IO 反而拖慢数据库。3. 分析慢日志时噪音太多难以定位真正问题。OLAP（分析型）：可设 3s-10s（大查询天然慢）。也可以先用 pt-query-digest 分析全量日志，再决定阈值。', 'easy'),
(41, NULL, 1, 3, '为什么 EXPLAIN 显示走索引了但查询还是慢？', '索引不等于快', 'EXPLAIN 的局限', '可能原因：1. type=index（全索引扫描，仍扫了大量数据）。2. Using filesort（索引有序但排序顺序与索引不匹配）。3. Using temporary（需要临时表）。4. 回表太多（覆盖索引更好）。5. rows 估算不准（实际扫描行数远大于估算）。6. 表数据量大、硬件瓶颈。解决方案：EXPLAIN FORMAT=JSON 看更详细的成本信息，结合 SHOW PROFILE 看各阶段耗时。', 'medium'),
(41, NULL, 1, 4, 'Performance Schema 开启会影响性能吗？', 'PFS 的性能开销', '有开销但可接受', '适量开销（5-10% 性能影响），远小于慢查询造成的问题。生产环境建议开启（MySQL 5.7+ 默认开启部分功能）。可以按需配置具体的 consumer（只收集需要的指标），减少开销。关键：performance_schema 的数据是内存表（不持久化），重启后清零。用于实时诊断而非历史分析。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(41, 'RELATED_PROBLEM', 1, 'SQL 优化实战技巧', '慢查询分析的目的是找到问题 SQL 并优化，两者构成了完整的 SQL 性能优化闭环。', '{"problemId": 36}'),
(41, 'REAL_WORLD', 2, 'pt-query-digest 使用指南', 'pt-query-digest slow.log --since ''2026-07-16 00:00:00'' --until ''2026-07-16 12:00:00'' --limit 10 --report-format=query_report。输出包括：Query ID、响应时间分布、EXPLAIN、优化建议。', '{"scenario": "pt-query-digest"}'),
(41, 'JDK_SOURCE', 3, 'sys schema 的 statement_analysis 视图', 'sys.statement_analysis 基于 Performance Schema 的 events_statements_summary_by_digest 表，聚合了总延迟、行锁等待时间、执行次数、全表扫描次数等指标。按总延迟降序排列。', '{"classPath": "MySQL:sys/statement_analysis"}'),
(41, 'RELATED_CONCEPT', 4, '全链路追踪（APM）定位慢 SQL', 'SkyWalking/Pinpoint 等 APM 工具可以在调用链路中精确定位到具体哪条 SQL 慢、慢在哪个阶段（连接获取/执行/结果集传输）。比单纯的慢查询日志更立体。', '{"concept": "APM-SlowSQL"}'),
(41, 'REAL_WORLD', 5, 'Amazon RDS Performance Insights', 'RDS 的性能分析功能，提供按 SQL 指纹聚合的负载分析（Average Active Sessions），可回溯 7 天。比传统慢查询分析更直观。', '{"scenario": "RDS-Performance-Insights"}');

-- Batch 4 完成
SELECT 'Batch 4: 题目 31-40 (10道题) 补全完成' AS result;
