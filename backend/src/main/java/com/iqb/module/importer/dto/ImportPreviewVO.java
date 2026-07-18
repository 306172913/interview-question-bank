package com.iqb.module.importer.dto;

import lombok.Data;

import java.util.List;

@Data
public class ImportPreviewVO {
    private ProblemPreview problem;
    private List<SolutionPreview> solutions;

    @Data
    public static class ProblemPreview {
        private String title;
        private String description;
        private String difficulty;
        private Integer weight;
        private List<SuggestedTag> suggestedTags;
    }

    @Data
    public static class SuggestedTag {
        private String name;
        private boolean isNew;
        private Long existingTagId;
    }

    @Data
    public static class SolutionPreview {
        private String title;
        private String content;
        private String language;
        private String timeComplexity;
        private String spaceComplexity;
        private String approach;
        private List<KeyPointPreview> keyPoints;
        private List<FollowUpPreview> followUps;
        private List<ExtendedKnowledgePreview> extendedKnowledge;
    }

    @Data
    public static class KeyPointPreview {
        private String title;
        private String brief;
        private String weight;
    }

    @Data
    public static class FollowUpPreview {
        private Integer index;
        private Integer parentIndex;
        private Integer depth;
        private String triggerContext;
        private String question;
        private String hint;
        private String referenceAnswer;
        private String difficulty;
    }

    @Data
    public static class ExtendedKnowledgePreview {
        private String typeCode;
        private String title;
        private String description;
        private String payloadStr;
    }
}
