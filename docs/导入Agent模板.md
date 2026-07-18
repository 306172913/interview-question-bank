# 题库导入 Agent 模板

## 使用方法

将此模板内容 + 新题目清单发给 Agent，即可自动完成完整导入。

## 数据库信息

- Host: localhost:3306, container: iqb-mysql
- Database: interview_question_bank
- User: root / 123456
- 编码: `--default-character-set=utf8mb4`

## 涉及的表结构

### t_problem（题目）
| 字段 | 类型 | 说明 |
|------|------|------|
| title | VARCHAR(300) | 题目标题 |
| description | TEXT | Markdown 格式，含概念/原理/面试要点 |
| difficulty | ENUM('Easy','Medium','Hard') | 难度 |
| weight | TINYINT 1-5 | 权重 |
| source_links | TEXT | JSON数组: `[{"project":"jdk","version":"jdk-21","className":"...","line":1,"label":"..."}]` |
| status | VARCHAR(20) | 固定 'published' |
| author_id | BIGINT | NULL 即可 |

### t_solution（题解，每个 problem 至少 1 条）
| 字段 | 类型 | 说明 |
|------|------|------|
| problem_id | BIGINT | FK |
| title | VARCHAR(200) | 如 "标准解答" / "最优解" |
| approach | VARCHAR(50) | 'general' 或 'optimal' |
| time_complexity | VARCHAR(50) | 如 "O(1) 平均" |
| space_complexity | VARCHAR(50) | 如 "O(n)" |

### t_key_point（回答重点，每个 solution 2-5 条）
| 字段 | 类型 | 说明 |
|------|------|------|
| solution_id | BIGINT | FK |
| sort_order | INT | 排序号 1,2,3... |
| title | VARCHAR(200) | 要点标题 |
| brief | VARCHAR(500) | 要点简述 |
| weight | ENUM('P0','P1','P2') | P0=必答, P1=加分, P2=备用 |

### t_follow_up（面试追问，每个 solution 1-3 条）
| 字段 | 类型 | 说明 |
|------|------|------|
| solution_id | BIGINT | FK |
| sort_order | INT | 排序号 |
| question | TEXT | 追问问题 |
| hint | VARCHAR(300) | 给候选人的提示 |
| reference_answer | TEXT | 参考答案 |
| difficulty | ENUM('Easy','Medium','Hard') | 追问难度 |
| trigger_context | VARCHAR(300) | 触发场景，如 "候选人提到 synchronized 优化时" |

### t_extended_knowledge（拓展知识，每个 solution 1-3 条）
| 字段 | 类型 | 说明 |
|------|------|------|
| solution_id | BIGINT | FK |
| sort_order | INT | 排序号 |
| type_code | ENUM('JDK_SOURCE','RELATED_PROBLEM','RELATED_CONCEPT','EXTERNAL_LINK','REAL_WORLD') | 类型 |
| title | VARCHAR(200) | 标题 |
| description | VARCHAR(500) | 简述 |
| payload | JSON | 按类型不同: JDK_SOURCE={version,className,keyMethods} / RELATED_PROBLEM={problemId} / RELATED_CONCEPT={concepts:[]} / EXTERNAL_LINK={url} / REAL_WORLD={scenario} |

### t_tag + t_problem_tag
```sql
-- 创建新 tag
INSERT INTO t_tag (name, color, category) VALUES ('NIO', '#06B6D4', 'Java');
SET @tid = LAST_INSERT_ID();
-- 关联题目
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@pid, @tid);
```

## 插入模板（每题一套）

```sql
-- 1. Problem
INSERT INTO t_problem (title, description, difficulty, weight, source_links, status) VALUES
('题目标题',
 '## 概念解析\n\n...\n\n## 核心原理\n\n...\n\n## 面试回答要点\n\n1. ...\n2. ...\n3. ...',
 'Medium', 5,
 '[{"project":"jdk","version":"jdk-21","className":"java.util.HashMap","line":1,"label":"源码入口"}]',
 'published');
SET @pid = LAST_INSERT_ID();

-- 2. Solution
INSERT INTO t_solution (problem_id, title, approach, time_complexity, space_complexity) VALUES
(@pid, '标准解答', 'general', 'O(1) 平均', 'O(n)');
SET @sid = LAST_INSERT_ID();

-- 3. Key Points (P0 必答在前)
INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(@sid, 1, '要点一', '核心结论（一句话说清）', 'P0'),
(@sid, 2, '要点二', '延伸细节（加分项）', 'P1'),
(@sid, 3, '要点三', '补充说明（备用）', 'P2');

-- 4. Follow-ups
INSERT INTO t_follow_up (solution_id, sort_order, question, hint, reference_answer, difficulty, trigger_context) VALUES
(@sid, 1, '如果出现 X 场景怎么办', '从 Y 角度思考', '先...然后...最后...', 'Medium', '候选人回答完主问题后');

-- 5. Extended Knowledge
INSERT INTO t_extended_knowledge (solution_id, sort_order, type_code, title, description, payload) VALUES
(@sid, 1, 'JDK_SOURCE', 'HashMap 源码入口', 'putVal 方法是核心实现', '{"version":"jdk-21","className":"java.util.HashMap","keyMethods":["putVal","resize","treeifyBin"]}'),
(@sid, 2, 'RELATED_PROBLEM', 'ConcurrentHashMap 线程安全版', '', '{"problemId":2}'),
(@sid, 3, 'REAL_WORLD', 'MyBatis 缓存中的应用', '一级缓存用 HashMap 因为 SqlSession 由 ThreadLocal 隔离', '{"scenario":"MyBatis 一级缓存"}');

-- 6. Tags
INSERT INTO t_tag (name, color, category) VALUES ('新标签', '#06B6D4', 'Java') ON DUPLICATE KEY UPDATE name=name;
SET @tid = (SELECT id FROM t_tag WHERE name='新标签');
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@pid, @tid);
```

## 当前现有 Tags（避免重复创建）

执行前先查: `SELECT id, name, category FROM t_tag ORDER BY category, name;`

## 执行命令

```bash
docker exec iqb-mysql mysql -uroot -p123456 --default-character-set=utf8mb4 -e "SQL语句"
```

## Description 编写规范

每条题目的 description 用 Markdown，必须包含三部分：

```
## 概念解析
（120字左右）一句话说清这个技术是什么、解决什么问题。

## 核心原理
（300-500字）技术实现细节，包含关键数据结构、算法流程、源码调用链路。

## 面试回答要点
1. 一句话结论（必答）
2. 关键数据结构/算法（加分）
3. 与相似技术的对比（加分）
4. 生产环境注意事项（加分）
```

## 验证清单（执行后检查）

```sql
-- 题目总数
SELECT COUNT(*) FROM t_problem WHERE is_deleted=0;
-- 有源码链接的题
SELECT COUNT(*) FROM t_problem WHERE source_links IS NOT NULL AND is_deleted=0;
-- 每题是否都有 solution
SELECT p.id, p.title, COUNT(s.id) FROM t_problem p LEFT JOIN t_solution s ON p.id=s.problem_id AND s.is_deleted=0 WHERE p.is_deleted=0 GROUP BY p.id HAVING COUNT(s.id)=0;
-- 编码检查
SELECT id, LEFT(title,30), LEFT(description,40) FROM t_problem WHERE is_deleted=0 ORDER BY id DESC LIMIT 5;
```
