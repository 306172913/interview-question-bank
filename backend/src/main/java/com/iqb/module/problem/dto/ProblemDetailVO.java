package com.iqb.module.problem.dto;

import com.iqb.module.problem.entity.Problem;
import com.iqb.module.tag.entity.Tag;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ProblemDetailVO {
    private Long id;
    private String title;
    private String description;
    private String sourceLinks;
    private String difficulty;
    private Integer weight;
    private String status;
    private List<Tag> tags;
    private List<SolutionSummaryVO> solutions;
    private Integer solutionCount;
    private Integer viewCount;
    private ProblemNavVO prevProblem;
    private ProblemNavVO nextProblem;
    private LocalDateTime createTime;
    private LocalDateTime updateTime;

    public static ProblemDetailVO from(Problem problem, List<Tag> tags, List<SolutionSummaryVO> solutions, Problem prev, Problem next) {
        ProblemDetailVO vo = ProblemDetailVO.builder()
                .id(problem.getId())
                .title(problem.getTitle())
                .description(problem.getDescription())
                .sourceLinks(problem.getSourceLinks())
                .difficulty(problem.getDifficulty())
                .weight(problem.getWeight())
                .status(problem.getStatus())
                .tags(tags)
                .solutions(solutions)
                .solutionCount(solutions != null ? solutions.size() : 0)
                .viewCount(problem.getViewCount())
                .createTime(problem.getCreateTime())
                .updateTime(problem.getUpdateTime())
                .build();
        if (prev != null) {
            vo.setPrevProblem(new ProblemNavVO(prev.getId(), prev.getTitle()));
        }
        if (next != null) {
            vo.setNextProblem(new ProblemNavVO(next.getId(), next.getTitle()));
        }
        return vo;
    }

    public static ProblemDetailVO fromList(Problem problem, List<Tag> tags, Integer solutionCount) {
        return ProblemDetailVO.builder()
                .id(problem.getId())
                .title(problem.getTitle())
                .difficulty(problem.getDifficulty())
                .weight(problem.getWeight())
                .status(problem.getStatus())
                .tags(tags)
                .solutionCount(solutionCount != null ? solutionCount : 0)
                .viewCount(problem.getViewCount())
                .createTime(problem.getCreateTime())
                .updateTime(problem.getUpdateTime())
                .build();
    }

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class ProblemNavVO {
        private Long id;
        private String title;
    }
}
