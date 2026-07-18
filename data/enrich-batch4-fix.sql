USE interview_question_bank;

-- Fix: Re-insert data for solutions 32 (problem 31) and 33 (problem 32)

-- ============================================================
-- 题目 31: MySQL InnoDB 索引原理（B+ 树）(solution_id=32)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(32, 1, 'B+ 树的结构特点', '1. 数据只存储在叶子节点（非叶子节点只存索引 key+指针）。2. 叶子节点通过双向链表连接（支持范围查询）。3. 每个节点可存多个 key（多路搜索，扇出率可达 1000+）。4. 所有叶子节点在同一层（绝对平衡，任何数据访问的 IO 次数相同）。', 'P0'),
(32, 2, 'B+ 树 vs B 树 vs 二叉树 vs Hash', 'B+ 树优势：非叶节点不存数据，扇出率更高，树高更矮（百万数据仅 3 层）；叶子节点链表支持高效范围查询。B 树：非叶也存数据，范围查询需要中序遍历。二叉树/红黑树：树高太高（百万数据约 20 层），磁盘 IO 多。Hash：等值查询 O(1) 但无序，无法范围查询和排序。', 'P0'),
(32, 3, '聚簇索引 vs 二级索引', '聚簇索引（Clustered Index）：叶子节点存完整行数据，InnoDB 主键索引即聚簇索引。二级索引（Secondary Index）：叶子节点存主键值，查询需回表（覆盖索引除外）。InnoDB 表必须要有聚簇索引：有主键用主键，无主键用第一个唯一非空索引，都没有用隐藏 ROW_ID（6 字节）。', 'P0'),
(32, 4, '回表与覆盖索引', '回表：通过二级索引查到主键，再回聚簇索引查完整行。覆盖索引：查询列都在索引中，不需要回表（Extra 显示 Using index）。这是重要的 SQL 优化手段：尽量使用覆盖索引减少回表 IO。', 'P0'),
(32, 5, '最左前缀原则', '联合索引 (a, b, c) 会创建三个虚拟索引：a、(a, b)、(a, b, c)。查询条件从最左列开始匹配：a=? 走索引，a=? AND b=? 走索引，b=? 不走索引（断开最左）。范围查询（> < between like）后的列不走索引。这就是为什么联合索引的列顺序很重要，区分度高的列放最左边。', 'P1'),
(32, 6, '索引下推（ICP - Index Condition Pushdown）', 'MySQL 5.6+ 特性。普通查询：引擎层查出数据 → Server 层过滤。ICP：引擎层先用索引中的列过滤（即使不满足最左前缀），减少回表次数和返回到 Server 层的数据量。如联合索引 (name, age)，查询 name like ''张%'' and age=20，ICP 在引擎层就过滤 age，只回表满足条件的行。', 'P1'),
(32, 7, '为什么推荐使用自增主键？', '自增 ID 插入总是在 B+ 树最右侧追加，页分裂概率低，磁盘 IO 少。UUID/雪花 ID：无序插入导致频繁页分裂（将满页分裂为两个半页），页填充率低（约 65% vs 自增 95%+），浪费空间且影响查询性能。这也是为什么 InnoDB 推荐自增 ID。', 'P1');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(32, NULL, 1, 1, 'B+ 树一个节点能存多少条数据？如何计算？', 'B+ 树的扇出率', '页大小 / 单条索引大小', '以 InnoDB 默认页 16KB 为例。非叶节点存 key + 子节点指针。假设 bigint 主键（8 字节）+ 指针（6 字节）= 14 字节/条。扣除页头尾（约 1KB），15KB / 14 ≈ 1000+。即一个非叶节点可存 1000+ 个分支。三层 B+ 树：1000^2 个非叶节点索引 × 1000 个叶子数据 = 约 10 亿行。所以实际百万级数据通常 3 层就够。', 'medium'),
(32, NULL, 1, 2, '联合索引 (a,b,c)，查询 where b=1 and a=2 会走索引吗？', '最左前缀的细节', 'MySQL 优化器会自动调整顺序', '会。MySQL 查询优化器会分析条件，自动将 a=2 和 b=1 的顺序调整为符合联合索引的最左前缀。但 where b=1 and c=2 不走索引（因为缺少 a）。where a>1 and b=1 只有 a 走索引（范围查询后的列不走）。where a=1 order by b 走索引且避免 filesort。', 'medium'),
(32, NULL, 1, 3, '为什么 MySQL 索引用 B+ 树而不用 B 树？', 'B+ 树的设计优势', '数据位置 + 范围查询', '三个核心原因：1. B+ 树非叶不存数据，扇出率更高，树高更矮，磁盘 IO 更少。2. B+ 树叶子节点链表支持高效范围查询（order by、between、>），B 树需要中序遍历效率低。3. B+ 树所有数据都在叶子层，查询稳定性好（每次查询 IO 次数相同）。', 'easy'),
(32, NULL, 1, 4, '页分裂（Page Split）是怎么回事？如何优化？', 'B+ 树的维护代价', '页满时插入', '当一个 B+ 树页（默认 16KB）满了又要插入新数据时，需要页分裂：分配新页 → 将原页 50% 数据移到新页 → 更新父节点指针。页分裂导致磁盘 IO 翻倍、页填充率下降、树可能变高。优化：1. 自增主键（永远在最后插入，不分裂）。2. 适当设置页填充度（MERGE_THRESHOLD，默认 50%）。3. 选择合适的主键类型（int > bigint > UUID）。4. 定期 OPTIMIZE TABLE 重建表。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(32, 'RELATED_PROBLEM', 1, 'SQL 优化实战技巧', '索引是 SQL 优化的核心，理解索引结构才能理解 explain 输出和优化策略。', '{"problemId": 36}'),
(32, 'JDK_SOURCE', 2, 'InnoDB 存储引擎的 B+ 树源码参考', 'MySQL 源码中 dict0dict.h 定义了 B+ 树的节点结构。每个索引对应一棵 B+ 树（dict_index_t），根节点页号存储在数据字典中。', '{"classPath": "MySQL:storage/innobase/include/dict0dict.h"}'),
(32, 'RELATED_CONCEPT', 3, 'LSM Tree vs B+ Tree', 'LSM Tree（RocksDB/LevelDB）通过顺序写 + 后台合并优化写性能，牺牲读性能。B+ Tree 读写平衡。这是写优化 vs 读优化引擎的根本差异。', '{"concept": "LSM-Tree"}'),
(32, 'REAL_WORLD', 4, '索引选择性与 Cardinality', 'SHOW INDEX 中的 Cardinality 是索引区分度的近似值。Cardinality/总行数 越接近 1，索引区分度越好。低区分度（如性别字段）建索引意义不大。', '{"scenario": "Cardinality"}'),
(32, 'RELATED_CONCEPT', 5, '全文索引与倒排索引', 'MySQL InnoDB 5.6+ 支持全文索引（FULLTEXT），底层是倒排索引。适用于文本搜索场景，但功能弱于 Elasticsearch。', '{"concept": "Fulltext-Index"}');


-- ============================================================
-- 题目 32: MySQL 事务隔离级别与并发问题 (solution_id=33)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(33, 1, '四种隔离级别与三大并发问题', 'READ UNCOMMITTED（读未提交）：脏读/不可重复读/幻读都存在。READ COMMITTED（RC，读已提交）：脏读解决。REPEATABLE READ（RR，可重复读，InnoDB 默认）：脏读+不可重复读解决，InnoDB 用 Next-Key Lock 解决幻读。SERIALIZABLE（串行化）：全部解决。', 'P0'),
(33, 2, '脏读、不可重复读、幻读的定义与区别', '脏读：读到其他事务未提交的数据（回滚则读到脏数据）。不可重复读：同一事务两次读同一行，值不同（其他事务 update 并提交了）。幻读：同一事务两次范围查询，行数不同（其他事务 insert 并提交了）。区别：不可重复读是同一行值变了（update），幻读是行数变了（insert/delete）。', 'P0'),
(33, 3, 'InnoDB RR 级别如何解决幻读？', 'Next-Key Lock（临键锁）= Record Lock + Gap Lock。RR 级别下，普通查询使用快照读（无幻读），当前读（SELECT ... FOR UPDATE / UPDATE / DELETE）使用 Next-Key Lock 锁住查询范围和间隙，阻止其他事务插入，从而避免幻读。', 'P0'),
(33, 4, '快照读 vs 当前读', '快照读（Snapshot Read）：普通 SELECT，读 MVCC 快照（ReadView），不加锁，RR 级别下事务内多次读结果一致。当前读（Current Read）：SELECT...FOR UPDATE / UPDATE / DELETE / INSERT，读最新数据并加锁。RR 级别的幻读解决方案（Next-Key Lock）是针对当前读的；快照读天然无幻读。', 'P1'),
(33, 5, '事务隔离级别的实现方式', '读未提交：直接读最新数据，无 MVCC。读已提交 + 可重复读：通过 MVCC（ReadView 创建时机不同，RC 每次查询新建，RR 事务开始时创建）。串行化：所有读写加锁，退化到基于锁的并发控制。MVCC 是实现 RC 和 RR 的核心技术。', 'P1'),
(33, 6, 'Oracle 默认 RC vs MySQL 默认 RR', 'Oracle 默认 READ COMMITTED，MySQL InnoDB 默认 REPEATABLE READ。原因：MySQL 早期 binlog 基于 STATEMENT 格式，RC 级别可能导致主从不一致。虽然现在 binlog 默认 ROW 格式已避免此问题，但 InnoDB 默认 RR 已成为历史习惯。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(33, NULL, 1, 1, 'MySQL InnoDB 的 RR 级别真的完全解决了幻读吗？', 'RR 幻读的边界情况', '快照读无幻读，当前读有保护但仍有极限情况', '大部分场景下解决了但有限制：1. 快照读：无幻读（MVCC 保证）。2. 当前读：Next-Key Lock 阻止了大部分幻读。但有一种边界场景：事务 A 先快照读（无锁），事务 B insert 并提交，事务 A 再当前读更新刚插入的行，此时会更新到幻影行。严格说这是因为快照读没加锁导致的。所以 RR 解决了加锁查询的幻读，但不能 100% 说解决所有幻读。', 'hard'),
(33, NULL, 1, 2, '为什么互联网公司多用 RC 而不是 RR？', '隔离级别的选择', 'RC vs RR 的工程权衡', '原因：1. RC 锁粒度更小（无 Gap Lock），并发度高。2. RC 配合 binlog ROW 格式已保证主从一致。3. 互联网场景读多写少，RC 减少锁冲突。4. 许多场景用分布式锁/乐观锁替代了数据库锁。5. 死锁概率更低（RC 不使用 Next-Key Lock）。结论：RC + ROW binlog = 现代 MySQL 最佳实践。', 'medium'),
(33, NULL, 1, 3, '事务隔离级别如何设置和查看？', '基本操作', '全局 / 会话级', '查看：SELECT @@transaction_isolation（8.0）/ SELECT @@tx_isolation（5.7）。设置全局：SET GLOBAL transaction_isolation=READ-COMMITTED（重启后生效，或写配置文件）。设置会话：SET SESSION transaction_isolation=READ-COMMITTED（当前连接生效）。', 'easy'),
(33, NULL, 1, 4, 'SERIALIZABLE 和 RR+SELECT FOR UPDATE 有什么区别？', '串行化对比', '锁的范围和类型不同', 'SERIALIZABLE 下，所有普通 SELECT 自动转为 SELECT ... FOR SHARE（加共享锁），本质上是把快照读变成当前读。而 RR 下 SELECT 默认是快照读（无锁）。所以 SERIALIZABLE 是全锁方案，并发度极低，性能差。生产环境通常用乐观锁+CAS/版本号替代。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(33, 'RELATED_PROBLEM', 1, 'MVCC 多版本并发控制原理', 'MVCC 是实现 RC 和 RR 隔离级别的核心技术，理解 ReadView 的创建时机和可见性判断。', '{"problemId": 33}'),
(33, 'RELATED_PROBLEM', 2, 'InnoDB 锁机制：行锁、间隙锁、临键锁', 'RR 级别解决幻读依赖于 Next-Key Lock，理解锁机制是理解隔离级别的基础。', '{"problemId": 34}'),
(33, 'RELATED_CONCEPT', 3, 'PostgreSQL 的隔离级别', 'PG 只有三种隔离级别（没有 READ UNCOMMITTED），默认 RC。PG 用 SSI（Serializable Snapshot Isolation）实现真正的可串行化。', '{"concept": "PostgreSQL-Isolation"}'),
(33, 'RELATED_CONCEPT', 4, '分布式事务与隔离级别', '跨数据库的分布式事务（XA/Seata）中，隔离级别的语义变得更复杂。全局一致性读需要借助外部协调器。', '{"concept": "Distributed-Transaction"}'),
(33, 'REAL_WORLD', 5, 'Spring @Transactional 的 isolation 属性', 'Spring 提供 DEFAULT（使用数据库默认）、READ_UNCOMMITTED、READ_COMMITTED、REPEATABLE_READ、SERIALIZABLE。注意：不同数据库默认不同（MySQL=RR，Oracle=RC）。', '{"scenario": "Spring-Transaction"}');

SELECT 'Fix: solutions 32 and 33 re-inserted' AS result;
