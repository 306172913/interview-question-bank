package com.iqb.module.solution.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class FollowUpDTO {
    private Long parentId;
    private Integer depth;
    private Integer sortOrder;
    private String triggerContext;

    @NotBlank(message = "追问问题不能为空")
    private String question;

    private String hint;
    private String referenceAnswer;
    private String difficulty;
}
