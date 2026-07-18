package com.iqb.module.solution.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class SortItem {
    @NotNull
    private Long id;
    @NotNull
    private Integer sortOrder;
}
