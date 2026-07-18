# 面试题库学习系统 — Docker 部署 & MCP 接入指南

## 快速启动

```bash
# 进入项目目录
cd D:\project\interview-question-bank

# 一键启动 (MySQL + 后端 + 前端)
docker-compose up -d

# 查看日志
docker-compose logs -f backend
docker-compose logs -f frontend

# 停止
docker-compose down
```

## 服务清单

| 服务 | 端口 | 说明 |
|------|:---:|------|
| MySQL 8.0 | 3306 | 自动执行 init.sql 建表+种子数据 |
| Backend (Spring Boot) | 8080 | REST API + MCP SSE |
| Frontend (Nginx) | 80 | Vue 3 SPA，API 代理到后端 |

## 启动后验证

```bash
# 1. 检查前端
curl http://localhost:80/

# 2. 检查后端健康
curl http://localhost:8080/api/v1/tags

# 3. 检查 MCP SSE 端点
curl http://localhost:8080/sse
```

## MCP 接入 (数据库操作暴露为 AI 工具)

### 端点

| 路径 | 方法 | 说明 |
|------|------|------|
| `/sse` | GET | SSE 连接端点 (建立 MCP session) |
| `/mcp/message` | POST | MCP 消息端点 (JSON-RPC 2.0) |

### 可选 MCP 工具 (AI 可调用)

| 工具 | 说明 |
|------|------|
| `listProblems` | 题目列表 (分页/筛选/排序) |
| `getProblemDetail` | 题目详情 (含题解列表) |
| `getSolutionDetail` | 题解详情 (含回答重点/追问/拓展知识) |
| `listTags` | 标签列表 (按分类分组) |
| `searchProblems` | 关键词搜索 |

### Claude Code MCP 配置

在 Claude Code 中添加 MCP Server:

```json
{
  "mcpServers": {
    "interview-question-bank": {
      "type": "sse",
      "url": "http://localhost:8080/sse"
    }
  }
}
```

### MCP 使用示例

```bash
# 获取 SSE session
curl -N http://localhost:8080/sse
# 响应: data: <session_id>

# 调用工具 (JSON-RPC)
curl -X POST "http://localhost:8080/mcp/message?sessionId=<session_id>" \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "method": "tools/call",
    "params": {
      "name": "listProblems",
      "arguments": {"difficulty": "Medium", "page": 1, "size": 10}
    },
    "id": 1
  }'
```

## 数据库操作

```bash
# 进入 MySQL
docker exec -it iqb-mysql mysql -uroot -p123456 interview_question_bank

# 查看表
SHOW TABLES;

# 题目统计
SELECT difficulty, COUNT(*) FROM t_problem GROUP BY difficulty;
SELECT t.name, COUNT(pt.problem_id) FROM t_tag t 
  JOIN t_problem_tag pt ON t.id = pt.tag_id GROUP BY t.id;
```
