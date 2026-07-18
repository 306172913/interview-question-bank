package com.iqb.module.problem.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DashboardStatsVO {
    private Long problemCount;
    private Long tagCount;
    private Long solutionCount;
    private Long draftCount;
    private String recentUpdate;
}
