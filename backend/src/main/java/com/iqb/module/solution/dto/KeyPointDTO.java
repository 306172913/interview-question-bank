package com.iqb.module.solution.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class KeyPointDTO {
    @NotBlank(message = "重点标题不能为空")
    private String title;
    private String brief;
    private String weight;
    private Integer sortOrder;
}
