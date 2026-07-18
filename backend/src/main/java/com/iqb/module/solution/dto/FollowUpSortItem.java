package com.iqb.module.solution.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class FollowUpSortItem {
    @NotNull
    private Long id;
    private Long parentId;
    private Integer depth;
    @NotNull
    private Integer sortOrder;
}
