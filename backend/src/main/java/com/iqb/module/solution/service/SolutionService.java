package com.iqb.module.solution.service;

import com.iqb.module.solution.dto.SolutionCreateRequest;
import com.iqb.module.solution.dto.SolutionDetailVO;
import com.iqb.module.solution.dto.SortItem;

import java.util.List;

public interface SolutionService {
    SolutionDetailVO getDetail(Long id);
    Long createSolution(Long problemId, SolutionCreateRequest request);
    void updateSolution(Long id, SolutionCreateRequest request);
    void deleteSolution(Long id);
    List<SolutionDetailVO> getByProblemId(Long problemId);
    void sortSolutions(List<SortItem> items);
}
