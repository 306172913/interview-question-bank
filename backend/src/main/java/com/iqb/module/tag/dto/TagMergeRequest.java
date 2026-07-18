package com.iqb.module.tag.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class TagMergeRequest {
    @NotNull(message = "源标签ID不能为空")
    private Long sourceId;
    @NotNull(message = "目标标签ID不能为空")
    private Long targetId;
}
