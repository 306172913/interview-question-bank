USE interview_question_bank;

-- ============================
-- BATCH 4: MySQL 数据库 (10题)
-- ============================

-- 1. MySQL 索引
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('MySQL InnoDB 索引原理（B+ 树）', '# MySQL 索引原理\n\n## 核心考点\n1. B+ 树的数据结构和特性（与 B 树、红黑树的对比）\n2. 聚簇索引（Clustered）vs 非聚簇索引（Secondary）\n3. 回表查询：二级索引查到主键 → 聚簇索引查到完整行\n4. 覆盖索引：查询列都在索引中，不用回表\n5. 最左前缀原则：联合索引 (a, b, c) 的匹配规则\n6. 索引下推（Index Condition Pushdown）：5.6+ 过滤条件下推到引擎层\n\n## 期望回答时长\n8-10 分钟', 'Medium', 5, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='MySQL 索引'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# MySQL InnoDB 索引\n\n## 1. B+ 树的特点\n\n| 特性 | B 树 | B+ 树 |\n|------|------|-------|\n| 数据存储 | 非叶子节点也存数据 | 只有叶子节点存数据 |\n| 叶子节点 | 没有链接 | 双向链表连接 |\n| 范围查询 | 需要回溯 | 顺序扫描叶子节点即可 |\n| 磁盘 I/O | 每个节点存 data，节点内 key 少 | 非叶子只存 key，节点内 key 多 → 树更矮 |\n\n**为什么不用红黑树？** 红黑树最高允许 2log(n) 层——数据库存千万条数据，高度达 30+，一次 I/O 一层就是 30 次磁盘读取。B+ 树千万级数据通常只需 3-4 层。\n\n## 2. 聚簇索引 vs 非聚簇索引\n\n**InnoDB 的主键索引就是聚簇索引**——数据行存在叶子节点（索引即数据）。\n**二级索引的叶子存主键值**——查到主键后再回表。\n\n## 3. 最左前缀原则\n\n```sql\nINDEX idx_abc (a, b, c)\n\n-- 能用到索引\nWHERE a = 1\nWHERE a = 1 AND b = 2\nWHERE a = 1 AND b = 2 AND c = 3\nWHERE a = 1 AND c = 3  -- 只用 a 列\n\n-- 用不到索引\nWHERE b = 2              -- 跳过 a\nWHERE a = 1 AND c > 3    -- 范围查询断了，c 用不到\n```\n\n## 4. 索引下推（ICP）\n\n5.6 之前：引擎层只按索引过滤，其余条件交给 Server 层 → 回表后才过滤\n5.6+ ICP：把能下推的过滤条件在引擎层就过滤 → 减少回表次数', 'SQL', '-', '-', 'general', 0);

SET @s_id = LAST_INSERT_ID();

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(@s_id, 1, 'B+ 树：叶子存数据+双向链表，支持高效范围查询', '千万级数据只需 3-4 层（16KB 页 × ~1200 个 key/层）。非叶子只存 key 导航，叶子存完整数据且用链表串联', 'P0'),
(@s_id, 2, '聚簇索引 vs 非聚簇索引 + 回表', 'InnoDB 主键索引叶子存整行数据（聚簇）。二级索引叶子存主键，查到主键再回表。覆盖索引避免回表', 'P0'),
(@s_id, 3, '最左前缀原则 + 索引下推', '联合索引按列顺序匹配，遇到范围查询断掉。ICP 把过滤下推到引擎层，减少回表', 'P1');


-- 2. 事务隔离级别
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('MySQL 事务隔离级别与并发问题', '# 事务隔离级别\n\n## 核心考点\n1. 四种隔离级别：READ UNCOMMITTED / READ COMMITTED / REPEATABLE READ / SERIALIZABLE\n2. 三种并发问题：脏读、不可重复读、幻读\n3. InnoDB 默认 RR，如何解决幻读？（MVCC + Next-Key Lock）\n4. 与 Spring @Transactional 的 propagation 行为配合\n\n## 期望回答时长\n5-7 分钟', 'Medium', 4, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='事务隔离级别'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# 事务隔离级别\n\n| 隔离级别 | 脏读 | 不可重复读 | 幻读 |\n|----------|------|-----------|------|\n| READ UNCOMMITTED | ✓ | ✓ | ✓ |\n| READ COMMITTED | ✗ | ✓ | ✓ |\n| REPEATABLE READ | ✗ | ✗ | 大部分解决 |\n| SERIALIZABLE | ✗ | ✗ | ✗ |\n\n**脏读**：读到其他事务未提交的数据\n**不可重复读**：同一事务内两次读同一行，结果不同（别的事务 update 了）\n**幻读**：同一事务内两次查询，结果行数不同（别的事务 insert 了）\n\nInnoDB RR 通过 **MVCC（快照读）** 解决不可重复读，通过 **Next-Key Lock（当前读）** 解决幻读。', 'SQL', '-', '-', 'general', 0);


-- 3. MVCC
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('MVCC 多版本并发控制原理', '# MVCC 原理\n\n## 核心考点\n1. 三个隐藏字段：DB_TRX_ID（事务 ID）、DB_ROLL_PTR（回滚指针）、DB_ROW_ID\n2. ReadView：m_ids / min_trx_id / max_trx_id / creator_trx_id\n3. 可见性判断：trx_id < min → 可见；trx_id > max → 不可见；之间 → 在活跃列表中不可见\n4. RR 与 RC 的 ReadView 区别：RR 是一次创建，RC 是每次 SELECT 重新创建\n5. undo log 链：通过 DB_ROLL_PTR 串联历史版本\n\n## 期望回答时长\n5-7 分钟', 'Medium', 4, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='MVCC'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# MVCC\n\n## 1. 隐藏字段\n\n```\n┌─────────────┐\n│  DB_TRX_ID  │ 6 字节：最后一次修改的事务 ID\n│  DB_ROLL_PTR │ 7 字节：undo log 回滚指针\n│  DB_ROW_ID   │ 6 字节：隐藏主键（无主键时自动生成）\n└─────────────┘\n```\n\n## 2. ReadView 可见性判断\n\n```\n记录 trx_id 与 ReadView 的关系：\n├─ trx_id < min_trx_id → 可见（修改在快照之前提交）\n├─ trx_id > max_trx_id → 不可见（修改在快照之后开始）\n├─ trx_id 在 m_ids 中（活跃列表） → 不可见\n└─ trx_id 不在 m_ids 中 → 可见（已提交）\n```\n\n不可见时沿 DB_ROLL_PTR 找 undo log 中的上版本，递归判断。\n\n## 3. RR vs RC\n\n| 维度 | RR | RC |\n|------|-----|-----|\n| ReadView 创建 | 事务第一条 SELECT 创建，整个事务用同一个 | 每次 SELECT 重新创建 |\n| 效果 | 快照读始终看到同一版本 | 每次能看到最新已提交数据 |\n\n一句话：RR 读同一个快照，RC 读最新快照。', 'SQL', '-', '-', 'general', 0);


-- 4. 行锁与间隙锁
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('InnoDB 锁机制：行锁、间隙锁、临键锁', '# InnoDB 锁机制\n\n## 核心考点\n1. 三种行级锁：Record Lock、Gap Lock、Next-Key Lock（Record + Gap）\n2. 加锁规则：等值查询 + 唯一索引命中 → Record Lock（退化为行锁）；其余 → Next-Key Lock\n3. 死锁的产生与排查：SHOW ENGINE INNODB STATUS\n4. 表级锁：意向锁（IS/IX）、自增锁（AUTO-INC）\n\n## 期望回答时长\n5-7 分钟', 'Hard', 4, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) SELECT @p_id, id FROM t_tag WHERE name IN ('MySQL 索引', 'MVCC');

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# InnoDB 锁机制\n\n## 1. 三种行锁\n\n```\nRecord Lock:   锁住一行记录\nGap Lock:      锁住索引记录之间的间隙（防止插入）\nNext-Key Lock: Record Lock + Gap Lock（默认行为）\n```\n\n**加锁规则（RR 级别）**：\n- 唯一索引等值查询命中 → 退化为 Record Lock\n- 唯一索引范围查询 → Next-Key Lock\n- 普通索引等值查询 → Next-Key Lock + 下一个 Gap\n- 全表扫描 → 所有行加的锁\n\n## 2. 死锁示例\n\n```sql\n-- Session A: SELECT * FROM t WHERE id=1 FOR UPDATE;  -- 锁 id=1\n-- Session B: SELECT * FROM t WHERE id=2 FOR UPDATE;  -- 锁 id=2\n-- Session A: SELECT * FROM t WHERE id=2 FOR UPDATE;  -- 等 B 释放\n-- Session B: SELECT * FROM t WHERE id=1 FOR UPDATE;  -- 等 A 释放 → Deadlock!\n```\n\nInnoDB 自动检测死锁，回滚持有锁最少的事务。', 'SQL', '-', '-', 'general', 0);


-- 5. 日志系统
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('MySQL 日志系统：redolog、undolog、binlog', '# MySQL 日志\n\n## 核心考点\n1. redo log：InnoDB 引擎层，物理日志，保证 crash-safe（WAL 技术）\n2. undo log：逻辑日志，记录事务回滚信息，MVCC 的基础\n3. binlog：Server 层，逻辑日志，用于主从复制和 PITR 恢复\n4. 两阶段提交：redo log prepare → binlog write → redo log commit\n5. redo log 的循环写（ib_logfile）+ binlog 的追加写（binlog.000001）\n\n## 期望回答时长\n5-6 分钟', 'Medium', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='事务隔离级别'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# MySQL 日志系统\n\n| 日志 | 层 | 类型 | 用途 |\n|------|-----|------|------|\n| redo log | InnoDB | 物理 | crash-safe（恢复已提交事务） |\n| undo log | InnoDB | 逻辑 | 事务回滚 + MVCC 读历史版本 |\n| binlog | Server | 逻辑 | 主从复制 + 数据恢复 |\n\n## 两阶段提交\n\n```\n① 写入 redo log（prepare 状态）\n② 写入 binlog\n③ redo log 提交（commit 状态）\n```\n\n**为什么需要两阶段提交？** 保证 redo log 和 binlog 的一致性。如果先写 binlog 再写 redo log，崩溃后主从数据不一致。\n\n**崩溃恢复**：redo log 中 prepare 的事务 → 去 binlog 找有没有对应记录 → 有则提交，无则回滚。', 'SQL', '-', '-', 'general', 0);


-- 6-10: SQL优化、分库分表、主从复制、InnoDB架构、慢查询
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('SQL 优化实战技巧', '# SQL 优化\n\n## 核心考点\n1. EXPLAIN 解读：type/rows/Extra 各字段含义\n2. 常见 SQL 反模式：SELECT *、%LIKE、OR、函数索引失效\n3. 分页优化：limit offset 过大 → 用子查询/游标\n4. join 优化：小表驱动大表\n\n## 期望回答时长\n4-5 分钟', 'Medium', 4, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='MySQL 索引'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# SQL 优化\n\n## 1. EXPLAIN 关键字段\n\n| 字段 | 含义 | 好 → 差 |\n|------|------|---------|\n| type | 访问类型 | const > eq_ref > ref > range > index > ALL |\n| rows | 预估扫描行数 | 越少越好 |\n| Extra | 额外信息 | Using index（覆盖索引）最佳；Using filesort/Using temporary 需优化 |\n\n## 2. 常见索引失效\n\n```sql\n-- 函数/运算导致失效\nWHERE YEAR(create_time) = 2024        -- ✗\nWHERE create_time >= ''2024-01-01''   -- ✓\n\n-- 类型转换导致失效\nWHERE phone = 13800138000             -- ✗（phone 是 varchar）\nWHERE phone = ''13800138000''         -- ✓\n\n-- LIKE 前导模糊\nWHERE name LIKE ''%John''             -- ✗（无法用索引）\nWHERE name LIKE ''John%''             -- ✓\n```\n\n## 3. 深分页优化\n\n```sql\n-- 慢（offset 越大越慢）\nSELECT * FROM t LIMIT 100000, 10;\n\n-- 优化：子查询取主键\nSELECT * FROM t WHERE id > (SELECT id FROM t ORDER BY id LIMIT 100000, 1) LIMIT 10;\n```', 'SQL', '-', '-', 'general', 0);


INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('分库分表方案设计', '# 分库分表\n\n## 核心考点\n1. 垂直切分 vs 水平切分\n2. 分片键选择：避免跨库查询、避免热点\n3. 分片算法：hash 取模、range、一致性 hash\n4. 中间件：ShardingSphere、MyCat\n5. 分库后的难题：跨库 join、分布式事务、全局 ID\n\n## 期望回答时长\n4-5 分钟', 'Hard', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='MySQL 索引'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# 分库分表\n\n## 1. 切分策略\n\n| 策略 | 方式 | 举例 |\n|------|------|------|\n| 垂直分库 | 按业务模块 | 用户库、订单库 |\n| 垂直分表 | 按列拆分 | 主表 + 扩展表 |\n| 水平分表 | 按行拆分 | 按 user_id 取模 |\n\n## 2. 分片键选择\n\n- **Hash 取模**：均匀分布，但扩容困难（数据迁移量大）\n- **一致性 Hash**：扩容只迁移部分数据\n- **Range**：按时间范围，可能产生热点\n\n## 3. 分库后的挑战\n\n- **全局 ID**：雪花算法 / Redis 自增 / 号段模式\n- **跨库查询**：尽量用分片键 + 应用层聚合\n- **分布式事务**：最终一致性（本地消息表、Seata）', 'Java', '-', '-', 'general', 0);


INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('InnoDB 架构：Buffer Pool 与 Change Buffer', '# InnoDB 内存架构\n\n## 核心考点\n1. Buffer Pool：缓存数据页和索引页，LRU 链表\n2. Change Buffer：缓存二级索引的非唯一索引变更\n3. Adaptive Hash Index：自动创建哈希索引加速热点查询\n4. Doublewrite Buffer：防止页写入一半崩溃\n\n## 期望回答时长\n4-5 分钟', 'Medium', 2, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='MySQL 索引'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# Buffer Pool\n\n## 1. Buffer Pool\n\nInnoDB 最重要的内存结构。缓存数据页和索引页，命中率应 > 99%。\n\n**LRU 链表（变种）**：新读取的页不是直接放头部，而是放 midpoint（5/8 位置）。防止一次全表扫描把热数据全部挤出。\n\n## 2. Change Buffer\n\n当更新二级索引的非叶子页不在 Buffer Pool 中时，不立即读磁盘，而是把操作记录在 Change Buffer 里。等下次读这个页时再合并（merge）。\n\n**适用条件**：非唯一二级索引（唯一索引需要检查重复，无法延迟）。\n\n## 3. Doublewrite Buffer\n\nInnoDB 页是 16KB，OS 写是 4KB。如果写 16KB 页时只写了 8KB 后崩溃→页损坏。\nDoublewrite Buffer 先顺序写到共享表空间（顺序写快），再随机写入数据文件。崩溃后可以从 Doublewrite Buffer 恢复完整页。', 'SQL', '-', '-', 'general', 0);


INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('主从复制原理与读写分离', '# MySQL 主从复制\n\n## 核心考点\n1. 复制流程：master binlog dump → slave I/O thread（relay log） → slave SQL thread\n2. 三种复制格式：STATEMENT、ROW、MIXED\n3. 复制延迟的原因与解决：并行复制、半同步复制\n4. 读写分离中间件：ShardingSphere、ProxySQL\n\n## 期望回答时长\n4-5 分钟', 'Medium', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='MySQL 索引'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# 主从复制\n\n## 1. 复制流程\n\n```\nMaster: binlog → Binlog Dump Thread\nSlave:  I/O Thread → relay log → SQL Thread → 重放\n```\n\n## 2. 复制格式\n\n| 格式 | 记录 | 优点 | 缺点 |\n|------|------|------|------|\n| STATEMENT | SQL 语句 | 日志小 | 有不确定函数（NOW）风险 |\n| ROW | 行级变更 | 精确 | 日志大 |\n| MIXED | 混合 | 折中 | - |\n\n## 3. 延迟解决\n\n- **并行复制**（5.6+ DATABASE 级别，5.7+ LOGICAL_CLOCK）\n- **半同步复制**：至少一个 slave 确认收到后才返回客户端', 'SQL', '-', '-', 'general', 0);


INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('MySQL 慢查询分析与优化流程', '# 慢查询分析\n\n## 核心考点\n1. 开启慢查询日志：slow_query_log + long_query_time\n2. mysqldumpslow / pt-query-digest 分析工具\n3. 常见慢查询原因：未命中索引、锁等待、大事务\n4. 优化流程：抓 SQL → explain → 加索引 → 改 SQL → 改结构\n\n## 期望回答时长\n3-4 分钟', 'Easy', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='MySQL 索引'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# 慢查询分析\n\n## 1. 配置\n\n```sql\nSET GLOBAL slow_query_log = 1;\nSET GLOBAL long_query_time = 1;  -- 超过 1 秒记录\nSET GLOBAL log_slow_admin_statements = 1;\n```\n\n## 2. 优化流程\n\n```\n① 抓取慢 SQL（慢查询日志 / SkyWalking / 数据库监控）\n② EXPLAIN 分析 → 关注 type/rows/Extra\n③ 确认索引使用情况 → 是否走索引？走对了吗？\n④ 加索引 / 改 SQL / 改表结构\n⑤ 验证效果（再次 EXPLAIN + 压测）\n```\n\n## 3. 常见优化手段\n- 加索引（最有效！）\n- 避免 SELECT *\n- 大查询拆小\n- 批量操作代替循环单条\n- 读写分离分摊读压力', 'SQL', '-', '-', 'general', 0);


SELECT 'Batch 4: MySQL 10 题导入完成!' AS message;
