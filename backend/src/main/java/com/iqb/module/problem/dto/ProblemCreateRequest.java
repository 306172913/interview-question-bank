package com.iqb.module.problem.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.util.List;

@Data
public class ProblemCreateRequest {
    @NotBlank(message = "题目标题不能为空")
    private String title;

    @NotBlank(message = "题目描述不能为空")
    private String description;

    @NotBlank(message = "难度不能为空")
    private String difficulty;

    private Integer weight;

    private String sourceLinks;
    private String status;

    private List<Long> tagIds;
}
