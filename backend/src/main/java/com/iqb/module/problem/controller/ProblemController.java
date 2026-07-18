package com.iqb.module.problem.controller;

import com.iqb.common.PageResult;
import com.iqb.common.Result;
import com.iqb.module.problem.dto.ProblemDetailVO;
import com.iqb.module.problem.service.ProblemService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/problems")
@RequiredArgsConstructor
public class ProblemController {

    private final ProblemService problemService;

    @GetMapping
    public Result<PageResult<ProblemDetailVO>> list(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String difficulty,
            @RequestParam(required = false) String tagIds,
            @RequestParam(required = false) String keyword,
            @RequestParam(defaultValue = "default") String sort) {
        PageResult<ProblemDetailVO> result = problemService.getProblemPage(page, size, difficulty, tagIds, keyword, sort);
        return Result.success(result);
    }

    @GetMapping("/{id}")
    public Result<ProblemDetailVO> detail(@PathVariable Long id) {
        ProblemDetailVO vo = problemService.getDetail(id);
        return Result.success(vo);
    }
}
