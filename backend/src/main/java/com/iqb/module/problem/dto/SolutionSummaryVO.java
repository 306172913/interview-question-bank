package com.iqb.module.problem.dto;

import com.iqb.module.solution.entity.Solution;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SolutionSummaryVO {
    private Long id;
    private String title;
    private String approach;
    private String timeComplexity;
    private String spaceComplexity;
    private String language;
    private Integer sortOrder;

    public static SolutionSummaryVO from(Solution s) {
        return SolutionSummaryVO.builder()
                .id(s.getId())
                .title(s.getTitle())
                .approach(s.getApproach())
                .timeComplexity(s.getTimeComplexity())
                .spaceComplexity(s.getSpaceComplexity())
                .language(s.getLanguage())
                .sortOrder(s.getSortOrder())
                .build();
    }
}
