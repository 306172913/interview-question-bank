package com.iqb.module.solution.controller;

import com.iqb.common.Result;
import com.iqb.module.solution.dto.*;
import com.iqb.module.solution.entity.ExtendedKnowledge;
import com.iqb.module.solution.entity.FollowUp;
import com.iqb.module.solution.entity.KeyPoint;
import com.iqb.module.solution.service.ExtendedKnowledgeService;
import com.iqb.module.solution.service.FollowUpService;
import com.iqb.module.solution.service.KeyPointService;
import com.iqb.module.solution.service.SolutionService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/admin/solutions")
@RequiredArgsConstructor
public class AdminSolutionController {

    private final SolutionService solutionService;
    private final KeyPointService keyPointService;
    private final FollowUpService followUpService;
    private final ExtendedKnowledgeService extendedKnowledgeService;

    // --- Solution ---
    @PutMapping("/{sid}")
    public Result<Void> updateSolution(@PathVariable Long sid, @Valid @RequestBody SolutionCreateRequest request) {
        solutionService.updateSolution(sid, request);
        return Result.success("更新成功", null);
    }

    @DeleteMapping("/{sid}")
    public Result<Void> deleteSolution(@PathVariable Long sid) {
        solutionService.deleteSolution(sid);
        return Result.success("删除成功", null);
    }

    @PutMapping("/sort")
    public Result<Void> sortSolutions(@Valid @RequestBody List<SortItem> items) {
        solutionService.sortSolutions(items);
        return Result.success("排序成功", null);
    }

    // --- Key Points ---
    @GetMapping("/{sid}/key-points")
    public Result<List<KeyPoint>> listKeyPoints(@PathVariable Long sid) {
        return Result.success(keyPointService.getBySolutionId(sid));
    }

    @PostMapping("/{sid}/key-points")
    public Result<KeyPoint> createKeyPoint(@PathVariable Long sid, @Valid @RequestBody KeyPointDTO dto) {
        return Result.success(keyPointService.create(sid, dto));
    }

    @PutMapping("/{sid}/key-points/{kpid}")
    public Result<KeyPoint> updateKeyPoint(@PathVariable Long sid, @PathVariable Long kpid, @Valid @RequestBody KeyPointDTO dto) {
        return Result.success(keyPointService.update(kpid, dto));
    }

    @DeleteMapping("/{sid}/key-points/{kpid}")
    public Result<Void> deleteKeyPoint(@PathVariable Long sid, @PathVariable Long kpid) {
        keyPointService.delete(kpid);
        return Result.success("删除成功", null);
    }

    @PutMapping("/{sid}/key-points/sort")
    public Result<Void> sortKeyPoints(@PathVariable Long sid, @Valid @RequestBody List<SortItem> items) {
        keyPointService.sort(items);
        return Result.success("排序成功", null);
    }

    // --- Follow Ups ---
    @GetMapping("/{sid}/follow-ups")
    public Result<List<FollowUp>> listFollowUps(@PathVariable Long sid) {
        return Result.success(followUpService.getBySolutionId(sid));
    }

    @PostMapping("/{sid}/follow-ups")
    public Result<FollowUp> createFollowUp(@PathVariable Long sid, @Valid @RequestBody FollowUpDTO dto) {
        return Result.success(followUpService.create(sid, dto));
    }

    @PutMapping("/{sid}/follow-ups/{fuid}")
    public Result<FollowUp> updateFollowUp(@PathVariable Long sid, @PathVariable Long fuid, @Valid @RequestBody FollowUpDTO dto) {
        return Result.success(followUpService.update(fuid, dto));
    }

    @DeleteMapping("/{sid}/follow-ups/{fuid}")
    public Result<Void> deleteFollowUp(@PathVariable Long sid, @PathVariable Long fuid) {
        followUpService.delete(fuid);
        return Result.success("删除成功", null);
    }

    @PutMapping("/{sid}/follow-ups/sort")
    public Result<Void> sortFollowUps(@PathVariable Long sid, @Valid @RequestBody List<FollowUpSortItem> items) {
        followUpService.sort(items);
        return Result.success("排序成功", null);
    }

    // --- Extended Knowledge ---
    @GetMapping("/{sid}/extended-knowledge")
    public Result<List<ExtendedKnowledge>> listExtendedKnowledge(@PathVariable Long sid) {
        return Result.success(extendedKnowledgeService.getBySolutionId(sid));
    }

    @PostMapping("/{sid}/extended-knowledge")
    public Result<ExtendedKnowledge> createExtendedKnowledge(@PathVariable Long sid, @Valid @RequestBody ExtendedKnowledgeDTO dto) {
        return Result.success(extendedKnowledgeService.create(sid, dto));
    }

    @PutMapping("/{sid}/extended-knowledge/{ekid}")
    public Result<ExtendedKnowledge> updateExtendedKnowledge(@PathVariable Long sid, @PathVariable Long ekid, @Valid @RequestBody ExtendedKnowledgeDTO dto) {
        return Result.success(extendedKnowledgeService.update(ekid, dto));
    }

    @DeleteMapping("/{sid}/extended-knowledge/{ekid}")
    public Result<Void> deleteExtendedKnowledge(@PathVariable Long sid, @PathVariable Long ekid) {
        extendedKnowledgeService.delete(ekid);
        return Result.success("删除成功", null);
    }

    @PutMapping("/{sid}/extended-knowledge/sort")
    public Result<Void> sortExtendedKnowledge(@PathVariable Long sid, @Valid @RequestBody List<SortItem> items) {
        extendedKnowledgeService.sort(items);
        return Result.success("排序成功", null);
    }
}
