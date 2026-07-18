package com.iqb.mcp;

import com.iqb.common.PageResult;
import com.iqb.module.problem.dto.ProblemDetailVO;
import com.iqb.module.problem.dto.SolutionSummaryVO;
import com.iqb.module.problem.service.ProblemService;
import com.iqb.module.solution.dto.SolutionDetailVO;
import com.iqb.module.solution.entity.ExtendedKnowledge;
import com.iqb.module.solution.entity.FollowUp;
import com.iqb.module.solution.entity.KeyPoint;
import com.iqb.module.solution.service.SolutionService;
import com.iqb.module.tag.entity.Tag;
import com.iqb.module.tag.service.TagService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.ai.tool.annotation.Tool;
import org.springframework.ai.tool.annotation.ToolParam;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * MCP 数据库操作工具 — 面试题库 CRUD
 * <p>
 * Spring AI 自动发现 @Tool 方法并注册为 MCP tools。
 * Claude 可通过 MCP 协议调用这些工具直接查询数据库。
 * 协议: JSON-RPC 2.0, SSE transport
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class McpDatabaseTools {

    private final ProblemService problemService;
    private final SolutionService solutionService;
    private final TagService tagService;

    // ==================== 题目列表 ====================

    @Tool(description = """
            查询面试题库中的题目列表。支持按难度、标签、关键词筛选，支持分页和排序。
            返回题目ID、标题、难度、权重(面试频率1-5)、标签、题解数量。
            可用于浏览题库、按条件筛选题目。
            """)
    public String listProblems(
            @ToolParam(description = "难度筛选: Easy / Medium / Hard，不传则全部") String difficulty,
            @ToolParam(description = "标签ID，逗号分隔，如 '1,2'，不传则全部") String tagIds,
            @ToolParam(description = "标题关键词搜索，可选") String keyword,
            @ToolParam(description = "排序方式: weight(按权重降序) / new(最新) / default，默认 weight") String sort,
            @ToolParam(description = "页码，从1开始，默认 1") Integer page,
            @ToolParam(description = "每页条数，默认 20，最大 50") Integer size) {

        log.info("MCP Tool [listProblems]: difficulty={}, tagIds={}, keyword={}, sort={}, page={}, size={}",
                difficulty, tagIds, keyword, sort, page, size);

        int current = (page != null && page > 0) ? page : 1;
        int pageSize = (size != null && size > 0 && size <= 50) ? size : 20;
        String sortBy = (sort != null) ? sort : "weight";

        PageResult<ProblemDetailVO> result = problemService.getProblemPage(
                current, pageSize, difficulty, tagIds, keyword, sortBy);

        if (result.getTotal() == 0) {
            return "📭 暂无匹配的题目。\n\n💡 尝试放宽筛选条件，或使用 listTags 查看可用标签。";
        }

        StringBuilder sb = new StringBuilder();
        sb.append(String.format("=== 📋 题目列表 (第 %d/%d 页，共 %d 题) ===\n\n",
                current, result.getPages(), result.getTotal()));
        sb.append(String.format("%-6s | %-8s | %-45s | %-5s | %s\n",
                "ID", "难度", "标题", "权重", "题解数"));
        sb.append("-".repeat(100)).append("\n");

        for (ProblemDetailVO p : result.getRecords()) {
            String tagStr = p.getTags() != null
                    ? p.getTags().stream().map(Tag::getName).collect(Collectors.joining(", "))
                    : "-";
            sb.append(String.format("%-6d | %-8s | %-45s | %d⭐   | %d篇 | %s\n",
                    p.getId(),
                    p.getDifficulty() != null ? p.getDifficulty() : "-",
                    truncate(p.getTitle(), 45),
                    p.getWeight() != null ? p.getWeight() : 3,
                    p.getSolutionCount() != null ? p.getSolutionCount() : 0,
                    tagStr));
        }

        sb.append("\n💡 使用 getProblemDetail(题目ID) 查看完整题目内容。");
        return sb.toString();
    }

    // ==================== 题目详情 ====================

    @Tool(description = """
            获取指定题目的完整详情，包含：题目描述、难度、权重、标签、所有题解列表。
            返回结构化的学习内容，包括题解的复杂度标注。
            如需查看某篇题解的回答重点/追问/拓展知识，请用 getSolutionDetail(题解ID)。
            """)
    public String getProblemDetail(
            @ToolParam(description = "题目ID，例如 1") Long problemId) {

        log.info("MCP Tool [getProblemDetail]: problemId={}", problemId);

        ProblemDetailVO problem = problemService.getDetail(problemId);
        if (problem == null) {
            return "❌ 题目不存在: ID=" + problemId;
        }

        StringBuilder sb = new StringBuilder();
        sb.append("=== 📝 题目详情 ===\n\n");
        sb.append(String.format("🔢 题号: #%d\n", problem.getId()));
        sb.append(String.format("📌 标题: %s\n", problem.getTitle()));
        sb.append(String.format("🎯 难度: %s  |  ⭐ 权重: %d/5 (面试出现频率)\n",
                problem.getDifficulty(),
                problem.getWeight() != null ? problem.getWeight() : 3));

        if (problem.getTags() != null && !problem.getTags().isEmpty()) {
            sb.append("🏷️ 标签: ");
            sb.append(problem.getTags().stream()
                    .map(t -> t.getCategory() + "/" + t.getName())
                    .collect(Collectors.joining("  ")));
            sb.append("\n");
        }

        sb.append(String.format("\n📄 题目描述:\n%s\n",
                problem.getDescription() != null ? problem.getDescription() : "(无描述)"));

        // 题解列表
        List<SolutionSummaryVO> solutions = problem.getSolutions();
        sb.append(String.format("\n📚 题解 (%d 篇):\n", solutions != null ? solutions.size() : 0));

        if (solutions != null && !solutions.isEmpty()) {
            for (int i = 0; i < solutions.size(); i++) {
                SolutionSummaryVO sol = solutions.get(i);
                sb.append(String.format("  %d. [ID:%d] %s", i + 1, sol.getId(), sol.getTitle()));
                if (sol.getApproach() != null && !sol.getApproach().isEmpty()) {
                    sb.append(String.format(" (%s)", sol.getApproach()));
                }
                sb.append(String.format(" | ⏱ %s | 💾 %s",
                        sol.getTimeComplexity() != null ? sol.getTimeComplexity() : "?",
                        sol.getSpaceComplexity() != null ? sol.getSpaceComplexity() : "?"));
                sb.append("\n");
            }
            sb.append("\n💡 使用 getSolutionDetail(题解ID) 查看完整题解(含回答重点/追问/拓展知识)。");
        } else {
            sb.append("  (暂无题解)\n");
        }

        return sb.toString();
    }

    // ==================== 题解详情 (含三模块) ====================

    @Tool(description = """
            获取指定题解的完整内容，包含三大学习模块：
            1. 🎯 回答重点 — 面试必答知识点(P0必答/P1加分/P2可选)
            2. 💬 面试官追问 — 模拟追问链(含参考回答)
            3. 📚 拓展知识 — 关联题目/概念/JDK源码/外部文章
            这是学习一道题最核心的入口，用于深度学习。
            """)
    public String getSolutionDetail(
            @ToolParam(description = "题解ID，例如 1") Long solutionId) {

        log.info("MCP Tool [getSolutionDetail]: solutionId={}", solutionId);

        SolutionDetailVO sol = solutionService.getDetail(solutionId);
        if (sol == null) {
            return "❌ 题解不存在: ID=" + solutionId;
        }

        StringBuilder sb = new StringBuilder();
        sb.append(String.format("=== 📖 题解: %s ===\n", sol.getTitle()));
        sb.append(String.format("题目: #%d %s\n", sol.getProblemId(), sol.getProblemTitle()));
        sb.append(String.format("⏱ 时间复杂度: %s  |  💾 空间复杂度: %s",
                sol.getTimeComplexity() != null ? sol.getTimeComplexity() : "未标注",
                sol.getSpaceComplexity() != null ? sol.getSpaceComplexity() : "未标注"));
        if (sol.getApproach() != null && !sol.getApproach().isEmpty()) {
            sb.append(String.format("  |  📐 解法: %s", sol.getApproach()));
        }
        sb.append("\n");

        // 题解正文
        sb.append("\n--- 📝 题解正文 ---\n");
        sb.append(sol.getContent() != null ? sol.getContent() : "(无内容)");
        sb.append("\n");

        // 🎯 回答重点
        List<KeyPoint> keyPoints = sol.getKeyPoints();
        if (keyPoints != null && !keyPoints.isEmpty()) {
            sb.append("\n--- 🎯 回答重点 (" + keyPoints.size() + "条) ---\n");
            sb.append("P0=必答(不答挂) | P1=加分(展示深度) | P2=可选(锦上添花)\n\n");
            for (KeyPoint kp : keyPoints) {
                String weightIcon = switch (kp.getWeight()) {
                    case "P0" -> "🔴必答";
                    case "P1" -> "🟡加分";
                    case "P2" -> "🟢可选";
                    default -> "⚪" + kp.getWeight();
                };
                sb.append(String.format("[%s] %s\n", weightIcon, kp.getTitle()));
                if (kp.getBrief() != null && !kp.getBrief().isEmpty()) {
                    sb.append(String.format("    💡 %s\n", kp.getBrief()));
                }
            }
        }

        // 💬 面试官追问
        List<FollowUp> followUps = sol.getFollowUps();
        if (followUps != null && !followUps.isEmpty()) {
            sb.append("\n--- 💬 面试官追问 (" + followUps.size() + "条) ---\n");
            for (FollowUp fu : followUps) {
                String indent = "  ".repeat(fu.getDepth() != null ? fu.getDepth() - 1 : 0);
                String prefix = fu.getParentId() == null ? "▶" : "  └─▶";
                sb.append(String.format("%s%s [%s] %s\n",
                        indent, prefix, fu.getDifficulty(), fu.getQuestion()));
                if (fu.getReferenceAnswer() != null && !fu.getReferenceAnswer().isEmpty()) {
                    sb.append(String.format("%s    📝 参考回答: %s\n",
                            indent, truncate(fu.getReferenceAnswer(), 200)));
                }
            }
        }

        // 📚 拓展知识
        List<ExtendedKnowledge> extKnowledge = sol.getExtendedKnowledge();
        if (extKnowledge != null && !extKnowledge.isEmpty()) {
            sb.append("\n--- 📚 拓展知识 (" + extKnowledge.size() + "条) ---\n");
            Map<String, List<ExtendedKnowledge>> grouped = extKnowledge.stream()
                    .collect(Collectors.groupingBy(e -> e.getTypeCode() != null ? e.getTypeCode() : "OTHER"));

            for (var entry : grouped.entrySet()) {
                String typeLabel = switch (entry.getKey()) {
                    case "RELATED_PROBLEM" -> "📄 关联题目";
                    case "RELATED_CONCEPT" -> "📦 关联概念";
                    case "JDK_SOURCE" -> "🔬 JDK源码";
                    case "EXTERNAL_LINK" -> "🔗 外部文章";
                    case "REAL_WORLD" -> "🏭 应用场景";
                    default -> "📌 " + entry.getKey();
                };
                sb.append(String.format("\n%s (%d):\n", typeLabel, entry.getValue().size()));
                for (ExtendedKnowledge ek : entry.getValue()) {
                    sb.append(String.format("  • %s\n", ek.getTitle()));
                    if (ek.getDescription() != null && !ek.getDescription().isEmpty()) {
                        sb.append(String.format("    %s\n", ek.getDescription()));
                    }
                }
            }
        }

        return sb.toString();
    }

    // ==================== 标签查询 ====================

    @Tool(description = """
            获取系统所有标签列表。按分类(category)分组展示。
            用于了解题库覆盖的技术领域，可作为题目筛选的依据。
            返回标签ID、名称、分类、颜色。
            """)
    public String listTags() {

        log.info("MCP Tool [listTags]");

        List<Tag> tags = tagService.getAll();

        if (tags.isEmpty()) {
            return "🏷️ 暂无标签。";
        }

        Map<String, List<Tag>> grouped = tags.stream()
                .collect(Collectors.groupingBy(t -> t.getCategory() != null ? t.getCategory() : "未分类"));

        StringBuilder sb = new StringBuilder();
        sb.append("=== 🏷️ 标签列表 (共 " + tags.size() + " 个) ===\n\n");

        for (var entry : grouped.entrySet()) {
            sb.append(String.format("📂 %s (%d):\n", entry.getKey(), entry.getValue().size()));
            for (Tag tag : entry.getValue()) {
                sb.append(String.format("  #%d %s", tag.getId(), tag.getName()));
                if (tag.getColor() != null && !tag.getColor().isEmpty()) {
                    sb.append(String.format(" [%s]", tag.getColor()));
                }
                if (tag.getProblemCount() != null && tag.getProblemCount() > 0) {
                    sb.append(String.format(" (%d题)", tag.getProblemCount()));
                }
                sb.append("\n");
            }
            sb.append("\n");
        }

        sb.append("💡 使用 listProblems 按标签筛选题目，如 listProblems(tagIds='1,2')。");
        return sb.toString();
    }

    // ==================== 搜索 ====================

    @Tool(description = """
            在面试题库中按关键词搜索题目。
            同时匹配题目标题和题解内容。
            返回匹配题目列表，按权重降序排列(高频题优先)。
            """)
    public String searchProblems(
            @ToolParam(description = "搜索关键词，如 'HashMap'、'线程池'、'JVM'") String keyword) {

        log.info("MCP Tool [searchProblems]: keyword={}", keyword);

        if (keyword == null || keyword.isBlank()) {
            return "❌ 请输入搜索关键词。例如: searchProblems('HashMap')";
        }

        PageResult<ProblemDetailVO> result = problemService.searchProblems(1, 20, keyword.trim());

        if (result.getTotal() == 0) {
            return String.format("🔍 未找到与 '%s' 相关的题目。\n\n" +
                    "💡 建议:\n" +
                    "  - 尝试更简短的关键词\n" +
                    "  - 使用 listTags 查看可用标签和分类\n" +
                    "  - 使用 listProblems 浏览全部题目", keyword);
        }

        StringBuilder sb = new StringBuilder();
        sb.append(String.format("🔍 搜索 '%s' — 找到 %d 道题:\n\n", keyword, result.getTotal()));

        for (ProblemDetailVO p : result.getRecords()) {
            String tagStr = p.getTags() != null
                    ? p.getTags().stream().map(Tag::getName).collect(Collectors.joining(", "))
                    : "-";
            sb.append(String.format("#%d [%s] %s (⭐%d) — %s\n",
                    p.getId(),
                    p.getDifficulty() != null ? p.getDifficulty() : "-",
                    p.getTitle(),
                    p.getWeight() != null ? p.getWeight() : 3,
                    tagStr));
        }

        if (result.getTotal() > 20) {
            sb.append(String.format("\n... 还有 %d 道题，请缩小搜索范围。", result.getTotal() - 20));
        }

        sb.append("\n💡 使用 getProblemDetail(题目ID) 查看完整内容。");
        return sb.toString();
    }

    // ==================== 工具方法 ====================

    private String truncate(String text, int maxLen) {
        if (text == null) return "";
        if (text.length() <= maxLen) return text;
        return text.substring(0, maxLen - 3) + "...";
    }
}
