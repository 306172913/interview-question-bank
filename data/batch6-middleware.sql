USE interview_question_bank;

-- ============================
-- BATCH 6: 中间件 + 网络 + 设计模式 (12题)
-- ============================

-- Redis: 1-4
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('Redis 五种数据结构与应用场景', '# Redis 数据结构\n\n## 核心考点\n1. String：缓存对象、分布式锁、计数器\n2. List：消息队列（LPUSH/BRPOP）、最新列表\n3. Set：标签、共同好友、随机抽奖\n4. ZSet：排行榜、延迟队列（score=时间戳）\n5. Hash：对象缓存、购物车\n6. 底层实现：SDS、ziplist、listpack、skiplist、hashtable\n\n## 期望回答时长\n5-7 分钟', 'Medium', 4, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='Redis 数据结构'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# Redis 数据结构\n\n| 结构 | 操作 | 应用 | 底层 |\n|------|------|------|------|\n| String | SET/GET/INCR | 缓存、分布式锁 | SDS |\n| List | LPUSH/RPOP | 消息队列 | quicklist |\n| Set | SADD/SINTER | 标签、共同好友 | hashtable |\n| ZSet | ZADD/ZRANGE | 排行榜 | skiplist + hashtable |\n| Hash | HSET/HGET | 对象存储 | listpack + hashtable |\n\n**ZSet 底层是跳表**：多层链表，每层概率上升。平均 O(log n)，最坏 O(n)。比红黑树实现简单、范围查询更高效。', 'Redis', '-', '-', 'general', 0);


INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('Redis 缓存穿透、击穿、雪崩', '# Redis 缓存三大问题\n\n## 核心考点\n1. 缓存穿透：查不存在的数据 → 布隆过滤器 / 缓存空值\n2. 缓存击穿：热点 key 过期 → 互斥锁 / 逻辑过期\n3. 缓存雪崩：大量 key 同时过期 → 随机 TTL / 多级缓存 / 限流\n\n## 期望回答时长\n4-6 分钟', 'Medium', 4, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='Redis 缓存策略'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# 缓存三大问题\n\n| 问题 | 现象 | 解决 |\n|------|------|------|\n| 穿透 | 请求不存在的数据，缓存和 DB 都没有 | 布隆过滤器 / 缓存空值 + 短 TTL |\n| 击穿 | 热点 key 过期瞬间大量请求打到 DB | 分布式锁（setnx）/ 永不过期逻辑续期 |\n| 雪崩 | 大量 key 同时过期或 Redis 宕机 | TTL 加随机值 / 主从+哨兵 / 多级缓存 |\n\n**布隆过滤器**：一种概率型数据结构，不存在 → 100% 不存在；存在 → 可能误判。空间效率极高（亿级数据只需几百 MB）。', 'Redis', '-', '-', 'general', 0);


INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('Redis 持久化：RDB vs AOF', '# Redis 持久化\n\n## 核心考点\n1. RDB（快照）：save/bgsave，全量，恢复快\n2. AOF（追加日志）：每条写命令记录，更安全\n3. AOF rewrite 流程\n4. Redis 7.0 引入的 RDB+AOF 混合模式\n5. 生产环境通常 RDB + AOF 同时开启\n\n## 期望回答时长\n4-5 分钟', 'Medium', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='Redis 缓存策略'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# 持久化\n\n| 维度 | RDB | AOF |\n|------|-----|-----|\n| 原理 | 定期 fork 子进程 dump 全量 | 每条写命令追加到日志 |\n| 文件大小 | 小 | 大 |\n| 恢复速度 | 快 | 慢（重放命令） |\n| 数据安全 | 可能丢几分钟数据 | 最多丢 1 秒 |\n| fork 阻塞 | 是（大数据量时） | 否 |\n\n**混合持久化（7.0+）**：RDB 作为基础 + AOF 记录增量，兼具恢复速度和数据安全性。', 'Redis', '-', '-', 'general', 0);


INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('Redis 分布式锁实现', '# Redis 分布式锁\n\n## 核心考点\n1. 基础：SET key value NX EX timeout（原子操作）\n2. value 用唯一标识（UUID），防止误删别人的锁\n3. RedLock 算法（Redisson 实现）\n4. 看门狗（Watch Dog）自动续期\n5. 与 ZK 分布式锁对比\n\n## 期望回答时长\n4-5 分钟', 'Medium', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='Redis 缓存策略'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# Redis 分布式锁\n\n```java\n// 1. 基础版（错误示范 — 不是原子操作）\n// setnx key value  // 加锁\n// expire key 30    // 设过期（非原子！可能 setnx 后崩溃）\n\n// 2. 正确版\nSET lock_key uuid NX EX 30  // 加锁+过期一起，原子\n\n// 解锁：Lua 脚本保证"检查归属+删除"的原子性\nif redis.call("get", KEYS[1]) == ARGV[1] then\n    return redis.call("del", KEYS[1])\nend\n```\n\n**Redisson 的看门狗**：如果设置了自动续期，Redisson 会启动后台线程每 10 秒续期 30 秒，直到业务执行完毕。', 'Java', '-', '-', 'general', 0);


-- 消息队列
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('消息队列的使用场景与选型', '# 消息队列\n\n## 核心考点\n1. 四大场景：异步处理、削峰填谷、解耦、日志/数据同步\n2. 三大主流：Kafka（大数据/流计算）、RocketMQ（金融/事务消息）、RabbitMQ（通用/低延迟）\n3. 消息可靠投递：生产端确认、Broker 持久化、消费端手动 ACK\n4. 消息重复消费的幂等处理：数据库唯一键、Redis setnx\n\n## 期望回答时长\n5-6 分钟', 'Medium', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='消息队列'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# 消息队列\n\n| 维度 | Kafka | RocketMQ | RabbitMQ |\n|------|-------|----------|----------|\n| 吞吐量 | 百万级 | 十万级 | 万级 |\n| 延迟 | ms 级 | ms 级 | μs 级 |\n| 事务消息 | 不支持 | ✓ 支持 | 不支持 |\n| 适用 | 大数据/埋点 | 电商/金融 | 通用/微服务 |\n\n**消费幂等**：数据库唯一约束、Redis setnx、业务状态机（已处理则跳过）。', 'Java', '-', '-', 'general', 0);


-- 网络
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('TCP 三次握手与四次挥手', '# TCP 连接管理\n\n## 核心考点\n1. 三次握手为什么不是两次？防止历史连接\n2. 四次挥手为什么是四次？因为 TCP 是全双工的\n3. TIME_WAIT 为什么是 2MSL？保证最后一个 ACK 送达\n4. SYN Flood 攻击与防御：SYN Cookie\n\n## 期望回答时长\n5-7 分钟', 'Medium', 4, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='TCP/IP'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# TCP 握手与挥手\n\n## 1. 三次握手\n\n```\nClient                    Server\nSYN(seq=x)        →       \n                 ←       SYN+ACK(seq=y,ack=x+1)\nACK(seq=x+1,ack=y+1) →\n```\n\n**为什么不是两次？** 防止旧的 SYN 包建立无效连接。如果只有两次，客户端收到 SYN+ACK 就 Established，但可能是一个历史 SYN 触发的不必要连接。\n\n## 2. 四次挥手\n\n```\nClient                    Server\nFIN(seq=u)        →       \n                 ←       ACK(ack=u+1)    [半关闭：Client→Server 已断]\n                 ←       FIN(seq=v)      [Server 数据发完]\nACK(seq=u+1,ack=v+1) →                    [等待 2MSL]\n```\n\n**TIME_WAIT 2MSL**：1MSL 给最后一个 ACK 丢失后 Server 重传 FIN 的时间，再 1MSL 让重传的 FIN 被确认。', 'Network', '-', '-', 'general', 0);


INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('HTTPS 加密原理与 TLS 握手', '# HTTPS 加密原理\n\n## 核心考点\n1. 混合加密：非对称加密（交换密钥）+ 对称加密（传输数据）\n2. TLS 1.3 握手流程（1-RTT）\n3. 数字证书与 CA 信任链\n4. 中间人攻击（MITM）的防御\n\n## 期望回答时长\n4-5 分钟', 'Medium', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='HTTP/HTTPS'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# HTTPS / TLS 1.3\n\n## 1. 为什么用混合加密？\n\n- **非对称加密（RSA/ECDHE）**：安全但慢（百倍差距）。用于交换对称密钥。\n- **对称加密（AES-GCM）**：快。用于加密实际数据传输。\n\n## 2. TLS 1.3 握手（1-RTT）\n\n```\nClient → ClientHello（支持的密码套件 + 密钥协商参数）\nServer → ServerHello（选定密码套件 + 参数） + 加密证书 + 加密 Finished\nClient → 加密 Finished\n开始加密通信\n```\n\nTLS 1.3 砍掉了不安全的 RSA 密钥交换，只保留 ECDHE（前向安全）。', 'Network', '-', '-', 'general', 0);


INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('从输入 URL 到页面展示的完整过程', '# 浏览器输入 URL 后发生了什么\n\n## 核心考点\n1. DNS 解析（递归 + 迭代）→ IP 地址\n2. TCP 三次握手（HTTPS 加 TLS 握手）\n3. HTTP 请求 → 服务器处理 → 响应\n4. 浏览器解析 HTML → CSSOM → Render Tree → Layout → Paint\n5. 合成（Composite）\n\n## 期望回答时长\n5-7 分钟', 'Medium', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) SELECT @p_id, id FROM t_tag WHERE name IN ('TCP/IP', 'HTTP/HTTPS');

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# URL 到页面\n\n```\n① DNS 解析：域名 → IP（本地缓存 → 路由器缓存 → ISP DNS → 根域名服务器）\n② TCP 三次握手\n③ TLS 握手（HTTPS）\n④ HTTP 请求\n⑤ 服务器处理（Nginx 反向代理 → 业务服务）\n⑥ HTTP 响应\n⑦ 浏览器解析：HTML → DOM Tree；CSS → CSSOM → 合并 → Render Tree\n⑧ Layout（计算位置）→ Paint（绘制）→ Composite（合成图层）\n⑨ 页面展示\n```\n\nDNS 有 CDN 优化（智能 DNS 返回最近的 CDN 节点 IP）、HTTP 有缓存策略（强缓存/协商缓存）。', 'Network', '-', '-', 'general', 0);


-- 设计模式
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('单例模式的 5 种实现方式', '# 单例模式\n\n## 核心考点\n1. 饿汉式：类加载时创建（线程安全，但可能浪费内存）\n2. 懒汉式：双层检查锁定（DCL）+ volatile\n3. 静态内部类：利用类加载机制保证线程安全 + 懒加载\n4. 枚举：最简单，反射安全，序列化安全（Effective Java 推荐）\n5. 破坏单例的方式：反射、序列化、克隆\n\n## 期望回答时长\n4-5 分钟', 'Easy', 4, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='单例模式'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# 单例模式\n\n```java\n// 1. DCL（推荐，线程安全 + 懒加载）\npublic class Singleton {\n    private static volatile Singleton instance;\n    private Singleton() {}\n    public static Singleton getInstance() {\n        if (instance == null) {\n            synchronized (Singleton.class) {\n                if (instance == null) instance = new Singleton();\n            }\n        }\n        return instance;\n    }\n}\n\n// 2. 静态内部类（推荐，利用类加载机制）\npublic class Singleton {\n    private Singleton() {}\n    private static class Holder {\n        static final Singleton INSTANCE = new Singleton();\n    }\n    public static Singleton getInstance() { return Holder.INSTANCE; }\n}\n\n// 3. 枚举（最佳，防止反射/序列化攻击）\npublic enum Singleton {\n    INSTANCE;\n    public void doSomething() { }\n}\n```', 'Java', '-', '-', 'general', 0);


INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('代理模式：JDK 动态代理 vs CGLIB', '# 代理模式\n\n## 核心考点\n1. 静态代理：实现同一接口，编译时确定\n2. JDK 动态代理：运行时生成代理类，基于接口\n3. CGLIB：运行时生成子类，基于继承\n4. Spring AOP 对两种代理的选择规则\n\n## 期望回答时长\n4-5 分钟', 'Medium', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='代理模式'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# 代理模式\n\n```java\n// JDK 动态代理\nclass MyInvocationHandler implements InvocationHandler {\n    Object target;\n    public Object invoke(Object proxy, Method method, Object[] args) {\n        System.out.println("Before");\n        Object result = method.invoke(target, args);\n        System.out.println("After");\n        return result;\n    }\n}\nMyInterface proxy = (MyInterface) Proxy.newProxyInstance(\n    loader, new Class[]{MyInterface.class}, handler);\n\n// CGLIB（Spring 中通过 Enhancer）\nEnhancer enhancer = new Enhancer();\nenhancer.setSuperclass(TargetClass.class);\nenhancer.setCallback(new MethodInterceptor() {\n    public Object intercept(Object obj, Method m, Object[] args, MethodProxy proxy) {\n        return proxy.invokeSuper(obj, args);\n    }\n});\n```\n\nJDK 代理创建快、调用稍慢（反射）；CGLIB 创建慢、调用快。', 'Java', '-', '-', 'general', 0);


INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('策略模式与工厂模式的配合', '# 策略模式\n\n## 核心考点\n1. 策略模式：定义算法族，分别封装，可互相替换\n2. 与工厂模式配合消除 if-else\n3. Spring 中自动注入所有策略实现（List<Strategy>）\n4. 责任链模式 vs 策略模式\n\n## 期望回答时长\n3-4 分钟', 'Easy', 2, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) SELECT @p_id, id FROM t_tag WHERE name IN ('工厂模式', '代理模式');

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# 策略 + 工厂\n\n```java\n// 策略接口\ninterface PayStrategy {\n    String name();                   // 策略标识\n    void pay(BigDecimal amount);\n}\n\n// 工厂自动装配所有策略\n@Component\nclass PayStrategyFactory {\n    Map<String, PayStrategy> map = new HashMap<>();\n\n    public PayStrategyFactory(List<PayStrategy> strategies) {\n        strategies.forEach(s -> map.put(s.name(), s));  // Spring 注入所有实现\n    }\n\n    public PayStrategy get(String name) { return map.get(name); }\n}\n\n// 使用 — 一行代码替代 switch-case\npayStrategyFactory.get("alipay").pay(amount);\n```\n\n**Spring 自动注入**：`List<PayStrategy>` 自动收集容器中所有 PayStrategy 的实现类，不用手动注册。', 'Java', '-', '-', 'general', 0);


SELECT 'Batch 6: 中间件+网络+设计模式 12 题导入完成!' AS message;
