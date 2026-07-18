package com.iqb.module.solution.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class SolutionCreateRequest {
    @NotBlank(message = "解法标题不能为空")
    private String title;

    @NotBlank(message = "题解内容不能为空")
    private String content;

    private String language;
    private String timeComplexity;
    private String spaceComplexity;
    private String approach;
    private Integer sortOrder;
}
