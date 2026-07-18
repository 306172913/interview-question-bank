package com.iqb.module.solution.controller;

import com.iqb.common.Result;
import com.iqb.module.solution.dto.SolutionDetailVO;
import com.iqb.module.solution.service.SolutionService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/solutions")
@RequiredArgsConstructor
public class SolutionController {

    private final SolutionService solutionService;

    @GetMapping("/{id}")
    public Result<SolutionDetailVO> detail(@PathVariable Long id) {
        SolutionDetailVO vo = solutionService.getDetail(id);
        return Result.success(vo);
    }
}
