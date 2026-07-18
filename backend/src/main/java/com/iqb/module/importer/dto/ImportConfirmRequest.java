package com.iqb.module.importer.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.util.List;

@Data
public class ImportConfirmRequest {

    @NotNull
    private ProblemData problem;

    @NotEmpty
    private List<SolutionData> solutions;

    @Data
    public static class ProblemData {
        @NotBlank
        private String title;
        @NotBlank
        private String description;
        @NotBlank
        private String difficulty;
        private Integer weight;
        private String status;
        private List<Long> tagIds;
    }

    @Data
    public static class SolutionData {
        @NotBlank
        private String title;
        @NotBlank
        private String content;
        private String language;
        private String timeComplexity;
        private String spaceComplexity;
        private String approach;
        private List<KeyPointData> keyPoints;
        private List<FollowUpData> followUps;
        private List<ExtendedKnowledgeData> extendedKnowledge;
    }

    @Data
    public static class KeyPointData {
        private String title;
        private String brief;
        private String weight;
        private Integer sortOrder;
    }

    @Data
    public static class FollowUpData {
        private Integer parentIndex; // array index, null = root
        private Integer depth;
        private Integer sortOrder;
        private String triggerContext;
        private String question;
        private String hint;
        private String referenceAnswer;
        private String difficulty;
    }

    @Data
    public static class ExtendedKnowledgeData {
        private String typeCode;
        private Integer sortOrder;
        private String title;
        private String description;
        private String payloadStr;
    }
}
