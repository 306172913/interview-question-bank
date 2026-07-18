package com.iqb.module.problem.service;

import com.iqb.common.PageResult;
import com.iqb.module.problem.dto.ProblemCreateRequest;
import com.iqb.module.problem.dto.ProblemDetailVO;

public interface ProblemService {
    PageResult<ProblemDetailVO> getProblemPage(int current, int size, String difficulty, String tagIds, String keyword, String sort);
    PageResult<ProblemDetailVO> getAdminProblemPage(int current, int size, String difficulty, String status, String keyword);
    ProblemDetailVO getDetail(Long id);
    Long createProblem(ProblemCreateRequest request);
    void updateProblem(Long id, ProblemCreateRequest request);
    void deleteProblem(Long id);
    PageResult<ProblemDetailVO> searchProblems(int current, int size, String keyword);
}
