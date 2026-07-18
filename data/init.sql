-- =============================================
-- 面试题库学习系统 - 数据库初始化脚本
-- 版本: v1.0 | 日期: 2026-07-15
-- =============================================

CREATE DATABASE IF NOT EXISTS interview_question_bank
DEFAULT CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE interview_question_bank;

-- =============================================
-- 1. 用户表
-- =============================================
DROP TABLE IF EXISTS `t_user`;
CREATE TABLE `t_user` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  `username` VARCHAR(50) NOT NULL COMMENT '用户名',
  `password` VARCHAR(255) NOT NULL COMMENT '密码(BCrypt加密)',
  `email` VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
  `nickname` VARCHAR(50) DEFAULT NULL COMMENT '昵称',
  `role` VARCHAR(20) NOT NULL DEFAULT 'user' COMMENT '角色: admin / user',
  `is_deleted` TINYINT NOT NULL DEFAULT 0 COMMENT '删除标记: 0-未删除, 1-已删除',
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_username` (`username`),
  UNIQUE KEY `uk_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- =============================================
-- 2. 题目表
-- =============================================
DROP TABLE IF EXISTS `t_problem`;
CREATE TABLE `t_problem` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '题目ID',
  `title` VARCHAR(300) NOT NULL COMMENT '题目标题',
  `description` TEXT NOT NULL COMMENT '题目描述(Markdown)',
  `difficulty` ENUM('Easy','Medium','Hard') NOT NULL DEFAULT 'Medium' COMMENT '难度: Easy/Medium/Hard',
  `weight` TINYINT NOT NULL DEFAULT 3 COMMENT '面试权重 1-5, 值越大越高频',
  `status` VARCHAR(20) NOT NULL DEFAULT 'draft' COMMENT '状态: draft/published/archived',
  `author_id` BIGINT DEFAULT NULL COMMENT '作者ID(关联 t_user.id)',
  `view_count` INT NOT NULL DEFAULT 0 COMMENT '浏览次数',
  `is_deleted` TINYINT NOT NULL DEFAULT 0 COMMENT '删除标记: 0-未删除, 1-已删除',
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_difficulty` (`difficulty`),
  KEY `idx_weight` (`weight`),
  KEY `idx_status` (`status`),
  KEY `idx_title` (`title`),
  KEY `idx_author_id` (`author_id`),
  KEY `idx_difficulty_weight` (`difficulty`, `weight` DESC),
  FULLTEXT KEY `ft_title_description` (`title`, `description`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='题目表';

-- =============================================
-- 3. 标签表
-- =============================================
DROP TABLE IF EXISTS `t_tag`;
CREATE TABLE `t_tag` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '标签ID',
  `name` VARCHAR(50) NOT NULL COMMENT '标签名称',
  `category` VARCHAR(50) DEFAULT NULL COMMENT '分类: 集合/并发/JVM/MySQL/框架/中间件/网络/操作系统/设计模式/其他',
  `color` VARCHAR(7) DEFAULT '#3B82F6' COMMENT '标签颜色(hex)',
  `sort_order` INT NOT NULL DEFAULT 0 COMMENT '排序序号',
  `is_deleted` TINYINT NOT NULL DEFAULT 0 COMMENT '删除标记: 0-未删除, 1-已删除',
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_name` (`name`),
  KEY `idx_category` (`category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='标签表';

-- =============================================
-- 4. 题目-标签关联表
-- =============================================
DROP TABLE IF EXISTS `t_problem_tag`;
CREATE TABLE `t_problem_tag` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '关联ID',
  `problem_id` BIGINT NOT NULL COMMENT '题目ID',
  `tag_id` BIGINT NOT NULL COMMENT '标签ID',
  `is_deleted` TINYINT NOT NULL DEFAULT 0 COMMENT '删除标记: 0-未删除, 1-已删除',
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_problem_tag` (`problem_id`, `tag_id`),
  KEY `idx_problem_id` (`problem_id`),
  KEY `idx_tag_id` (`tag_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='题目-标签关联表';

-- =============================================
-- 5. 题解表
-- =============================================
DROP TABLE IF EXISTS `t_solution`;
CREATE TABLE `t_solution` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '题解ID',
  `problem_id` BIGINT NOT NULL COMMENT '关联题目ID',
  `title` VARCHAR(300) NOT NULL COMMENT '解法标题(如"暴力枚举法")',
  `content` TEXT NOT NULL COMMENT '题解正文(Markdown)',
  `language` VARCHAR(30) DEFAULT 'Java' COMMENT '编程语言',
  `time_complexity` VARCHAR(50) DEFAULT NULL COMMENT '时间复杂度(如 O(n))',
  `space_complexity` VARCHAR(50) DEFAULT NULL COMMENT '空间复杂度(如 O(1))',
  `approach` VARCHAR(30) DEFAULT 'general' COMMENT '解法类型: brute_force/optimal/alternative/general',
  `sort_order` INT NOT NULL DEFAULT 0 COMMENT '多解法排序',
  `is_deleted` TINYINT NOT NULL DEFAULT 0 COMMENT '删除标记: 0-未删除, 1-已删除',
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_problem_id` (`problem_id`),
  KEY `idx_sort_order` (`problem_id`, `sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='题解表';

-- =============================================
-- 6. 回答重点表
-- =============================================
DROP TABLE IF EXISTS `t_key_point`;
CREATE TABLE `t_key_point` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '重点ID',
  `solution_id` BIGINT NOT NULL COMMENT '关联 t_solution.id',
  `sort_order` INT NOT NULL DEFAULT 0 COMMENT '排序序号',
  `title` VARCHAR(200) NOT NULL COMMENT '得分点概括',
  `brief` VARCHAR(500) DEFAULT NULL COMMENT '简短提示/记忆口诀',
  `weight` ENUM('P0','P1','P2') NOT NULL DEFAULT 'P1' COMMENT 'P0必答/P1加分/P2可选',
  `is_deleted` TINYINT NOT NULL DEFAULT 0 COMMENT '删除标记: 0-未删除, 1-已删除',
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_solution_id` (`solution_id`),
  KEY `idx_solution_sort` (`solution_id`, `sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='回答重点表';

-- =============================================
-- 7. 面试官追问表
-- =============================================
DROP TABLE IF EXISTS `t_follow_up`;
CREATE TABLE `t_follow_up` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '追问ID',
  `solution_id` BIGINT NOT NULL COMMENT '关联 t_solution.id',
  `parent_id` BIGINT DEFAULT NULL COMMENT '父追问ID, NULL=一级追问',
  `depth` TINYINT NOT NULL DEFAULT 1 COMMENT '层级深度 1-3',
  `sort_order` INT NOT NULL DEFAULT 0 COMMENT '排序序号',
  `trigger_context` VARCHAR(300) DEFAULT NULL COMMENT '触发条件(如"当你说到put扩容时")',
  `question` TEXT NOT NULL COMMENT '追问问题',
  `hint` VARCHAR(300) DEFAULT NULL COMMENT '思考提示',
  `reference_answer` TEXT DEFAULT NULL COMMENT '参考回答(Markdown)',
  `difficulty` ENUM('Easy','Medium','Hard') NOT NULL DEFAULT 'Medium' COMMENT '追问难度',
  `is_deleted` TINYINT NOT NULL DEFAULT 0 COMMENT '删除标记: 0-未删除, 1-已删除',
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_solution_id` (`solution_id`),
  KEY `idx_parent_id` (`parent_id`),
  KEY `idx_solution_depth` (`solution_id`, `depth`),
  KEY `idx_solution_sort` (`solution_id`, `sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='面试官追问表';

-- =============================================
-- 8. 拓展知识表
-- =============================================
DROP TABLE IF EXISTS `t_extended_knowledge`;
CREATE TABLE `t_extended_knowledge` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '拓展知识ID',
  `solution_id` BIGINT NOT NULL COMMENT '关联 t_solution.id',
  `type_code` ENUM('RELATED_PROBLEM','RELATED_CONCEPT','JDK_SOURCE','EXTERNAL_LINK','REAL_WORLD') NOT NULL COMMENT '知识类型',
  `sort_order` INT NOT NULL DEFAULT 0 COMMENT '排序序号',
  `title` VARCHAR(200) NOT NULL COMMENT '展示标题',
  `description` VARCHAR(500) DEFAULT NULL COMMENT '简短说明',
  `payload` JSON DEFAULT NULL COMMENT '类型特定数据',
  `is_deleted` TINYINT NOT NULL DEFAULT 0 COMMENT '删除标记: 0-未删除, 1-已删除',
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_solution_id` (`solution_id`),
  KEY `idx_type_code` (`type_code`),
  KEY `idx_solution_type` (`solution_id`, `type_code`),
  KEY `idx_solution_sort` (`solution_id`, `sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='拓展知识表';

-- =============================================
-- 种子数据
-- =============================================

-- 管理员账号: admin / 123456 (BCrypt)
INSERT INTO `t_user` (`username`, `password`, `email`, `nickname`, `role`) VALUES
('admin', '$2b$10$9uDTR5wLbc1wZJAiB1Is7uxxNfw6hLeeoAUGccx1e3bR9Aqbz8Q7G', 'admin@example.com', '管理员', 'admin');

-- 预设标签
INSERT INTO `t_tag` (`name`, `category`, `color`, `sort_order`) VALUES
('HashMap', '集合', '#F59E0B', 1),
('ConcurrentHashMap', '集合', '#F59E0B', 2),
('ArrayList', '集合', '#F59E0B', 3),
('线程池', '并发', '#3B82F6', 10),
('synchronized', '并发', '#3B82F6', 11),
('volatile', '并发', '#3B82F6', 12),
('AQS', '并发', '#3B82F6', 13),
('JVM 内存模型', 'JVM', '#10B981', 20),
('类加载机制', 'JVM', '#10B981', 21),
('GC 垃圾回收', 'JVM', '#10B981', 22),
('MySQL 索引', 'MySQL', '#EF4444', 30),
('事务隔离级别', 'MySQL', '#EF4444', 31),
('MVCC', 'MySQL', '#EF4444', 32),
('Spring IOC', '框架', '#6366F1', 40),
('Spring AOP', '框架', '#6366F1', 41),
('Spring Boot 自动配置', '框架', '#6366F1', 42),
('Redis 数据结构', '中间件', '#8B5CF6', 50),
('Redis 缓存策略', '中间件', '#8B5CF6', 51),
('消息队列', '中间件', '#8B5CF6', 52),
('TCP/IP', '网络', '#06B6D4', 60),
('HTTP/HTTPS', '网络', '#06B6D4', 61),
('单例模式', '设计模式', '#84CC16', 70),
('工厂模式', '设计模式', '#84CC16', 71),
('代理模式', '设计模式', '#84CC16', 72);

-- 示例题目1: HashMap 底层原理
INSERT INTO `t_problem` (`title`, `description`, `difficulty`, `weight`, `status`, `author_id`) VALUES
('HashMap 底层实现原理', '# HashMap 底层实现原理\n\n请详细阐述 Java 中 `HashMap` 的底层数据结构、JDK 1.7 与 1.8 的演变、以及核心机制。\n\n## 要求\n- 数据结构变化（数组+链表 → 数组+链表+红黑树）\n- 扩容机制\n- put 操作流程\n- hash 函数设计\n- 线程安全问题', 'Medium', 5, 'published', 1);

-- 示例题目2: ConcurrentHashMap
INSERT INTO `t_problem` (`title`, `description`, `difficulty`, `weight`, `status`, `author_id`) VALUES
('ConcurrentHashMap 如何保证线程安全', '# ConcurrentHashMap 如何保证线程安全\n\n请结合源码分析 ConcurrentHashMap 在 JDK 1.7 和 JDK 1.8 中分别如何实现线程安全。\n\n## 要求\n- JDK 1.7 分段锁机制\n- JDK 1.8 CAS + synchronized\n- size() 计数方式\n- 与 Hashtable 的对比', 'Hard', 5, 'published', 1);

-- 标签关联
INSERT INTO `t_problem_tag` (`problem_id`, `tag_id`) VALUES
(1, 1), (1, 5),
(2, 2), (2, 5);

-- 题解
INSERT INTO `t_solution` (`problem_id`, `title`, `content`, `language`, `time_complexity`, `space_complexity`, `approach`, `sort_order`) VALUES
(1, '标准解答', '# HashMap 底层原理标准解答\n\n## 1. 数据结构\n\nJDK 1.7: 数组 + 链表\nJDK 1.8: 数组 + 链表 + 红黑树\n\n```java\n// 内部结构\nstatic class Node<K,V> {\n    final int hash;\n    final K key;\n    V value;\n    Node<K,V> next;\n}\n```\n\n## 2. put 流程\n\n1. 计算 hash 值\n2. 定位桶位置\n3. 遍历链表/树插入\n4. 检查是否需要扩容\n\n## 3. 扩容机制\n\n- 默认容量 16, 负载因子 0.75\n- 扩容时容量翻倍\n- JDK 1.8 优化了 rehash 算法', 'Java', 'O(1) 平均', 'O(n)', 'general', 0);

-- 回答重点
INSERT INTO `t_key_point` (`solution_id`, `sort_order`, `title`, `brief`, `weight`) VALUES
(1, 1, '说出数组+链表+红黑树的数据结构', '数组是主干，链表解决冲突，红黑树提升极端性能', 'P0'),
(1, 2, '解释 put 方法的完整流程', 'hash→定位→插入→扩容，4 步走', 'P0'),
(1, 3, '说明扩容机制和负载因子', '默认16容量, 0.75因子, 翻倍扩容', 'P1'),
(1, 4, '对比 JDK 1.7 与 1.8 的差异', '头插变尾插、引入红黑树', 'P1'),
(1, 5, '指出 HashMap 线程不安全的原因', '数据覆盖+死循环，举例说明', 'P2');

-- 面试官追问
INSERT INTO `t_follow_up` (`solution_id`, `parent_id`, `depth`, `sort_order`, `trigger_context`, `question`, `hint`, `reference_answer`, `difficulty`) VALUES
(1, NULL, 1, 1, '当你说到红黑树时', '为什么选择红黑树而不是 AVL 树？', '想想插入和查找的权衡', 'HashMap 中红黑树的插入和删除操作更频繁，红黑树的旋转开销比 AVL 小。\n\n- AVL: 查找快（严格平衡），插入/删除慢（需要更多旋转）\n- 红黑树: 查找略慢（大致平衡），但插入/删除快', 'Medium'),
(1, NULL, 1, 2, '当你说到扩容时', '扩容过程中的 rehash 为什么在 JDK 1.8 做了优化？', '考虑 2 的幂次方的特性', 'JDK 1.8 利用了扩容后容量是 2 的幂次方的特性，通过 `e.hash & oldCap` 判断元素在新数组中的位置：\n\n- 如果 == 0: 位置不变\n- 如果 != 0: 位置 = 原位置 + oldCap\n\n这样就避免了 JDK 1.7 中重新计算 hash 的开销。', 'Medium'),
(1, 1, 2, 1, '关于红黑树的进一步追问', '红黑树的 5 条性质是什么？面试官可能让你手写', '回忆红黑树的定义', '1. 每个节点是红色或黑色\n2. 根节点是黑色\n3. 叶节点（NIL）是黑色\n4. 红色节点的子节点必须是黑色\n5. 从任一节点到其每个叶子的路径包含相同数量的黑色节点', 'Hard');

-- 拓展知识
INSERT INTO `t_extended_knowledge` (`solution_id`, `type_code`, `sort_order`, `title`, `description`, `payload`) VALUES
(1, 'RELATED_PROBLEM', 1, 'ConcurrentHashMap 如何保证线程安全', 'HashMap 的线程安全版本', '{"problemId": 2}'),
(1, 'RELATED_CONCEPT', 2, 'Hash 冲突的四种解决方案', '开放定址法、链地址法、再哈希法、公共溢出区', NULL),
(1, 'JDK_SOURCE', 3, 'HashMap.java 源码', '查看 JDK 17 中 HashMap 的完整实现', '{"className": "java.util.HashMap", "version": "17", "line": 1}'),
(1, 'EXTERNAL_LINK', 4, 'Java HashMap 工作原理深入分析', 'ImportNew 经典文章', '{"url": "https://www.importnew.com/7099.html"}'),
(1, 'REAL_WORLD', 5, '缓存系统中的应用', 'HashMap 作为本地缓存的基础数据结构', '{"scenario": "MyBatis 一级缓存使用 HashMap 存储查询结果"}');

SELECT '面试题库学习系统数据库初始化完成！' AS message;
