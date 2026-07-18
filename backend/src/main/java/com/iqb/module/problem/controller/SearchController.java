package com.iqb.module.problem.controller;

import com.iqb.common.PageResult;
import com.iqb.common.Result;
import com.iqb.module.problem.dto.ProblemDetailVO;
import com.iqb.module.problem.service.ProblemService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/search")
@RequiredArgsConstructor
public class SearchController {

    private final ProblemService problemService;

    @GetMapping
    public Result<PageResult<ProblemDetailVO>> search(
            @RequestParam String keyword,
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size) {
        PageResult<ProblemDetailVO> result = problemService.searchProblems(page, size, keyword);
        return Result.success(result);
    }
}
