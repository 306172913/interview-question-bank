package com.iqb.module.problem.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.iqb.common.Result;
import com.iqb.module.problem.dto.DashboardStatsVO;
import com.iqb.module.problem.entity.Problem;
import com.iqb.module.problem.mapper.ProblemMapper;
import com.iqb.module.solution.mapper.SolutionMapper;
import com.iqb.module.tag.mapper.TagMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.format.DateTimeFormatter;

@RestController
@RequestMapping("/api/v1/admin")
@RequiredArgsConstructor
public class AdminDashboardController {

    private final ProblemMapper problemMapper;
    private final SolutionMapper solutionMapper;
    private final TagMapper tagMapper;

    @GetMapping("/dashboard")
    public Result<DashboardStatsVO> dashboard() {
        long problemCount = problemMapper.selectCount(null);
        long tagCount = tagMapper.selectCount(null);
        long solutionCount = solutionMapper.selectCount(null);

        long draftCount = problemMapper.selectCount(
                new LambdaQueryWrapper<Problem>()
                        .eq(Problem::getStatus, "draft")
        );

        // Get the most recent update time across problems
        Problem latestProblem = problemMapper.selectOne(
                new LambdaQueryWrapper<Problem>()
                        .orderByDesc(Problem::getUpdateTime)
                        .last("LIMIT 1")
        );
        String recentUpdate = "-";
        if (latestProblem != null && latestProblem.getUpdateTime() != null) {
            recentUpdate = latestProblem.getUpdateTime().format(DateTimeFormatter.ofPattern("yyyy-MM-dd"));
        }

        DashboardStatsVO stats = DashboardStatsVO.builder()
                .problemCount(problemCount)
                .tagCount(tagCount)
                .solutionCount(solutionCount)
                .draftCount(draftCount)
                .recentUpdate(recentUpdate)
                .build();

        return Result.success(stats);
    }
}
