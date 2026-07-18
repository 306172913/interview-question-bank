package com.iqb.module.problem.controller;

import com.iqb.common.PageResult;
import com.iqb.common.Result;
import com.iqb.module.problem.dto.ProblemCreateRequest;
import com.iqb.module.problem.dto.ProblemDetailVO;
import com.iqb.module.problem.service.ProblemService;
import com.iqb.module.solution.dto.SolutionCreateRequest;
import com.iqb.module.solution.service.SolutionService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/admin/problems")
@RequiredArgsConstructor
public class AdminProblemController {

    private final ProblemService problemService;
    private final SolutionService solutionService;

    @GetMapping
    public Result<PageResult<ProblemDetailVO>> list(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String difficulty,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String keyword) {
        PageResult<ProblemDetailVO> result = problemService.getAdminProblemPage(page, size, difficulty, status, keyword);
        return Result.success(result);
    }

    @PostMapping
    public Result<Long> create(@Valid @RequestBody ProblemCreateRequest request) {
        Long id = problemService.createProblem(request);
        return Result.success(id);
    }

    @GetMapping("/{id}")
    public Result<ProblemDetailVO> getForEdit(@PathVariable Long id) {
        ProblemDetailVO vo = problemService.getDetail(id);
        return Result.success(vo);
    }

    @PutMapping("/{id}")
    public Result<Void> update(@PathVariable Long id, @Valid @RequestBody ProblemCreateRequest request) {
        problemService.updateProblem(id, request);
        return Result.success("更新成功", null);
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        problemService.deleteProblem(id);
        return Result.success("删除成功", null);
    }

    @PostMapping("/{problemId}/solutions")
    public Result<Long> createSolution(@PathVariable Long problemId, @Valid @RequestBody SolutionCreateRequest request) {
        Long id = solutionService.createSolution(problemId, request);
        return Result.success(id);
    }
}
