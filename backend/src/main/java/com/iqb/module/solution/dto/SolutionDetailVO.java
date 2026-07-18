package com.iqb.module.solution.dto;

import com.iqb.module.solution.entity.ExtendedKnowledge;
import com.iqb.module.solution.entity.FollowUp;
import com.iqb.module.solution.entity.KeyPoint;
import com.iqb.module.solution.entity.Solution;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SolutionDetailVO {
    private Long id;
    private Long problemId;
    private String problemTitle;
    private String title;
    private String content;
    private String language;
    private String timeComplexity;
    private String spaceComplexity;
    private String approach;
    private Integer sortOrder;
    private List<KeyPoint> keyPoints;
    private List<FollowUp> followUps;
    private List<ExtendedKnowledge> extendedKnowledge;
    private LocalDateTime createTime;
    private LocalDateTime updateTime;

    public static SolutionDetailVO from(Solution solution, String problemTitle,
                                         List<KeyPoint> keyPoints, List<FollowUp> followUps,
                                         List<ExtendedKnowledge> extendedKnowledge) {
        return SolutionDetailVO.builder()
                .id(solution.getId())
                .problemId(solution.getProblemId())
                .problemTitle(problemTitle)
                .title(solution.getTitle())
                .content(solution.getContent())
                .language(solution.getLanguage())
                .timeComplexity(solution.getTimeComplexity())
                .spaceComplexity(solution.getSpaceComplexity())
                .approach(solution.getApproach())
                .sortOrder(solution.getSortOrder())
                .keyPoints(keyPoints)
                .followUps(followUps)
                .extendedKnowledge(extendedKnowledge)
                .createTime(solution.getCreateTime())
                .updateTime(solution.getUpdateTime())
                .build();
    }
}
