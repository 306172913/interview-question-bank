USE interview_question_bank;

-- ============================================================
-- Batch 6: 题目 51-61 中间件+网络+设计模式
-- 包含: Redis数据结构, 缓存三大问题, 持久化, 分布式锁, MQ选型,
--       TCP握手挥手, HTTPS/TLS, URL到页面, 单例模式, 代理模式, 策略+工厂
-- ============================================================

-- ============================================================
-- 题目 51: Redis 五种数据结构与应用场景 (solution_id=52)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(52, 1, 'String：最基础，一切皆字符串', '底层 SDS（Simple Dynamic String），二进制安全。操作：SET/GET/INCR/DECR/SETNX/GETSET/MSET。应用：缓存（用户信息序列化 JSON）、分布式锁（SETNX）、计数器（点赞数/库存）、分布式 ID（INCR）、限流（INCR + EXPIRE）。数值操作是原子的（单线程模型）。', 'P0'),
(52, 2, 'Hash：对象存储', '底层：ziplist（小数据）+ hashtable（大数据）。操作：HSET/HGET/HGETALL/HINCRBY。应用：用户信息存储（User:{id}:name/age/email 比 String 存 JSON 更灵活，可单独更新字段）、购物车（User:{id}:Cart:{itemId}:qty）。比 String JSON 节省网络传输（只取需要的字段）。', 'P0'),
(52, 3, 'List：有序可重复队列', '底层：quicklist（ziplist + linkedlist 的混合体，Redis 3.2+）。操作：LPUSH/RPUSH/LPOP/RPOP/LRANGE/BLPOP（阻塞）。应用：消息队列（LPUSH + BRPOP）、最新 N 条动态（LPUSH + LTRIM 保持固定长度）、栈（LPUSH + LPOP）。阻塞命令 BLPOP 可用于简单的生产者-消费者模式。', 'P1'),
(52, 4, 'Set：无序不重复集合', '底层：intset（纯整数小集合）+ hashtable。操作：SADD/SREM/SMEMBERS/SINTER/SUNION/SDIFF。应用：标签系统（文章标签集合）、共同好友（SINTER user1:friends user2:friends）、抽奖去重（SADD 中奖用户，天然去重）、用户关注/粉丝（关注集合 vs 粉丝集合，SINTER 求共同关注）。', 'P1'),
(52, 5, 'ZSet：有序不重复集合（分值排序）', '底层：ziplist（小数据）+ skiplist + hashtable（跳表实现排序，hash 实现 O(1) 查找）。操作：ZADD/ZRANGE/ZREVRANGE/ZRANK/ZSCORE/ZINCRBY。应用：排行榜（微博热搜、游戏积分榜）、延迟队列（score = 执行时间戳，ZRANGEBYSCORE 取到期任务）、带权重的标签。跳表使插入、删除、范围查询都是 O(log n)。', 'P0'),
(52, 6, '底层数据结构总览', 'String → SDS。Hash → ziplist + hashtable。List → quicklist。Set → intset + hashtable。ZSet → ziplist + skiplist。Redis 使用"小数据用紧凑结构（ziplist/intset），大数据转为标准结构"的策略平衡时间和空间。理解底层结构有助于理解时间复杂度：如 HGETALL O(n)，ZRANGE O(log n + m)。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(52, NULL, 1, 1, 'Redis 的 ZSet 底层为什么用跳表而不用红黑树？', '跳表 vs 红黑树', '实现简单 + 范围查询友好', '1. 实现简单：跳表的实现比红黑树简单得多（约 1/3 代码量），更容易维护和 debug。2. 范围查询友好：跳表的有序链表结构使 ZRANGE/ZRANGEBYSCORE 等范围查询只需遍历链表，而红黑树需要中序遍历。3. 插入删除无再平衡：红黑树的插入删除需要旋转+变色维持平衡，跳表只需修改相邻节点指针（概率平衡，平均 O(log n)）。4. 并发友好（虽然 Redis 是单线程，但设计上考虑了扩展性）。', 'medium'),
(52, NULL, 1, 2, 'Hash 类型和 String 存 JSON 相比有什么优势？', '数据结构选型', '按需获取、原子更新单个字段', 'String 存 JSON：整个对象序列化为一个 String。更新 email 需要 GET → 反序列化 → 改 email → 序列化 → SET（不原子，浪费网络带宽）。Hash：直接 HSET User:1:email new_email（原子操作，只传输一个字段）。且 HMGET 可以只取 name+age 不需要整个 JSON。结论：需要单独更新字段的复杂对象用 Hash，简单缓存用 String JSON。', 'easy'),
(52, NULL, 1, 3, 'Redis 的 List 可以完全替代消息队列吗？', 'List 队列的局限', '可靠性 + 消费确认', 'List 做消息队列的问题：1. 无消费者确认机制（BRPOP 后消息就没了，消费者崩了就丢了）。2. 不支持消费者组（一个消息只能被一个消费者消费）。3. 无重试/死信机制。4. 无消息持久化到磁盘的保证（RDB/AOF 可能丢数据）。Redis 5.0+ 的 Stream 类型弥补了这些缺陷：支持消费者组、消息确认（XACK）、消息回溯、阻塞读取，类似于简化版 Kafka。轻量场景用 List，可靠消息用 Stream。', 'medium'),
(52, NULL, 1, 4, 'BitMap 和 HyperLogLog 在什么场景使用？', '进阶数据结构', '超级节省内存', 'BitMap（位图）：不是独立类型，是 String 的位操作。SETBIT/GETBIT/BITCOUNT。应用：签到（用户1年签到只需 365 bit = 46 字节）、在线状态、布隆过滤器。HyperLogLog（HLL）：概率统计，标准错误 0.81%，只占 12KB 内存。PFADD/PFCOUNT。应用：网页 UV 统计（1000 万 UV 只需 12KB）、去重计数。两者的核心是：用极小的内存实现大数据量统计。', 'hard');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(52, 'RELATED_PROBLEM', 1, 'Redis 缓存穿透、击穿、雪崩', '缓存三大经典问题是面试必考，与数据结构选型（哪种数据适合缓存）密切相关。', '{"problemId": 52}'),
(52, 'JDK_SOURCE', 2, 'Redis 源码中的 zskiplist', 'zskiplist 在 server.h 中定义。跳表的 forward 指针数组和多层索引通过随机层级生成，保证了概率平衡。', '{"classPath": "Redis:src/server.h", "keyMethod": "zskiplist"}'),
(52, 'RELATED_CONCEPT', 3, 'Redis Stream：5.0 的消息队列', 'Stream 是 Redis 5.0 引入的新的数据结构类型，弥补了 List 做消息队列的不足。支持消费者组、消息确认、持久化。', '{"concept": "Redis-Stream"}'),
(52, 'REAL_WORLD', 4, 'Redis Geo：地理位置计算', 'GEOADD/GEORADIUS 基于 ZSet 实现，使用 GeoHash 算法将经纬度编码为字符串，通过 ZSet 的跳表实现附近位置查询。', '{"scenario": "Redis-Geo"}'),
(52, 'RELATED_CONCEPT', 5, 'Memcached vs Redis 数据结构对比', 'Memcached 只支持 String，Redis 支持 5+ 种数据结构。理解两者的数据结构差异就能理解"为什么 Redis 更强大"。', '{"concept": "Memcached-vs-Redis"}');


-- ============================================================
-- 题目 52: Redis 缓存穿透、击穿、雪崩 (solution_id=53)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(53, 1, '缓存穿透：查不存在的数据', '现象：请求的数据缓存和数据库都没有（如请求 id=-1 或不存在的商品）。每次请求都穿透到数据库。攻击者可利用此漏洞打垮数据库。解决：1. 布隆过滤器（提前判断 key 是否存在）。2. 缓存空值（缓存 null，短 TTL 如 1 分钟）。3. 参数校验（ID 基本格式/范围过滤）。', 'P0'),
(53, 2, '缓存击穿：热点 key 过期', '现象：热点数据 key 过期瞬间，大量并发请求同时打到数据库（如明星出轨热搜的缓存过期）。缓存和数据库之间出现"击穿"。解决：1. 互斥锁（一个线程查 DB 更新缓存，其他等待）。2. 逻辑过期（永不过期，后台异步刷新）。3. 物理不过期（不设 TTL，由定时任务统一刷新）。', 'P0'),
(53, 3, '缓存雪崩：大量 key 同时过期或 Redis 宕机', '现象：大量缓存 key 在同一时间过期，或 Redis 集群宕机，所有请求瞬间压到数据库。解决：1. TTL + 随机值（过期时间加随机偏移，避免同时过期）。2. 多级缓存（本地缓存 Caffeine + Redis，部分抗压）。3. Redis 高可用（主从 + 哨兵/集群，保证缓存层可用）。4. 限流降级（数据库前加 Sentinel 限流，服务降级返回兜底数据）。', 'P0'),
(53, 4, '布隆过滤器（Bloom Filter）原理', '核心：一个二进制位数组 + K 个哈希函数。写入：对 key 计算 K 个哈希值，将数组对应位置为 1。查询：计算 K 个哈希值，检查对应位是否全为 1。全 1 → 可能存在（有假阳性）；有 0 → 一定不存在。假阳性率取决于数组大小和哈希函数个数。Redis 提供 RedisBloom 模块或 Guava BloomFilter。适用于"过滤掉肯定不存在的请求"的场景。', 'P1'),
(53, 5, '互斥锁方案防击穿的细节', '加锁粒度：锁的 key 应该是"缓存 key + :lock"（每个热点 key 独立锁，不是全局锁）。双重检查：获取锁后再次查缓存（可能其他线程已更新缓存），避免重复查 DB。超时设置：锁要有超时时间防止死锁。Redis 实现可用 SETNX + EXPIRE 原子操作，或 Redisson 的 RLock。', 'P1'),
(53, 6, '缓存预热（Cache Preheating）', '系统上线或重启后缓存为空，此时流量涌入导致缓存雪崩（"冷启动"雪崩）。预热方案：1. 启动后异步加载热点数据到 Redis。2. 通过 binlog 增量同步保证缓存与 DB 一致。3. 灰度发布：逐步放开流量，先小比例用户 → 缓存热起来 → 全量放开。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(53, NULL, 1, 1, '布隆过滤器有假阳性，那误判了怎么办？', '布隆过滤器的假阳性处理', '只是多了一次穿透，不影响正确性', '布隆过滤器误判（说存在实际不存在）的影响：请求会穿透到数据库，数据库查询后发现不存在，返回空。这只是一次额外的数据库查询，不会导致数据错误。布隆过滤器的设计目标是把"大部分不存在的请求"挡在外面，把穿透从 10000 次降到 10 次（99.9% 拦截率）。少量误判穿透是可接受的代价。如果连这次穿透都不能容忍，可以配合缓存空值做好 double defense。', 'medium'),
(53, NULL, 1, 2, '缓存空值方案中，如果数据库后来插入了这条数据怎么办？', '缓存空值的更新问题', '插入时主动清除空缓存', '缓存空值后，如果数据库 later 插入了一条之前不存在的记录（如注册了新用户 id=-1 → id=100），缓存中的空值会导致查询返回不存在。解决方案：1. 数据库插入时主动 DEL 对应的缓存 key（删除空值缓存）。2. 空值缓存设置短 TTL（如 30s），30 秒后自然过期。3. 使用 binlog 监听（Canal），插入新数据后自动清理空缓存。推荐组合：插入时主动删除 + 短 TTL 兜底。', 'medium'),
(53, NULL, 1, 3, '缓存和数据库的一致性问题如何保证？', '缓存一致性', 'Cache Aside / Read-Through / Write-Through / Write-Behind', '最常用方案 Cache Aside 模式：读：先查缓存，命中返回；未命中查 DB，写缓存。写：先更新 DB，再删除缓存（不是更新缓存！）。为什么删缓存而不是更新？因为更新缓存可能在并发写入时导致缓存和 DB 不一致（线程 A 更新 DB，线程 B 更新 DB，线程 B 更新缓存，线程 A 更新缓存 → 缓存是旧的）。删除缓存是幂等的，更安全。但 Cache Aside 不能保证强一致性（只保证最终一致性），需要强一致场景用分布式锁或其他方案。', 'hard'),
(53, NULL, 1, 4, 'Redis 宕机了怎么办？怎么恢复？', '高可用方案', '持久化 + 主从 + 哨兵/集群', '恢复方案：1. 持久化恢复：RDB 恢复快（全量加载），AOF 恢复精确但慢（重放命令）。2. 主从切换：Redis Sentinel 自动监测主节点，故障时选举新主，客户端通过 Sentinel 获取新 Master 地址。3. Redis Cluster：多主多从，自动故障转移和分片。恢复时间：RDB 恢复分钟级（取决于数据量），主从切换秒级。预防：多机房部署、异地备份、定期演练。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(53, 'RELATED_PROBLEM', 1, 'Redis 五种数据结构与应用场景', '不同的缓存数据适合不同的数据结构，如排行榜用 ZSet、用户信息用 Hash。正确选型是缓存设计的第一步。', '{"problemId": 51}'),
(53, 'RELATED_PROBLEM', 2, 'Redis 持久化：RDB vs AOF', '持久化是缓存宕机后恢复的基础保障，理解 RDB/AOF 的优劣有助于高可用设计。', '{"problemId": 53}'),
(53, 'RELATED_CONCEPT', 3, '多级缓存架构', 'L1 本地缓存（Caffeine）+ L2 分布式缓存（Redis）+ L3 数据库。多级缓存在防止雪崩和提升性能上比单级 Redis 更健壮。', '{"concept": "Multi-Level-Cache"}'),
(53, 'REAL_WORLD', 4, 'Canal + Redis 缓存一致性方案', 'Canal 监听 MySQL binlog，将数据变更推送到 MQ，消费者更新 Redis 缓存。实现了"DB 变更 → 缓存自动更新"的闭环。', '{"scenario": "Canal-Cache-Sync"}'),
(53, 'RELATED_CONCEPT', 5, '缓存污染与缓存策略', 'LFU（Least Frequently Used）解决"热点数据被偶发数据挤出缓存"的污染问题。Redis 4.0+ 支持 LFU 淘汰策略（allkeys-lfu/volatile-lfu）。', '{"concept": "Cache-Eviction"}');


-- ============================================================
-- 题目 53: Redis 持久化：RDB vs AOF (solution_id=54)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(54, 1, 'RDB（快照）', '原理：Redis fork() 子进程，子进程将当前内存数据写入临时 RDB 文件，写完后替换旧 RDB 文件。fork 采用 Copy-On-Write（COW），父进程继续服务。触发方式：SAVE（阻塞）、BGSAVE（后台）、配置文件自动触发（save 900 1等）。优点：文件紧凑（压缩的二进制），恢复速度快。缺点：可能丢失最后一次快照后的数据。', 'P0'),
(54, 2, 'AOF（追加日志）', '原理：每条写命令追加到 AOF 缓冲区 → 同步到 AOF 文件。fsync 策略：always（每条命令 fsync，最安全最慢）、everysec（每秒 fsync，默认，平衡）、no（由 OS 决定，最不安全）。AOF 重写（Rewrite）：BGREWRITEAOF 后台 fork 子进程，将当前内存数据转为等价的 SET 命令重写 AOF 文件，压缩文件大小。优点：数据安全性高（最多丢 1 秒）。缺点：文件大、恢复慢。', 'P0'),
(54, 3, '混合持久化（Redis 4.0+）', 'AOF 重写时，将重写这一刻的内存数据以 RDB 格式写入 AOF 文件开头，后续增量命令用 AOF 格式追加。结合了 RDB 的恢复速度快和 AOF 的数据安全性高。文件结构：[RDB 二进制数据] + [AOF 增量命令]。这是 Redis 4.0+ 的默认推荐持久化方式。', 'P1'),
(54, 4, 'RDB 的 Copy-On-Write 陷阱', 'fork 子进程时，如果内存数据量大（>10GB），fork 可能耗时（几百毫秒甚至秒级），此期间 Redis 阻塞。fork 后 COW 导致父子进程共享内存页，父进程写操作触发页复制 → 内存翻倍风险。如果系统内存不够，可能触发 OOM Killer。建议：RDB 快照时预留至少 1.5 倍内存。', 'P1'),
(54, 5, 'AOF 重写的触发条件', '自动重写条件：auto-aof-rewrite-percentage（当前 AOF 文件比上次重写后增长百分比，默认 100%）和 auto-aof-rewrite-min-size（AOF 文件最小大小，默认 64MB）。重写流程：fork 子进程 → 子进程根据当前内存数据写入新 AOF → 此期间的增量命令写入 AOF 重写缓冲区 → 子进程完成后，父进程将缓冲区的增量命令追加到新 AOF → 用新 AOF 替换旧 AOF。', 'P2'),
(54, 6, '持久化策略选择', '仅缓存（重启可从 DB 重建）：不开启持久化。需要持久化且容忍少量数据丢失：RDB（定时 BGSAVE）。需要高数据安全性：AOF everysec。两者兼顾：混合持久化 + AOF everysec。极端场景（金融交易）：AOF always（但性能下降严重，不推荐）。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(54, NULL, 1, 1, 'RDB 和 AOF 能同时开启吗？同时开启恢复时用哪个？', '持久化策略组合', '可以同时开，恢复优先用 AOF', '可以同时开启（推荐）。崩溃恢复时：优先用 AOF（数据更新）。AOF 文件不存在或损坏则用 RDB。AOF 有损坏时可用 redis-check-aof 工具修复。AOF + RDB 组合在生产环境非常常见：RDB 提供快速的灾难恢复（小时级），AOF 提供精确的增量恢复（秒级）。', 'easy'),
(54, NULL, 1, 2, 'fork 子进程时 Redis 会阻塞吗？阻塞多久？', 'fork 的阻塞时间', '与内存大小正相关', 'fork 调用本身是瞬时完成的（复制页表），但内存越大页表越大，复制耗时越长。1GB 内存约 10-20ms 阻塞，10GB 约 100-200ms。阻塞期间所有请求排队等待。优化：1. 控制单个 Redis 实例内存 <10GB（大内存用集群拆分）。2. 使用 Redis 集群（每个分片独立 fork，影响范围小）。3. 选择低负载时段 BGSAVE（如凌晨）。4. 注意：不仅 RDB fork，AOF rewrite 也会 fork！', 'medium'),
(54, NULL, 1, 3, 'AOF 文件越来越大怎么办？', 'AOF 膨胀', 'AOF 重写自动解决', 'AOF 重写会自动压缩：将内存中的数据转为等价的 SET 命令。例如 LIST 的 5 次 LPUSH → 一条 RPUSH 等价命令。重写后 AOF 大小接近实际数据量，大幅压缩。也可以通过手动 BGREWRITEAOF 触发重写。但重写需要 fork（同上阻塞问题），所以也是需要规划的操作。极端情况（AOF 爆炸性增长），考虑关闭 AOF 改用 RDB + 混合持久化。', 'medium'),
(54, NULL, 1, 4, 'Redis 做缓存需要开启持久化吗？', '缓存的持久化策略', '看数据能否从数据库重建', '如果是纯粹缓存（数据都能从数据库重建），可以不开启持久化：Redis 重启后缓存为空 → 逐步从 DB 加载 → 性能逐渐恢复。但需要注意"缓存雪崩冷启动"问题。如果缓存中有不可重建的数据（如分布式锁、计数器），则需要开启持久化。一般建议：缓存场景开启 RDB（定时备份 + 灾难恢复即可），核心数据场景开启 AOF + RDB 混合。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(54, 'RELATED_PROBLEM', 1, 'Redis 缓存穿透、击穿、雪崩', '持久化是缓存高可用的基础之一，与防雪崩的"Redis 高可用"策略紧密相关。', '{"problemId": 52}'),
(54, 'JDK_SOURCE', 2, 'Redis 源码中的 aof.c', 'aof.c 实现了 AOF 的写入、缓冲、fsync、重写逻辑。关键函数：feedAppendOnlyFile（命令追加到 AOF 缓冲）、flushAppendOnlyFile（缓冲刷盘）、rewriteAppendOnlyFile（重写）。', '{"classPath": "Redis:src/aof.c"}'),
(54, 'RELATED_CONCEPT', 3, '操作系统 fork 与 Copy-On-Write', 'RDB 和 AOF 重写都依赖 fork COW。理解 OS 的 fork 调用和 COW 机制有助于理解 Redis 持久化的内存消耗和阻塞原因。', '{"concept": "Copy-On-Write"}'),
(54, 'REAL_WORLD', 4, '云 Redis 的持久化方案', '阿里云 Redis / AWS ElastiCache 默认开启 RDB 每日备份 + AOF 实时持久化（透明给用户）。自动备份策略、备份保存周期、恢复时间等由云平台管理。', '{"scenario": "Cloud-Redis-Persistence"}'),
(54, 'RELATED_CONCEPT', 5, 'MySQL binlog 与 Redis AOF 的对比', '两者都是"追加日志"思想：MySQL binlog 记录 SQL 逻辑，用于主从复制；Redis AOF 记录 Redis 命令，用于崩溃恢复。WAL 思想贯穿各类存储系统。', '{"concept": "WAL-in-Redis"}');


-- ============================================================
-- 题目 54: Redis 分布式锁实现 (solution_id=55)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(55, 1, '基础实现：SET NX PX 原子命令', 'SET key value NX PX 30000（NX=仅当 key 不存在时设置，PX=过期时间毫秒）。必须原子操作（SETNX + EXPIRE 分开不是原子的，可能在 SETNX 后 EXPIRE 前崩溃导致死锁）。value 必须唯一（如 UUID），用于解锁时判断锁是否属于自己的（防止误删其他客户端的锁）。', 'P0'),
(55, 2, '解锁必须是 Lua 脚本原子操作', '先 GET 判断 value 是否匹配 → 匹配才 DEL。两步操作必须在一个 Lua 脚本中原子执行（Redis 单线程保证 Lua 脚本的原子性）。如果先 GET 再 DEL（非原子），可能在 GET 后 DEL 前锁过期被其他客户端获取，导致误删。', 'P0'),
(55, 3, '锁续期（Watch Dog）机制', '如果业务执行时间超过锁的过期时间，锁自动释放 → 其他客户端获取锁 → 并发安全问题。Redisson 的 Watch Dog：获取锁后启动后台线程，每隔 TTL/3 时间自动续期（延长过期时间），直到业务完成。业务完成后主动解锁并关闭 Watch Dog。', 'P1'),
(55, 4, 'Redlock 算法解决单点问题', 'Redis 单节点故障可能导致锁丢失（主节点宕机，从节点提升但锁数据未同步）。Redlock：在 N 个独立的 Redis 节点（N 为奇数，通常 5 个）上依次获取锁，超过半数（N/2+1）成功且总耗时 < TTL 才算获取成功。提高了锁的可用性但增加了复杂度。Martin Kleppmann 曾对 Redlock 的安全性提出质疑（时钟跳跃问题）。', 'P1'),
(55, 5, 'Redisson 的完整方案', 'Redisson 封装了以上所有细节：tryLock（重试获取）、自动续期（Watch Dog）、可重入锁（hash 存重入次数）、公平锁、读写锁、信号量等。基于 Netty 的异步回调，获取锁后返回 RLock 对象。生产环境推荐直接使用 Redisson，而非手写 Redis 命令。', 'P1'),
(55, 6, 'Redis 分布式锁 vs Zookeeper 分布式锁', 'Redis：AP 方式，性能高，基于超时释放（有并发安全隐患）。Zookeeper：CP 方式，基于临时顺序节点 + Watch，节点崩溃锁自动释放，安全性更高。性能：Redis > ZK。安全性：ZK > Redis。选型：对性能要求高、可容忍极小概率并发冲突 → Redis。对安全性要求极高（如金融扣款）→ ZK。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(55, NULL, 1, 1, 'Redis 分布式锁在什么情况下会失效？', '锁失效的场景', '主从切换、GC 停顿、时钟跳跃', '失效场景：1. 主从切换：主节点加锁后宕机，从节点提升但锁数据未同步（主从异步复制），新客户端获取锁 → 两个客户端同时持锁。2. 长时间 GC：JVM Full GC 暂停 > TTL，锁过期，GC 恢复后业务继续执行但锁已被其他客户端获取。3. 时钟跳跃：NTP 同步导致时钟回拨，过期时间判断错误。4. 网络分区：客户端与 Redis 网络断开，锁过期后客户端仍认为持有锁。缓解方案：Redlock + Watch Dog + 合理的 TTL + 业务层幂等设计。锁不是银弹，关键操作需配合幂等。', 'hard'),
(55, NULL, 1, 2, '为什么 SETNX + EXPIRE 分开设不是原子的？会有什么问题？', '原子操作的重要性', '死锁风险', 'SETNX 成功后客户端崩溃/网络断开，EXPIRE 没执行 → 锁永不过期 → 死锁。其他客户端永远无法获取该锁。这就是为什么 Redis 2.6.12 后引入了 SET key value NX PX 的扩展参数，把"加锁+设过期"合并为一个原子命令。同样，解锁也必须用 Lua 原子脚本（GET + DEL 一起执行）。原子性是分布式锁的第一要求。', 'easy'),
(55, NULL, 1, 3, '限时抢购场景用什么锁？Redis 分布式锁够用吗？', '高并发锁场景', '库存扣减的终极方案', '秒杀场景特点：极端高并发（百万 QPS）、需要严格的库存不能超卖。Redis 分布式锁：加锁 → 查库存 → 扣库存 → 解锁。性能瓶颈在加锁操作（排队串行），百万 QPS 下不可行。更好的方案：1. Redis 原子操作：DECR 库存（原子性），>0 成功 <=0 失败（无锁方案）。2. Lua 脚本：判断库存 + 扣减放到 Redis 内原子执行。3. 预扣减 + 异步：请求进入 MQ 队列，削峰填谷。4. 应用层库存缓存 + 定时同步 DB。分布式锁适用于"保护共享资源"，秒杀更适合"原子计数"。', 'medium'),
(55, NULL, 1, 4, '如何测试分布式锁的正确性？', '锁的验证', '并发测试 + 故障注入', '1. 并发测试：启动 N 个线程同时抢锁，验证只有一个线程能执行业务逻辑。2. 锁过期测试：模拟业务执行超过 TTL，看其他线程是否能正确获取锁。3. 故障测试：杀掉持有锁的进程，看超时后锁是否自动释放。4. 误删测试：模拟锁过期后被其他客户端获取，看前一个客户端解锁时是否会误删后者的锁。5. 主从切换测试：杀掉主节点，看从节点提升后锁的状态。工具：Jepsen（分布式系统验证工具）可以用来测试 Redis 锁的线性一致性。', 'hard');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(55, 'RELATED_PROBLEM', 1, 'Redis 五种数据结构与应用场景', '分布式锁基于 String 类型的 SETNX 实现，理解数据结构是使用 Redis 命令的基础。', '{"problemId": 51}'),
(55, 'REAL_WORLD', 2, 'Redisson 分布式锁源码分析', 'RedissonLock 内部使用 Redis Hash 存储锁信息（field=UUID:threadId, value=重入次数）。通过 Redis PubSub 通知等待锁的客户端锁释放。', '{"scenario": "Redisson-Lock"}'),
(55, 'RELATED_PROBLEM', 3, 'Zookeeper 实现分布式锁', 'ZK 锁基于临时顺序节点 + Watch 机制。每个请求创建顺序节点，最小的节点获得锁，前一个节点删除时下一个收到 Watch 通知。与 Redis 锁形成对比。', '{"problemId": null}'),
(55, 'RELATED_CONCEPT', 4, 'Martin Kleppmann 对 Redlock 的批评', '分布式系统大神 Martin 认为 Redlock 基于超时的锁在极端情况下不安全。核心论据：锁不能依赖超时保证正确性，正确性需要 fencing token 等机制。', '{"concept": "Redlock-Critique"}'),
(55, 'REAL_WORLD', 5, 'Etcd 分布式锁', 'Kubernetes 使用的 Etcd 也支持分布式锁（基于 Raft 协议的 Compare-And-Swap）。适用于需要强一致性的云原生场景。', '{"scenario": "Etcd-Lock"}');


-- ============================================================
-- 题目 55: 消息队列的使用场景与选型 (solution_id=56)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(56, 1, '三大主流 MQ 对比', 'Kafka：百万级吞吐量，分布式提交日志，适合大数据流处理、日志收集、事件溯源。缺点：消息延迟略高（ms 级）、不支持事务消息（社区版）、功能相对少。RocketMQ：十万级吞吐量，阿里开源，支持事务消息、延迟消息、顺序消息。适合电商交易、金融场景。RabbitMQ：万级吞吐量，Erlang 实现，支持 AMQP 标准协议，功能完善（死信、延迟队列、优先级）。缺点：吞吐低、Erlang 难扩展。', 'P0'),
(56, 2, 'MQ 的四大核心应用场景', '1. 异步解耦：下单后异步通知物流（不用同步等待）。2. 削峰填谷：秒杀请求进 MQ 队列，Consumer 按处理能力消费（保护数据库不被打崩）。3. 最终一致性：分布式事务（订单扣库存→MQ→积分增加，各系统独立处理）。4. 日志/数据流处理：业务日志 → Kafka → Flink/Spark 实时分析。', 'P0'),
(56, 3, '消息可靠性：生产 → Broker → 消费', '生产端：同步/异步发送 + 重试 + 确认回调。Broker 端：同步刷盘（每条消息 fsync）vs 异步刷盘、主从复制（同步 vs 异步）。消费端：手动 ACK（处理成功后确认）、消费重试（失败后重试 N 次进入死信队列）。可靠性等级：At Most Once（最多一次，可能丢）、At Least Once（至少一次，可能重复）、Exactly Once（精确一次，最理想但代价高）。', 'P1'),
(56, 4, '消息顺序性保证', '全局顺序：单 Partition/Queue + 单 Producer + 单 Consumer（性能差）。局部顺序：同一业务 ID（如订单 ID）路由到同一 Partition/Queue，同一 Partition 内消息有序。RocketMQ 的顺序消息：MessageQueueSelector 按业务 ID 选择 Queue，Consumer 端加锁保证单线程消费。Kafka：同一 Partition 内严格有序。', 'P1'),
(56, 5, '死信队列（DLQ）', '消息消费失败达到最大重试次数后，被移入死信队列。死信队列中的消息需人工处理或定时任务重新投递。作用：隔离无法处理的消息，不阻塞队列中的正常消息。RocketMQ 和 RabbitMQ 原生支持死信队列；Kafka 需通过消费者应用程序自行实现。', 'P2'),
(56, 6, 'RabbitMQ 的核心概念', 'Exchange（交换机）：接收消息并路由到 Queue（四种类型：Direct/Topic/Fanout/Headers）。Binding（绑定）：Exchange 和 Queue 之间的路由规则。Virtual Host（vHost）：虚拟主机，逻辑隔离。Connection（长连接）/ Channel（轻量连接，多路复用）。基于 AMQP 0-9-1 协议。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(56, NULL, 1, 1, 'Kafka 为什么吞吐量这么高？', 'Kafka 的高性能秘密', '顺序 IO + 零拷贝 + Page Cache', '三大技术：1. 顺序写磁盘：Kafka 将消息追加到 Partition 日志文件末尾（append-only），顺序 IO 比随机 IO 快几个数量级（磁盘顺序写可达 600MB/s）。2. 零拷贝（Zero-Copy）：使用 Linux sendfile 系统调用，数据从磁盘 → Page Cache → 网卡直接发送，不经过用户态内存，省去 2 次 CPU 拷贝。3. Page Cache 缓存：消息先写入 OS 的 Page Cache，读取时从 Page Cache 直接返回（内存级别速度），消费者追实时数据几乎不读磁盘。', 'medium'),
(56, NULL, 1, 2, '消息重复消费怎么解决？', '幂等性', '消费端做幂等处理', 'MQ 大多保证 At Least Once（可能重复），所以消费端必须做幂等处理：1. 数据库唯一键（insert 时用唯一键约束，重复消息 insert 失败 → 已处理过）。2. Redis 记录消费过的消息 ID（消费前 SETNX 消息 ID，成功则继续否则跳过）。3. 版本号/状态机（更新时检查版本号：UPDATE ... SET status=paid, version=version+1 WHERE version=oldVersion）。4. 业务本身天然幂等（如"设置用户状态为已激活"，多次设置结果相同）。结论：消息幂等是消费端的责任，不要依赖 MQ 的 Exactly Once。', 'medium'),
(56, NULL, 1, 3, '消息积压了怎么办？', '线上应急', '扩容消费者 + 临时措施', '应急步骤：1. 紧急增加 Consumer 实例数量（水平扩容消费者）。2. 临时写一个程序快速消费积压消息（跳过非关键处理，只做基本落库存档）。3. 检查消费者是否有代码问题（如数据库慢查询导致消费慢）。4. 长期方案：监控消费者积压（消费 Lag）、设置告警阈值、弹性扩容机制。RocketMQ 可增加 Queue（消费者并行度），Kafka 可增加 Partition（但需重新负载均衡）。', 'medium'),
(56, NULL, 1, 4, 'RocketMQ 的事务消息原理是什么？', '事务消息', '二阶段提交 (半消息 + 回调检查)', 'RocketMQ 事务消息流程：1. Producer 发送半消息（half message）到 Broker（此时 Consumer 看不见）。2. Producer 执行本地事务。3. 根据本地事务结果，Broker 将半消息 commit（Consumer 可见）或 rollback（消息删除）。4. 如果 Producer 挂了没反馈（半消息长时间未确认），Broker 定时回调 Producer 的 checkLocalTransaction 方法检查本地事务状态。这是"最终一致性"的实现：先发消息，再执行事务，回查兜底。', 'hard');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(56, 'RELATED_CONCEPT', 1, 'Kafka vs RocketMQ 架构深度对比', 'Kafka 的 Partition + ISR 机制 vs RocketMQ 的 CommitLog + ConsumeQueue 存储模型。前者追求极致吞吐，后者追求消息可靠性和功能完善。', '{"concept": "Kafka-vs-RocketMQ"}'),
(56, 'JDK_SOURCE', 2, 'Kafka 零拷贝实现', 'Kafka 通过 FileChannel.transferTo() 调用 Linux sendfile 系统调用实现零拷贝。数据路径：磁盘 → DMA → Page Cache → DMA → 网卡，完全不经过 CPU 拷贝。', '{"classPath": "org.apache.kafka.common.network.TransferableChannel"}'),
(56, 'RELATED_CONCEPT', 3, 'Pulsar：下一代消息队列', 'Apache Pulsar 存储计算分离架构：BookKeeper（存储层）+ Broker（计算层）。支持多租户、Geo-Replication，正在成为 Kafka 的有力竞争者。', '{"concept": "Apache-Pulsar"}'),
(56, 'REAL_WORLD', 4, 'RabbitMQ 的延迟队列实现', 'RabbitMQ 需要安装 rabbitmq_delayed_message_exchange 插件实现延迟队列。RocketMQ 原生支持延迟消息（18 个级别：1s/5s/10s/30s/1m...）。Kafka 社区版不支持，需要通过时间轮模拟。', '{"scenario": "Delayed-Queue"}'),
(56, 'RELATED_CONCEPT', 5, '事件驱动架构（EDA）与 MQ', 'MQ 是事件驱动架构的枢纽。从同步 RPC 到异步事件通知，通过 MQ 解耦发布者和订阅者，系统扩展性和韧性都得到提升。', '{"concept": "Event-Driven-Architecture"}');


-- ============================================================
-- 题目 56: TCP 三次握手与四次挥手 (solution_id=57)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(57, 1, '三次握手的过程与状态转移', '第一次：Client → Server SYN=1, seq=x（CLOSED → SYN-SENT）。第二次：Server → Client SYN=1, ACK=1, seq=y, ack=x+1（LISTEN → SYN-RCVD）。第三次：Client → Server ACK=1, seq=x+1, ack=y+1（SYN-SENT → ESTABLISHED, SYN-RCVD → ESTABLISHED）。每个步骤都对应明确的状态变化，理解状态转移是理解握手的关键。', 'P0'),
(57, 2, '为什么是三次握手而不是两次？', '两次握手的问题：TCP 是全双工通信，两次握手只能确认 Client 到 Server 的通路，无法确认 Server 到 Client 的通路。第三次握手确认了 Server 的发送能力和 Client 的接收能力。更重要的是：防止旧连接请求报文（SYN）在网络中滞留后突然到达 Server，Server 误以为新的连接请求而建立连接（浪费 Server 资源）。三次握手中，Client 确认了这是自己发起的连接才建立。', 'P0'),
(57, 3, '四次挥手的过程', '第一次：Active → Passive FIN=1, seq=u（ESTABLISHED → FIN-WAIT-1）。第二次：Passive → Active ACK=1, ack=u+1（ESTABLISHED → CLOSE-WAIT; Active: FIN-WAIT-1 → FIN-WAIT-2）。第三次：Passive → Active FIN=1, seq=v, ack=u+1（CLOSE-WAIT → LAST-ACK）。第四次：Active → Passive ACK=1, ack=v+1（FIN-WAIT-2 → TIME-WAIT; Passive: LAST-ACK → CLOSED）。Active 进入 TIME-WAIT 后等待 2MSL（Maximum Segment Lifetime，通常 60s）。', 'P0'),
(57, 4, 'TIME-WAIT 为什么是 2MSL？', '原因：1. 确保最后一个 ACK 能到达 Server（如果 ACK 丢了，Server 会重发 FIN，Client 重发 ACK，来回需要 2MSL）。2. 让本次连接的所有报文都在网络中消失，不会影响下一次相同四元组的连接。TIME-WAIT 过长 → 大量端口被占用，端口耗尽无法建立新连接。TIME-WAIT 过短 → 可能收到旧连接的延迟报文干扰新连接。', 'P1'),
(57, 5, 'CLOSE-WAIT 状态过多的排查', 'CLOSE-WAIT 说明 Server 收到了 Client 的 FIN，但 Server 还没调用 close() 发送自己的 FIN。原因：Server 代码中 Socket 没有正确关闭（通常是连接泄漏，没有在 finally 中 close）。堆积大量 CLOSE-WAIT 最终导致文件描述符耗尽。排查：netstat -an | grep CLOSE_WAIT 统计数量，定位到进程和应用代码。', 'P1'),
(57, 6, 'SYN Flood 攻击与防御', '攻击者发送大量 SYN 请求但不回应第三次握手 ACK，导致 Server 处于 SYN-RCVD 状态的半连接队列被填满，正常请求无法建立连接。防御：1. SYN Cookie（不维护半连接队列，将连接信息编码到 SYN-ACK 的序号中，收到 ACK 时解码验证）。2. 缩短 SYN Timeout 时间。3. 增大半连接队列容量（tcp_max_syn_backlog）。4. 防火墙/负载均衡过滤。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(57, NULL, 1, 1, '如果第三次握手 ACK 包丢了怎么办？', '丢包处理', 'Server 的重传机制', 'Server 在发出 SYN-ACK 后进入 SYN-RCVD 状态，如果没有收到 Client 的 ACK，Server 会启动超时重传机制：重发 SYN-ACK 包，重试次数由 tcp_synack_retries 控制（默认 5 次）。每次超时时间指数增长（1s, 2s, 4s, 8s, 16s...）。重试次数用完后，Server 认为连接建立失败，回收资源。Client 侧：发出 ACK 后就认为连接建立成功（进入 ESTABLISHED），如果 Client 立即发数据，Server 没收到 ACK 不认为连接已建立，会返回 RST 重置连接。', 'medium'),
(57, NULL, 1, 2, '四次挥手能不能变成三次？', '挥手次数', 'ACK 和 FIN 可以合并', '可以。在特定情况下：Server 收到 Client 的 FIN 后，如果 Server 也没有数据要发送了，可以把第二次的 ACK 和第三次的 FIN 合并成一次发送（ACK + FIN 同一个报文）。此时挥手变成三次：Client FIN → Server ACK+FIN → Client ACK。但是，如果 Server 有数据还没发完（需要先发完数据再发 FIN），ACK 和 FIN 就不能合并，必须是标准的四次挥手。', 'medium'),
(57, NULL, 1, 3, '服务端大量 TIME-WAIT 怎么解决？', 'TIME-WAIT 过多', '调整内核参数', '1. net.ipv4.tcp_tw_reuse = 1（允许将 TIME-WAIT 的端口重新用于新的客户端连接，针对发起方 Client，对 Server 作用有限）。2. net.ipv4.tcp_tw_recycle = 1（快速回收 TIME-WAIT，但 NAT 环境下可能导致连接失败，Linux 4.12 已移除此参数）。3. 减少 TIME-WAIT 时间（tcp_fin_timeout，默认 60s，不推荐修改）。4. 架构层面：用长连接代替短连接、HTTP Keep-Alive。5. Server 端 TIME-WAIT 多说明 Server 是主动关闭方，检查业务逻辑是否需要 Server 主动关闭。', 'medium'),
(57, NULL, 1, 4, 'TCP 握手为什么初始化序列号要随机？', '序列号安全', '防止序列号攻击', '如果初始序列号固定（如从 0 开始），攻击者可以预测下一个 TCP 连接的序列号，伪造 RST 包中断合法连接或伪造数据包注入连接（TCP 劫持）。随机 ISN 增加了预测难度。RFC 6528 建议使用基于时间戳和加密哈希的方法生成 ISN，防止序列号攻击。现代 Linux 内核默认使用随机 ISN。', 'hard');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(57, 'RELATED_PROBLEM', 1, 'HTTPS 加密原理与 TLS 握手', 'TCP 握手之后还有 TLS 握手，两者构成了 HTTPS 的完整连接建立过程。', '{"problemId": 57}'),
(57, 'RELATED_CONCEPT', 2, 'TCP 拥塞控制算法', '慢启动、拥塞避免、快重传、快恢复是 TCP 的核心算法。BBR（Google 提出）是新型拥塞控制算法，对高延迟/有损网络场景优化明显。', '{"concept": "TCP-Congestion-Control"}'),
(57, 'JDK_SOURCE', 3, 'Linux 内核 TCP 状态机', 'Linux 内核 net/ipv4/tcp.c 中定义了完整的 TCP 状态转移逻辑。tcp_rcv_state_process 函数根据当前状态和收到的报文决定下个状态和动作。', '{"classPath": "Linux:net/ipv4/tcp.c"}'),
(57, 'RELATED_CONCEPT', 4, 'TCP 粘包拆包与 Netty 的解决方案', 'TCP 是流式协议，没有消息边界。粘包（多条消息粘在一起）和拆包（一条消息被拆成多个包）需要应用层解决。Netty 提供了 LineBasedFrameDecoder、DelimiterBasedFrameDecoder、LengthFieldBasedFrameDecoder 等解决方案。', '{"concept": "TCP-Frame-Decoding"}'),
(57, 'REAL_WORLD', 5, 'HTTP/3 用 QUIC 替代 TCP', 'HTTP/3 基于 QUIC 协议（UDP 上实现可靠传输），0-RTT 建连（TLS 1.3 + 连接迁移），消除了 TCP 的队头阻塞问题。未来网络协议的发展趋势。', '{"scenario": "HTTP3-QUIC"}');


-- ============================================================
-- 题目 57: HTTPS 加密原理与 TLS 握手 (solution_id=58)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(58, 1, '混合加密：非对称 + 对称', '非对称加密（RSA/ECDHE）：用于身份验证和密钥交换，安全但慢。对称加密（AES-GCM/ChaCha20）：用于数据传输，快但双方需要共享密钥。TLS 的设计：握手阶段用非对称加密安全交换对称密钥，通信阶段用对称加密高效传输数据。结合了两者的优点。', 'P0'),
(58, 2, 'TLS 1.3 握手流程（1-RTT）', 'Client Hello（支持的密码套件 + 密钥共享）。Server Hello（选定的密码套件 + 密钥共享 + 证书）。Client 验证证书 → 计算会话密钥 → Finished（加密）。Server 计算会话密钥 → Finished（加密）。TLS 1.3 只需 1-RTT（TLS 1.2 需 2-RTT），且支持 0-RTT 恢复（重连场景 0 延迟）。', 'P0'),
(58, 3, '数字证书与证书链', '证书由 CA（证书颁发机构）签发，包含：域名、有效期、公钥、签发机构签名。证书链：Server 证书 → 中间 CA 证书 → 根 CA 证书（操作系统/浏览器预装信任）。验证过程：逐级验证签名 → 直到根证书（信任锚）。如果证书链中任何一级无效（过期/吊销/域名不匹配），浏览器显示"不安全"警告。', 'P1'),
(58, 4, 'ECDHE 密钥交换原理', 'TLS 1.3 首选 ECDHE（椭圆曲线 Diffie-Hellman Ephemeral）。双方各自生成临时公私钥对 → 交换公钥 → 各自用自己的私钥 + 对方的公钥计算出相同的对称密钥。Ephemeral = 临时密钥，每次连接生成不同的密钥，提供前向安全性（Forward Secrecy：即使长期私钥泄露，历史会话也无法解密）。RSA 密钥交换不支持前向安全性（已被 TLS 1.3 移除）。', 'P1'),
(58, 5, 'TLS 握手的安全性保证', '1. 身份验证：证书 + CA 体系验证 Server 身份（防中间人）。2. 机密性：对称加密保证数据不可窃读。3. 完整性：HMAC/AEAD 保证数据未被篡改。4. 前向安全性：ECDHE 保证历史会话不因私钥泄露而被解密。5. 重放保护：每个会话的随机数（Client Random + Server Random）防止重放攻击。', 'P1'),
(58, 6, 'HTTPS 的性能优化', '1. Session 恢复（Session ID / Session Ticket）：避免每次完整 TLS 握手。2. OCSP Stapling：Server 提前获取证书状态并"装订"到 TLS 握手中，避免 Client 实时查询 OCSP。3. HSTS（HTTP Strict Transport Security）：浏览器强制 HTTPS，避免 HTTP → HTTPS 重定向的额外 RTT。4. 证书优化：ECC 证书比 RSA 证书更小更快。5. TLS 1.3：减少握手次数，内置加密优化。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(58, NULL, 1, 1, 'HTTPS 一定能防中间人攻击吗？什么情况下会失效？', 'HTTPS 安全性边界', '证书体系是根基', '正常情况下 HTTPS 可以防中间人。失效场景：1. 用户安装了恶意根证书（如公司网络审计设备、某些"免费代理"工具），中间人可以签发任意域名的证书。2. 用户点击了浏览器的"继续访问不安全网站"（忽略了证书警告）。3. CA 被攻破（历史上 DigiNotar、Comodo 都出过问题），签发了伪造的证书。4. SSL Stripping 攻击：攻击者将 HTTPS 降级为 HTTP（需用 HSTS 防御）。5. 量子计算：未来量子计算机能破解 RSA/ECDH，需要用后量子密码学。', 'medium'),
(58, NULL, 1, 2, 'TLS 1.2 和 TLS 1.3 的主要区别？', 'TLS 版本演进', '更快、更安全、更简洁', '主要变化：1. 握手从 2-RTT 降到 1-RTT（去掉了一次往返）。2. 移除了不安全算法（RSA 密钥交换、RC4、3DES、SHA-1、CBC 模式等）。3. 只支持前向安全性算法（ECDHE + DHE）。4. 0-RTT 模式（重连场景零延迟）。5. 加密了证书部分（Server Hello 后续报文在 TLS 1.2 中明文，1.3 中加密）。6. 密码套件简化为三个部分（AEAD 加密算法 + HKDF 哈希算法），不再指定密钥交换和签名算法（由扩展字段指定）。', 'medium'),
(58, NULL, 1, 3, '证书的验证过程是怎样的？', '证书验证', '签发校验 + 过期校验 + 域名校验', '1. 验证证书签名：用上级 CA 公钥解密签名，比对哈希值。2. 验证证书有效期：当前时间在 notBefore 和 notAfter 之间。3. 验证域名：证书的 CN/SAN 字段是否包含访问的域名。4. 验证吊销状态：CRL（证书吊销列表）或 OCSP 查询。5. 逐级验证：Server 证书 → 中间 CA → 根 CA，直到根证书（系统预装的信任锚）。任何一步失败，整个验证失败。', 'easy'),
(58, NULL, 1, 4, '如何在 Spring Boot 中配置 HTTPS？', 'HTTPS 实践', '配置 SSL 证书', '1. 获取 SSL 证书（自签名或 CA 签发）。2. 配置 application.yml：server.ssl.key-store=classpath:keystore.p12, server.ssl.key-store-password=xxx, server.ssl.key-store-type=PKCS12。3. Spring Boot 自动配置 SslConnectorCustomizer 开启 HTTPS。4. 同时支持 HTTP+HTTPS 需要额外添加 HTTP Connector。5. 生产环境推荐用 Nginx/网关统一处理 HTTPS，后端服务用 HTTP（简化证书管理）。', 'easy');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(58, 'RELATED_PROBLEM', 1, '从输入 URL 到页面展示的完整过程', 'HTTPS 的 TLS 握手是 URL 加载流程中的核心环节之一。', '{"problemId": 58}'),
(58, 'RELATED_CONCEPT', 2, 'CA 证书体系与 Web PKI', 'CA/Browser Forum 制定了证书颁发和管理标准。Let''s Encrypt 提供了免费自动化证书。ACME 协议实现了证书自动续签。', '{"concept": "Web-PKI"}'),
(58, 'JDK_SOURCE', 3, 'Java 的 SSL/TLS 实现', 'JSSE（Java Secure Socket Extension）是 JDK 的 SSL/TLS 实现。SSLEngine 提供了非阻塞的 TLS 能力。Netty 的 SslHandler 底层使用 SSLEngine。', '{"classPath": "javax.net.ssl.SSLEngine"}'),
(58, 'RELATED_CONCEPT', 4, 'mTLS（双向 TLS）', '常规 TLS 只验证 Server 身份。mTLS 要求 Client 也出示证书验证身份，用于零信任安全架构和服务间通信加密（如 Istio 的 Service Mesh）。', '{"concept": "mTLS"}'),
(58, 'REAL_WORLD', 5, 'HTTPS 性能优化实战', 'Google、Facebook 等大厂的 HTTPS 优化实践：TLS 1.3 + ECC 证书 + Session Resumption + OCSP Stapling + HTTP/2 多路复用 + CDN 边缘节点。HTTPS 的额外开销在现代硬件和优化下可控制在 1% 以内。', '{"scenario": "HTTPS-Optimization"}');


-- ============================================================
-- 题目 58: 从输入 URL 到页面展示的完整过程 (solution_id=59)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(59, 1, '阶段一：DNS 解析（域名 → IP）', '浏览器缓存 → 操作系统 hosts 文件 → 本地 DNS 解析器 → 路由器缓存 → ISP DNS 服务器 → 根域名服务器 → 顶级域名服务器（.com）→ 权威 DNS 服务器。递归 + 迭代查询。DNS 预解析（<link rel="dns-prefetch">）提前解析，减少延迟。', 'P0'),
(59, 2, '阶段二：TCP 三次握手', 'Client SYN → Server SYN-ACK → Client ACK。建立双向通信通道。启用 TCP Fast Open（TFO）可在 SYN 包中携带数据，减少一次 RTT。', 'P0'),
(59, 3, '阶段三：TLS 握手（HTTPS）', 'TLS 1.2：2-RTT（Client Hello → Server Hello+Certificate → Client Key Exchange → Finished）。TLS 1.3：1-RTT。密钥交换（ECDHE）+ 身份验证（证书）+ 加密套件协商。', 'P0'),
(59, 4, '阶段四：HTTP 请求与响应', '浏览器构造 HTTP 请求（Method + Headers + Body）→ 发送到 Server → Server 处理请求（Web 服务器 → 应用服务器 → 数据库）→ 返回 HTTP 响应（状态码 + Headers + Body）。HTTP/1.1：每个请求一个 TCP 连接（Keep-Alive 复用）。HTTP/2：多路复用、Header 压缩（HPACK）、Server Push。HTTP/3：基于 QUIC（UDP），0-RTT 重连。', 'P0'),
(59, 5, '阶段五：浏览器解析与渲染', 'HTML 解析 → DOM 树。CSS 解析 → CSSOM 树。DOM + CSSOM → Render 树。Layout（布局计算）→ Paint（绘制）→ Composite（合成图层）。JS 执行：解析 → 编译 → 执行（可能阻塞 DOM 构建：async/defer 优化）。关键渲染路径优化：减少关键资源、减少关键字节、缩短关键路径长度。', 'P1'),
(59, 6, '阶段六：页面加载完成后', 'JS 执行：ajax/websocket 异步请求、事件绑定、DOM 操作。资源加载：图片、字体、视频懒加载（loading="lazy"）。交互响应：点击、滚动等事件处理。页面完全加载的标志：DOMContentLoaded（DOM 构建完成）→ load（所有资源加载完成）。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(59, NULL, 1, 1, 'DNS 解析具体用了什么协议？是 TCP 还是 UDP？', 'DNS 协议细节', '默认 UDP，但切换到 TCP 的场景', 'DNS 默认使用 UDP 53 端口（性能高，无连接开销）。切换到 TCP 的场景：1. DNS 响应超过 512 字节（UDP DNS 限制，超出则用 TCP 重新查询）。2. DNS 区域传输（AXFR/IXFR，大量数据传输）。3. DNSSEC 签名的 DNS 响应通常超过 512 字节。现代 DNS 支持 EDNS0 扩展（可协商更大的 UDP 包），减少 TCP 回退。加密 DNS 趋势：DoH（DNS over HTTPS，443 端口）、DoT（DNS over TLS，853 端口）。', 'medium'),
(59, NULL, 1, 2, '浏览器如何优化页面加载速度？', '前端性能优化', '缓存、预加载、压缩、CDN', '关键优化：1. 缓存：强缓存（Cache-Control: max-age）+ 协商缓存（ETag/Last-Modified）。2. 预加载：<link rel="preload"> 提前加载关键资源、<link rel="prefetch"> 预取下一个页面资源。3. 减少请求：CSS Sprite、Base64 inline 小图、HTTP/2 多路复用。4. 压缩：Gzip/Br 压缩文本资源、图片压缩（WebP/AVIF）。5. CDN：就近访问、减轻源站压力。6. 代码优化：Tree Shaking、Code Splitting、懒加载。', 'medium'),
(59, NULL, 1, 3, 'HTTP/1.1、HTTP/2、HTTP/3 的核心区别？', 'HTTP 版本对比', '队头阻塞、多路复用、QUIC', 'HTTP/1.1：文本协议，一个连接同时只能处理一个请求（队头阻塞）。HTTP/2：二进制分帧，多路复用（一个连接并发多个请求），Header 压缩（HPACK），Server Push。但仍用 TCP，存在 TCP 层面的队头阻塞（一个 TCP 包丢失，后续所有流的包都要等待重传）。HTTP/3：基于 QUIC（UDP），真正消除队头阻塞（QUIC 按流独立重传），0-RTT 连接恢复，连接迁移（切换网络不需要重新握手）。生产环境：HTTP/2 已广泛部署（Nginx/Apache/CDN 都支持），HTTP/3 逐渐推进。', 'medium'),
(59, NULL, 1, 4, '白屏时间和首屏时间如何优化？', '性能指标', 'FCP / LCP', '白屏时间（FCP, First Contentful Paint）：用户看到第一个内容的时间。优化：1. SSR（服务端渲染）直出 HTML。2. 内联关键 CSS（Critical CSS）。3. 减少 JS 阻塞（async/defer）。首屏时间（LCP, Largest Contentful Paint）：最大内容元素显示的时间。优化：1. 图片优化（压缩、CDN、预加载 LCP 图片）。2. 字体优化（font-display: swap）。3. 移除不必要的第三方脚本。核心：FCP < 1.8s, LCP < 2.5s（Google Web Vitals 标准）。', 'hard');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(59, 'RELATED_PROBLEM', 1, 'TCP 三次握手与四次挥手', 'URL 加载流程中的关键步骤。', '{"problemId": 56}'),
(59, 'RELATED_PROBLEM', 2, 'HTTPS 加密原理与 TLS 握手', 'HTTPS 场景下的安全握手。', '{"problemId": 57}'),
(59, 'RELATED_CONCEPT', 3, 'CDN 原理与缓存策略', 'CDN 通过智能 DNS 将请求调度到最近的边缘节点，加速静态资源和动态内容。边缘缓存、回源策略、缓存刷新等是 CDN 的核心技术。', '{"concept": "CDN"}'),
(59, 'REAL_WORLD', 4, 'Chrome DevTools Performance 面板', 'Performance 面板录制页面加载全过程：Network（资源加载时间线）、Frames（帧率）、Main（主线程执行）、Timings（FCP/LCP/DCL/Load）。是前端性能优化的核心工具。', '{"scenario": "DevTools-Performance"}'),
(59, 'RELATED_CONCEPT', 5, 'Service Worker 与 PWA', 'Service Worker 可拦截网络请求实现离线缓存、后台同步、推送通知。PWA（渐进式 Web 应用）使 Web 具有 Native 级别的体验。', '{"concept": "PWA"}');


-- ============================================================
-- 题目 59: 单例模式的 5 种实现方式 (solution_id=60)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(60, 1, '饿汉式：类加载时初始化', 'private static final Singleton INSTANCE = new Singleton(); 利用类加载机制的线程安全性，简单安全。缺点：无论是否用到都创建，可能浪费内存。适用于：对象不大、一定会用到的场景。', 'P0'),
(60, 2, 'DCL（双重检查锁定）', 'volatile + synchronized + 双重 null 检查。volatile 防止指令重排（new 操作不是原子的 → 分配内存/初始化/赋值引用可能被重排）。synchronized 保证单线程进入临界区。双重检查：第一次 null 检查避免不必要的加锁，第二次 null 检查保证只创建一次。JDK 5+ 才正常工作（volatile 语义完��）。', 'P0'),
(60, 3, '静态内部类：懒加载 + 线程安全', '私有静态内部类持有静态 final 实例。利用 JVM 类加载的懒加载特性：Holder 类在 getInstance() 首次调用时才被加载，且类加载是线程安全的。无需显式加锁，代码最简洁。是 Effective Java 推荐的实现方式。', 'P0'),
(60, 4, '枚举（推荐最佳实现）', 'public enum Singleton { INSTANCE; }。JVM 保证枚举的实例化是线程安全的，且枚举天然防止反射攻击（Constructor.newInstance 中对枚举类型抛异常）和序列化破坏（枚举的序列化机制保证单例）。是 Effective Java 作者 Joshua Bloch 推荐的最佳单例实现。', 'P1'),
(60, 5, '容器式单例（Spring 方式）', 'Spring 容器的 singleton Bean 是通过 ConcurrentHashMap 缓存实现的单例。不是经典的单例模式，但提供了"按 key 获取唯一实例"的效果。Spring 的 singleton 默认注册表中只有一个实例，但可以被覆盖。', 'P1'),
(60, 6, '破坏单例的方式与防御', '1. 反射：setAccessible(true) 调用私有构造器 → 防御：构造器中判断实例已存在则抛异常。2. 序列化：反序列化时会创建新实例 → 防御：添加 readResolve() 方法返回 INSTANCE。3. 克隆：重写 clone() 方法抛异常。4. 多 ClassLoader：不同 ClassLoader 加载的类互相隔离 → 防御：枚举（JVM 保证全局唯一）。枚举方式天然防反射和防序列化破坏。', 'P1');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(60, NULL, 1, 1, 'DCL 为什么必须用 volatile？不用会怎样？', 'DCL 的核心问题', '指令重排导致半初始化对象', 'new Singleton() 分为三步：1. 分配内存。2. 执行构造方法初始化对象。3. 将引用指向内存地址。步骤 2 和 3 可能被重排（无数据依赖）。如果发生重排：线程 A 执行了 1 → 3（没执行 2），线程 B 第一次检查发现 instance != null（因为步骤 3 已执行），直接返回 instance → 拿到未初始化的对象。volatile 在写之后插入 StoreLoad 屏障，禁止 2 和 3 重排，保证其他线程看到的实例是完整初始化的。', 'medium'),
(60, NULL, 1, 2, '静态内部类 vs DCL 怎么选？', '两种懒汉式对比', '静态内部类更简洁，DCL 更灵活', '静态内部类：代码最简洁，利用类加载机制，无需 volatile+synchronized。适合大多数场景。DCL：更灵活（可以在 getInstance 中传参来初始化不同实例），但代码更复杂。推荐：无特殊需求用静态内部类；需要传参构造用 DCL。两者都是懒加载 + 线程安全的可靠方案。还有要注意：静态内部类不能阻止反射破坏，DCL 也不能（需额外处理）。枚举可以天然防护。', 'easy'),
(60, NULL, 1, 3, '为什么枚举是最佳单例实现？', '枚举的优势', '防反射 + 防序列化 + 简洁', '1. 线程安全：JVM 保证枚举类的初始化是线程安全的（<clinit> 方法）。2. 防反射：Constructor.newInstance 明确对枚举类型抛 IllegalArgumentException。3. 防序列化破坏：ObjectInputStream 对枚举做特殊处理，反序列化返回的是枚举常量单例，不是新对象。4. 代码极简：public enum Singleton { INSTANCE; } 一个分号搞定。5. 无偿提供：序列化接口（Comparable + Serializable）和 toString/hashCode 等。唯一缺点：无法懒加载（枚举在类加载时就初始化，不是延迟初始化），不支持继承。', 'medium'),
(60, NULL, 1, 4, '单例模式在实际项目中有哪些典型应用？', '单例的实战', '配置管理、连接池、日志', '1. 配置管理类（读取 application.yml 单例）。2. 数据库连接池（Druid DataSource 全局唯一）。3. 线程池（项目共享一个线程池实例）。4. 日志 Logger（通常每个类一个 Logger，但 LoggerFactory 是单例）。5. Spring 的 Bean 默认就是单例。6. 缓存管理器（Guava Cache Manager）。注意：单例有状态时要小心线程安全问题。大部分应用中，Spring IOC 容器已经接管了"单例"管理，无需手写单例。', 'easy');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(60, 'RELATED_PROBLEM', 1, 'Spring 中用到的设计模式', 'Spring 的 singleton Bean 是单例模式在框架层面的应用，与经典单例模式对比可加深理解。', '{"problemId": 48}'),
(60, 'JDK_SOURCE', 2, 'JDK 中的单例：Runtime 类', 'Runtime.getRuntime() 是典型的饿汉式单例。每个 JVM 只有一个 Runtime 实例，用于进程管理和系统资源访问。', '{"classPath": "java.lang.Runtime"}'),
(60, 'RELATED_CONCEPT', 3, '单例的替代：依赖注入（DI）', '单例模式在单元测试中难以 mock。DI 容器（如 Spring）通过注入管理单例，可以轻松替换为测试实例。所以现代 Java 开发中，DI 已大量替代了手写单例。', '{"concept": "DI-vs-Singleton"}'),
(60, 'RELATED_PROBLEM', 4, 'volatile 关键字的原理与使用场景', 'DCL 中的 volatile 是防止指令重排的关键，理解 volatile 的内存语义是理解 DCL 的前提。', '{"problemId": 12}'),
(60, 'REAL_WORLD', 5, 'OSGi 中的单例问题', 'OSGi 模块化系统中，每个 Bundle 有独立的 ClassLoader，同一类的"单例"在不同 Bundle 中是不同的实例。这导致传统单例模式在 OSGi 中失效，需用服务注册替代。', '{"scenario": "OSGi-Singleton"}');


-- ============================================================
-- 题目 60: 代理模式：JDK 动态代理 vs CGLIB (solution_id=61)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(61, 1, 'JDK 动态代理：基于接口', 'Proxy.newProxyInstance(ClassLoader, interfaces, InvocationHandler)。运行时动态生成实现指定接口的代理类（$Proxy0），继承 Proxy 类。所有方法调用转发给 InvocationHandler.invoke。要求目标类必须实现至少一个接口。生成的代理类是 final 的（不能再被继承）。', 'P0'),
(61, 2, 'CGLIB：基于继承', 'Enhancer.create(Class, Callback)。通过 ASM 字节码操作动态生成目标类的子类。所有非 final 方法被重写，方法调用时触发 MethodInterceptor.intercept。不需要接口，但无法代理 final 类和方法。原理：在子类中调用 super.method() 调用父类原方法，前后插入增强逻辑。', 'P0'),
(61, 3, '代理的本质：拦截 + 增强', '代理模式 = 创建一个代理对象，控制对目标对象的访问。静态代理：手动写代理类（编译时确定）。动态代理：运行时动态生成代理类（反射/字节码）。两者都遵循"代理对象和目标对象实现同一接口/继承同一父类"的原则。Java 代理的核心价值是"在不修改目标类的前提下添加横切关注点"（日志、事务、权限）。', 'P1'),
(61, 4, '性能对比：创建 vs 执行', '代理创建速度：JDK 动态代理 > CGLIB（JDK 只需生成接口实现，CGLIB 需要字节码生成和类加载）。代理执行速度：CGLIB > JDK 动态代理（CGLIB 通过类似直接调用的方式，JDK 通过反射 Method.invoke）。但 JDK 7+ 的反射优化（MethodHandle + inflation）大幅缩小了差距，现代 JVM 下两者差距可忽略。', 'P1'),
(61, 5, 'Spring 的选择策略', 'Spring AOP 的默认行为（Spring Boot 2.x+）：proxyTargetClass=true，默认使用 CGLIB。原因：CGLIB 不要求接口，使用更灵活。如果 proxyTargetClass=false（或 Spring 早期版本）：目标有接口 → JDK，无接口 → CGLIB。', 'P1'),
(61, 6, 'CGLIB 的注意事项', '1. 代理类不能是 final。2. 代理方法不能是 final/private。3. 目标类的构造函数会被调用两次（CGLIB 生成子类时，子类构造函数隐式调用 super()，Enhancer 创建实例时又通过 Objenesis 绕过构造函数创建一次 → 实际上 Spring 通过 Objenesis 解决了这个问题）。4. CGLIB 在 JDK 17+ 中可能遇到模块系统限制（需要 --add-opens）。5. 包访问级别的代理类不能跨包调用重写的 protected 方法。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(61, NULL, 1, 1, 'JDK 动态代理生成的 $Proxy0 类到底是什么样的？', 'JDK 代理类的内部结构', 'ProxyGenerator 生成的字节码', '$Proxy0 extends java.lang.reflect.Proxy implements TargetInterface。所有接口方法实现统一调用 InvocationHandler.invoke：super.h.invoke(this, m3, (Object[])null)（m3 是缓存的方法引用）。还包含 equals/hashCode/toString。可以通过 System.getProperties().put("jdk.proxy.ProxyGenerator.saveGeneratedFiles", "true") 将生成的代理类字节码保存到磁盘，反编译查看。', 'medium'),
(61, NULL, 1, 2, '如果目标类实现了多个接口，JDK 代理能代理所有接口的方法吗？', '多接口代理', '可以，但代理对象不是目标类的实例', '可以。JDK 动态代理生成的代理类实现了所有接口（$Proxy0 implements A, B, C）。所有接口的方法都会被代理。但代理对象不是目标类 Target 的实例（它是 Proxy 的子类），不能强制转换为 Target。这就是 JDK 代理最大的限制：目标类必须通过接口暴露，调用方必须依赖接口编程。这也是为什么 Spring 推荐接口编程——方便 AOP 代理。', 'medium'),
(61, NULL, 1, 3, 'CGLIB 代理为什么不能代理 final 方法和 final 类？', 'CGLIB 的限制', 'final 阻止继承', 'CGLIB 通过生成子类来代理。final 类不能被继承，因此无法生成子类 → 无法代理。final 方法不能在子类中被重写，因此无法拦截 final 方法的调用 → 这些方法不会被代理。static 方法也不能被代理（static 方法属于类，不属于实例）。private 方法也不能被代理（子类看不到 private 方法，无法重写）。结论：需要 AOP 的方法应避免 final/static/private 修饰。', 'easy'),
(61, NULL, 1, 4, '有没有办法在 JDK 代理和 CGLIB 之间做出最优选择？', '代理选型实战', '接口存在用 JDK，否则用 CGLIB', 'Spring 的自动选择策略已经是最佳实践。需要注意的场景：1. Spring AOP 自调用不生效时，可能需要 CGLIB（AopContext.currentProxy()）。2. JDK 17+ 的模块化限制 → 用 JDK 代理更省心（无需 --add-opens）。3. 内存敏感场景 → JDK 代理更轻量（不生成字节码、不加载新类）。4. 大量创建代理的场景 → JDK 代理创建更快。一般业务开发中两者差异不大，Spring Boot 默认 CGLIB 足够。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(61, 'RELATED_PROBLEM', 1, 'Spring AOP 原理与动态代理', 'Spring AOP 是代理模式在框架中最核心的应用，JDK 和 CGLIB 是 AOP 的两种底层实现。', '{"problemId": 42}'),
(61, 'JDK_SOURCE', 2, 'ProxyGenerator.generateClassFile 源码', 'ProxyGenerator 在 java.lang.reflect 包中，generateClassFile 生成代理类的字节码。关键方法：generateConstructor（生成带 InvocationHandler 参数的构造器）、generateMethod（生成接口方法的代理实现）。', '{"classPath": "java.lang.reflect.ProxyGenerator", "keyMethod": "generateClassFile()"}'),
(61, 'RELATED_CONCEPT', 3, 'AspectJ 编译时织入 vs 代理', 'AspectJ 不是代理，而是修改目标类的字节码（编译时/类加载时织入）。无需生成代理类，性能更高，也无 final/this 调用等限制。Spring AOP 用代理，AspectJ 用织入，是不同的 AOP 实现策略。', '{"concept": "AspectJ-Weaving"}'),
(61, 'REAL_WORLD', 4, 'MyBatis Mapper 接口的代理', 'MyBatis 的 MapperProxy 用 JDK 动态代理将接口方法映射为 SQL 执行。所有 Mapper 接口都是 JDK 代理对象（$Proxy 实例）。这是理解 JDK 动态代理的最佳实战案例。', '{"scenario": "MyBatis-MapperProxy"}'),
(61, 'RELATED_PROBLEM', 5, 'Spring 中用到的设计模式', '代理模式是 Spring AOP 的基础，也是 Spring 框架中最重要的设计模式之一。', '{"problemId": 48}');


-- ============================================================
-- 题目 61: 策略模式与工厂模式的配合 (solution_id=62)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(62, 1, '策略模式：定义算法族，分别封装，可互换', '定义策略接口（Strategy Interface），多个具体策略实现该接口。上下文（Context）持有策略引用，调用策略方法。客户端可以动态切换策略，无需修改代码。核心思想：将"变化的部分"（算法）与"不变的部分"（流程）分离，符合开闭原则。', 'P0'),
(62, 2, '工厂模式：创建策略对象的工厂', '策略模式需要"选择合适的策略"。工厂模式负责根据条件创建/获取对应的策略实例。组合方式：1. 简单工厂：根据参数 switch/if-else 返回策略。2. Map 注册工厂：@Autowired Map<String, Strategy>，Spring 自动注入所有策略实现，key 为 Bean 名。3. 策略自身注册：策略在构造时注册到工厂的 Map 中。', 'P0'),
(62, 3, '经典组合写法：接口 + Map 自动注入', 'Spring 中最佳实践：定义策略接口 PayStrategy，每个支付方式一个实现（AliPayStrategy、WeChatStrategy），通过 @Component 注册为 Bean。使用方：@Autowired Map<String, PayStrategy> 或 List<PayStrategy>，Spring 自动将接口的所有实现注入。调用：strategyMap.get(payType).pay(amount)。完全消除了 if-else，新增策略只需加一个类，符合开闭原则。', 'P0'),
(62, 4, '消除 if-else 是核心价值', '传统写法：if (type == ALI) { ... } else if (type == WX) { ... } else if (type == UNION) { ... }。违反开闭原则：新增支付方式需要修改 if-else 逻辑。策略+工厂组合：新增策略只需加一个类实现接口并注册，原有代码零修改。大量 if-else 或 switch 往往是重构为策略模式的信号。', 'P1'),
(62, 5, '策略模式在 JDK 中的应用', '1. Comparator 接口：Collections.sort(list, comparator)，不同 Comparator 实现就是不同的排序策略。2. ThreadPoolExecutor 的 RejectedExecutionHandler：四种拒绝策略（AbortPolicy/CallerRunsPolicy/DiscardPolicy/DiscardOldestPolicy）。3. FileFilter / FilenameFilter：文件过滤策略。', 'P1'),
(62, 6, '策略 + 工厂 + 模板方法的组合', '复杂场景下三者组合：策略接口定义"做什么"（付款），模板方法定义"怎么做"（参数校验 → 风控检查 → 扣款 → 通知 → 日志），工厂选择具体策略。模板方法定义流程骨架，策略提供流程中某些步骤的具体实现。这种组合在支付系统、审批流程、数据导出等场景非常常见。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(62, NULL, 1, 1, '策略模式和工厂模式有什么区别？经常被一起提起但容易混淆', '两个模式的区别', '一个是行为模式，一个是创建模式', '策略模式是行为模式：关注"如何选择算法"，封装可互换的算法族。工厂模式是创建模式：关注"如何创建对象"，封装对象创建逻辑。策略模式中"选择策略"这一步通常需要工厂模式配合。但两者的职责明确不同：工厂只管创建，策略只管执行。组合后：工厂根据条件创建正确的策略实例 → 客户端调用策略的算法方法。简单说：工厂给对象，策略用对象。', 'easy'),
(62, NULL, 1, 2, '如果策略实现类有几百个，Map 自动注入会有什么问题？', '大量策略的优化', '按需加载 + 策略分组', '1. 内存问题：几百个策略 Bean 都在内存中（但通常没问题，几百个类的实例总大小也不过几 MB）。2. 启动慢：Spring 启动时创建所有策略 Bean。优化：@Lazy 注解延迟加载策略（用到才初始化）。3. 策略分组：不同业务使用不同策略接口（不要所有策略堆一个 Map 中）。4. 外部化配置：将策略映射关系配置在数据库/配置文件中，策略工厂从配置读取选择逻辑。5. 策略路由表：策略工厂维护一个路由表（数据库配置 → 策略Bean），而不是简单的 Map。', 'medium'),
(62, NULL, 1, 3, '在策略模式中，如果策略需要不同的参数怎么办？', '策略参数统一', '参数提取到上下文对象', '不同策略需要不同参数时：1. 策略接口方法参数设计为统一的 Context 对象（Map 或 DTO），各策略从 Context 中取自己需要的参数。2. 策略接口加 supports(Context) 方法，判断条件前置到"选策略"阶段。3. 使用建造者模式构建 Context 对象。核心原则：策略接口的方法签名应该统一（不能因为参数不同搞成不同签名），参数差异封装在 Context 中。', 'medium'),
(62, NULL, 1, 4, 'Spring 的 @Autowired Map<String, Strategy> 是怎么实现的？', 'Spring 注入原理', '按类型注入所有实现', '@Autowired 默认按类型注入。当注入的类型是 Map<String, Strategy> 时，Spring 会查找所有 Strategy 类型的 Bean，将其 Bean 名作为 key、实例作为 value 构造一个 Map。这实际上是 Spring 的依赖注入特性（不是所有 DI 框架都支持 Map 注入）。当注入类型是 List<Strategy> 时，Spring 注入所有实现的列表。这是策略模式在 Spring 中的天然支持，实用且优雅。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(62, 'RELATED_PROBLEM', 1, 'Spring 中用到的设计模式', '策略+工厂是 Spring 框架中广泛使用的模式组合（如资源加载策略、Bean 实例化策略）。', '{"problemId": 48}'),
(62, 'RELATED_PROBLEM', 2, '单例模式的 5 种实现方式', '策略对象通常是无状态的单例（Spring 中默认 singleton），多个策略共用一个实例。', '{"problemId": 59}'),
(62, 'JDK_SOURCE', 3, 'Comparator 接口：JDK 中的策略模式', 'Collections.sort(list, comparator) 中，comparator 参数定义了排序策略。不同的 Comparator 实现（自然排序/自定义排序/链式排序）就是不同的策略。', '{"classPath": "java.util.Comparator"}'),
(62, 'RELATED_CONCEPT', 4, '责任链模式 vs 策略模式', '责任链：多个处理器依次处理请求（有一个处理成功就停止）。策略：多个算法选择一个执行（互斥）。两者常被混淆：责任链是"流水线"，策略是"选择器"。审批流程用责任链，支付方式用策略。', '{"concept": "Chain-of-Responsibility"}'),
(62, 'REAL_WORLD', 5, '电商促销系统中的策略模式', '满减策略、折扣策略、赠品策略、优惠券策略...每种促销是一个策略实现。策略工厂根据用户选择/自动匹配选择策略。新增促销类型只需加一个类，不改核心逻辑。这是策略+工厂在电商中的经典应用。', '{"scenario": "Promotion-Strategy"}');

-- Batch 6 完成
SELECT 'Batch 6: 题目 51-61 (11道题) 补全完成' AS result;
