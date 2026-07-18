package com.iqb.module.solution.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class ExtendedKnowledgeDTO {
    @NotBlank(message = "知识类型不能为空")
    private String typeCode;

    private Integer sortOrder;

    @NotBlank(message = "标题不能为空")
    private String title;

    private String description;
    private String payload;
}
