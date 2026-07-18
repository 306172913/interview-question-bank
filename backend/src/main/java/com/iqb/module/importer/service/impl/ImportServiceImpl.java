package com.iqb.module.importer.service.impl;

import cn.hutool.json.JSONArray;
import cn.hutool.json.JSONObject;
import cn.hutool.json.JSONUtil;
import com.iqb.common.BusinessException;
import com.iqb.module.importer.dto.ImportConfirmRequest;
import com.iqb.module.importer.dto.ImportParseRequest;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.iqb.module.importer.dto.ImportPreviewVO;
import com.iqb.module.importer.service.ImportService;
import com.iqb.module.problem.entity.Problem;
import com.iqb.module.problem.mapper.ProblemMapper;
import com.iqb.module.solution.entity.*;
import com.iqb.module.solution.mapper.*;
import com.iqb.module.tag.entity.ProblemTag;
import com.iqb.module.tag.entity.Tag;
import com.iqb.module.tag.mapper.ProblemTagMapper;
import com.iqb.module.tag.mapper.TagMapper;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.jsoup.Jsoup;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.core.publisher.Mono;

import java.time.Duration;
import java.util.*;

@Slf4j
@Service
@RequiredArgsConstructor
public class ImportServiceImpl implements ImportService {

    private final WebClient.Builder webClientBuilder;
    private final ProblemMapper problemMapper;
    private final ProblemTagMapper problemTagMapper;
    private final TagMapper tagMapper;
    private final SolutionMapper solutionMapper;
    private final KeyPointMapper keyPointMapper;
    private final FollowUpMapper followUpMapper;
    private final ExtendedKnowledgeMapper extendedKnowledgeMapper;
    private final HttpServletRequest httpRequest;

    @Value("${deepseek.api.key:sk-your-key-here}")
    private String apiKey;

    @Value("${deepseek.api.url:https://api.deepseek.com/v1/chat/completions}")
    private String apiUrl;

    @Value("${deepseek.api.model:deepseek-chat}")
    private String model;

    @Value("${deepseek.api.timeout:120000}")
    private long timeout;

    @Override
    public Mono<ImportPreviewVO> parse(ImportParseRequest request) {
        // 1. Validate API key first
        if (apiKey == null || apiKey.isBlank() || "sk-your-key-here".equals(apiKey)) {
            return Mono.error(new BusinessException(400,
                    "DeepSeek API Key 未配置。请设置环境变量 DEEPSEEK_API_KEY，或在 application.yml 中配置 deepseek.api.key。"));
        }

        // 2. For URL type, fetch web content first, then send to AI
        if ("url".equals(request.getSourceType())) {
            return fetchUrlContent(request.getSourceContent())
                    .flatMap(this::callDeepSeekAPI);
        }

        // 3. For text/ai type, send directly to DeepSeek
        return callDeepSeekAPI(request.getSourceContent());
    }

    /**
     * Fetch web page content from a URL and extract plain text.
     * Uses Jsoup to strip HTML tags, scripts, styles, and nav elements.
     */
    private Mono<String> fetchUrlContent(String url) {
        return webClientBuilder.build()
                .get()
                .uri(url)
                .header("User-Agent",
                        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36")
                .retrieve()
                .bodyToMono(String.class)
                .timeout(Duration.ofMillis(15000))
                .map(html -> {
                    org.jsoup.nodes.Document doc = Jsoup.parse(html);
                    // Remove non-content elements
                    doc.select("script, style, nav, footer, header, " +
                            ".sidebar, .comment, .ad, .recommend, " +
                            ".nav, .footer, .header, .aside, " +
                            "meta, link, noscript, iframe").remove();
                    // Extract title for context
                    String title = doc.title();
                    // Get body text
                    String bodyText = doc.body() != null ? doc.body().text() : "";
                    StringBuilder sb = new StringBuilder();
                    if (title != null && !title.isBlank()) {
                        sb.append("页面标题: ").append(title).append("\n\n");
                    }
                    sb.append(bodyText);
                    String text = sb.toString();
                    // Truncate to avoid exceeding DeepSeek token limit (roughly 8k chars)
                    if (text.length() > 8000) {
                        text = text.substring(0, 8000) + "\n\n...(内容过长已截断，建议粘贴关键段落)";
                    }
                    if (text.isBlank()) {
                        throw new BusinessException(400, "无法从该 URL 提取有效文本内容。请尝试直接粘贴文本。");
                    }
                    log.info("Fetched URL content, original HTML: {} bytes, extracted text: {} chars",
                            html.length(), text.length());
                    return text;
                })
                .onErrorMap(e -> {
                    if (e instanceof BusinessException) {
                        return e;
                    }
                    log.error("Failed to fetch URL: {}", url, e);
                    return new BusinessException(400,
                            "无法访问该 URL: " + e.getMessage() + "。请检查链接是否可公开访问，或尝试直接粘贴文本。");
                });
    }

    /**
     * Send text content to DeepSeek API for structured parsing.
     */
    private Mono<ImportPreviewVO> callDeepSeekAPI(String textContent) {
        String prompt = buildParsePrompt(textContent);
        Map<String, Object> requestBody = new HashMap<>();
        requestBody.put("model", model);
        requestBody.put("temperature", 0.3);
        List<Map<String, String>> messages = List.of(
                Map.of("role", "system", "content",
                        "你是一个专业的面试题库解析助手。请将输入的文本解析为结构化的面试题目数据，包括题目、题解、回答重点、追问和拓展知识。严格按照 JSON 格式输出。"),
                Map.of("role", "user", "content", prompt)
        );
        requestBody.put("messages", messages);

        return webClientBuilder.build()
                .post()
                .uri(apiUrl)
                .header("Authorization", "Bearer " + apiKey)
                .header("Content-Type", "application/json")
                .bodyValue(requestBody)
                .retrieve()
                .bodyToMono(String.class)
                .timeout(Duration.ofMillis(timeout))
                .map(response -> {
                    log.debug("DeepSeek response: {}", response);
                    return parseAIResponse(response);
                });
    }

    private String buildParsePrompt(String content) {
        return """
                请将以下内容解析为一道面试题库中的题目。输出严格的 JSON 格式，不要包含任何其他文字。

                要求:
                1. 识别出题目标题和描述(Markdown格式)
                2. 推断难度(Easy/Medium/Hard)和面试权重(1-5)
                3. 识别出相关的技术标签
                4. 生成题解正文(Markdown格式，含代码块)
                5. 生成3-5条回答重点(keyPoints)，每条注明权重(P0/P1/P2)
                6. 生成2-4条面试官追问(followUps)，可含追问链(parentIndex指向数组索引)
                7. 生成3-5条拓展知识，覆盖5种类型(RELATED_PROBLEM/RELATED_CONCEPT/JDK_SOURCE/EXTERNAL_LINK/REAL_WORLD)

                输出JSON格式:
                {
                  "problem": {
                    "title": "...",
                    "description": "...",
                    "difficulty": "Medium",
                    "weight": 4,
                    "suggestedTags": [{"name":"HashMap", "isNew": false}, {"name":"数据结构", "isNew": true}]
                  },
                  "solutions": [{
                    "title": "标准解答",
                    "content": "...",
                    "language": "Java",
                    "timeComplexity": "O(1)",
                    "spaceComplexity": "O(n)",
                    "approach": "general",
                    "keyPoints": [{"title":"...", "brief":"...", "weight":"P0"}],
                    "followUps": [{"index":0, "parentIndex":null, "depth":1, "triggerContext":"...", "question":"...", "hint":"...", "referenceAnswer":"...", "difficulty":"Medium"}],
                    "extendedKnowledge": [{"typeCode":"RELATED_PROBLEM", "title":"...", "description":"...", "payloadStr":"{\\\\"problemRef\\\\":\\\\"...\\\\"}"}]
                  }]
                }

                待解析内容:
                """ + content;
    }

    private ImportPreviewVO parseAIResponse(String response) {
        try {
            JSONObject json = JSONUtil.parseObj(response);
            // Extract the message content
            if (json.containsKey("choices")) {
                JSONArray choices = json.getJSONArray("choices");
                JSONObject choice = choices.getJSONObject(0);
                JSONObject message = choice.getJSONObject("message");
                String content = message.getStr("content");
                // Remove markdown code fences if present
                content = content.replaceAll("```json\\s*", "").replaceAll("```\\s*", "").trim();
                return JSONUtil.toBean(content, ImportPreviewVO.class);
            }
            throw new BusinessException(500, "AI 返回格式异常");
        } catch (Exception e) {
            log.error("Failed to parse AI response", e);
            throw new BusinessException(500, "AI 解析失败: " + e.getMessage());
        }
    }

    @Override
    @Transactional
    public Map<String, Object> confirm(ImportConfirmRequest request) {
        // 1. Create problem
        ImportConfirmRequest.ProblemData pd = request.getProblem();
        Problem problem = new Problem();
        problem.setTitle(pd.getTitle());
        problem.setDescription(pd.getDescription());
        problem.setDifficulty(pd.getDifficulty());
        problem.setWeight(pd.getWeight() != null ? pd.getWeight() : 3);
        problem.setStatus(pd.getStatus() != null ? pd.getStatus() : "published");
        Long userId = (Long) httpRequest.getAttribute("userId");
        problem.setAuthorId(userId != null ? userId : 1L);
        problem.setViewCount(0);
        problemMapper.insert(problem);

        // 2. Create problem_tag associations
        if (pd.getTagIds() != null) {
            for (Long tagId : pd.getTagIds()) {
                ProblemTag pt = new ProblemTag();
                pt.setProblemId(problem.getId());
                pt.setTagId(tagId);
                problemTagMapper.insert(pt);
            }
        }

        // 3. Create solutions with sub-entities
        int solutionCount = 0;
        for (ImportConfirmRequest.SolutionData sd : request.getSolutions()) {
            // Create solution
            Solution solution = new Solution();
            solution.setProblemId(problem.getId());
            solution.setTitle(sd.getTitle());
            solution.setContent(sd.getContent());
            solution.setLanguage(sd.getLanguage() != null ? sd.getLanguage() : "Java");
            solution.setTimeComplexity(sd.getTimeComplexity());
            solution.setSpaceComplexity(sd.getSpaceComplexity());
            solution.setApproach(sd.getApproach() != null ? sd.getApproach() : "general");
            solution.setSortOrder(0);
            solutionMapper.insert(solution);

            // Create key points
            if (sd.getKeyPoints() != null) {
                int kpOrder = 0;
                for (ImportConfirmRequest.KeyPointData kpd : sd.getKeyPoints()) {
                    KeyPoint kp = new KeyPoint();
                    kp.setSolutionId(solution.getId());
                    kp.setTitle(kpd.getTitle());
                    kp.setBrief(kpd.getBrief());
                    kp.setWeight(kpd.getWeight() != null ? kpd.getWeight() : "P1");
                    kp.setSortOrder(kpd.getSortOrder() != null ? kpd.getSortOrder() : kpOrder++);
                    keyPointMapper.insert(kp);
                }
            }

            // Create follow-ups with index->ID mapping
            Map<Integer, Long> indexToIdMap = new LinkedHashMap<>();
            if (sd.getFollowUps() != null) {
                // First pass: create root follow-ups (parentIndex == null)
                for (ImportConfirmRequest.FollowUpData fud : sd.getFollowUps()) {
                    if (fud.getParentIndex() == null) {
                        FollowUp fu = createFollowUp(solution.getId(), fud, null);
                        followUpMapper.insert(fu);
                        // Map by its position in the list
                        int idx = sd.getFollowUps().indexOf(fud);
                        indexToIdMap.put(idx, fu.getId());
                    }
                }
                // Second pass: create child follow-ups
                for (ImportConfirmRequest.FollowUpData fud : sd.getFollowUps()) {
                    if (fud.getParentIndex() != null) {
                        Long parentDbId = indexToIdMap.get(fud.getParentIndex());
                        FollowUp fu = createFollowUp(solution.getId(), fud, parentDbId);
                        followUpMapper.insert(fu);
                        int idx = sd.getFollowUps().indexOf(fud);
                        indexToIdMap.put(idx, fu.getId());
                    }
                }
            }

            // Create extended knowledge
            if (sd.getExtendedKnowledge() != null) {
                int ekOrder = 0;
                for (ImportConfirmRequest.ExtendedKnowledgeData ekd : sd.getExtendedKnowledge()) {
                    ExtendedKnowledge ek = new ExtendedKnowledge();
                    ek.setSolutionId(solution.getId());
                    ek.setTypeCode(ekd.getTypeCode());
                    ek.setSortOrder(ekd.getSortOrder() != null ? ekd.getSortOrder() : ekOrder++);
                    ek.setTitle(ekd.getTitle());
                    ek.setDescription(ekd.getDescription());

                    // Handle payload: try to match RELATED_PROBLEM by title
                    String payload = ekd.getPayloadStr();
                    if ("RELATED_PROBLEM".equals(ekd.getTypeCode()) && payload != null) {
                        try {
                            JSONObject pJson = JSONUtil.parseObj(payload);
                            if (pJson.containsKey("problemRef")) {
                                String refTitle = pJson.getStr("problemRef");
                                // Try to match by title
                                List<Problem> matches = problemMapper.selectList(
                                        new LambdaQueryWrapper<Problem>()
                                                .like(Problem::getTitle, refTitle)
                                                .last("LIMIT 1")
                                );
                                if (!matches.isEmpty()) {
                                    payload = "{\"problemId\":" + matches.get(0).getId() + "}";
                                }
                                // If no match, keep original problemRef
                            }
                        } catch (Exception e) {
                            log.warn("Failed to parse extendedKnowledge payload: {}", payload, e);
                        }
                    }
                    ek.setPayload(payload);
                    extendedKnowledgeMapper.insert(ek);
                }
            }
            solutionCount++;
        }

        Map<String, Object> result = new HashMap<>();
        result.put("problemId", problem.getId());
        result.put("solutionCount", solutionCount);
        return result;
    }

    private FollowUp createFollowUp(Long solutionId, ImportConfirmRequest.FollowUpData fud, Long parentDbId) {
        FollowUp fu = new FollowUp();
        fu.setSolutionId(solutionId);
        fu.setParentId(parentDbId);
        fu.setDepth(fud.getDepth() != null ? fud.getDepth() : (parentDbId == null ? 1 : 2));
        fu.setSortOrder(fud.getSortOrder() != null ? fud.getSortOrder() : 0);
        fu.setTriggerContext(fud.getTriggerContext());
        fu.setQuestion(fud.getQuestion());
        fu.setHint(fud.getHint());
        fu.setReferenceAnswer(fud.getReferenceAnswer());
        fu.setDifficulty(fud.getDifficulty() != null ? fud.getDifficulty() : "Medium");
        return fu;
    }
}
