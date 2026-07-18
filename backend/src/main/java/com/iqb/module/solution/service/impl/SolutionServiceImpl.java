package com.iqb.module.solution.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.iqb.common.BusinessException;
import com.iqb.module.problem.entity.Problem;
import com.iqb.module.problem.mapper.ProblemMapper;
import com.iqb.module.solution.dto.SolutionCreateRequest;
import com.iqb.module.solution.dto.SolutionDetailVO;
import com.iqb.module.solution.dto.SortItem;
import com.iqb.module.solution.entity.*;
import com.iqb.module.solution.mapper.*;
import com.iqb.module.solution.service.SolutionService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class SolutionServiceImpl implements SolutionService {

    private final SolutionMapper solutionMapper;
    private final KeyPointMapper keyPointMapper;
    private final FollowUpMapper followUpMapper;
    private final ExtendedKnowledgeMapper extendedKnowledgeMapper;
    private final ProblemMapper problemMapper;

    @Override
    public SolutionDetailVO getDetail(Long id) {
        Solution solution = solutionMapper.selectById(id);
        if (solution == null || solution.getIsDeleted() == 1) {
            throw new BusinessException(404, "题解不存在");
        }

        // Query key points
        List<KeyPoint> keyPoints = keyPointMapper.selectList(
                new LambdaQueryWrapper<KeyPoint>()
                        .eq(KeyPoint::getSolutionId, id)
                        .orderByAsc(KeyPoint::getSortOrder)
        );

        // Query follow-ups and build tree
        List<FollowUp> allFollowUps = followUpMapper.selectList(
                new LambdaQueryWrapper<FollowUp>()
                        .eq(FollowUp::getSolutionId, id)
                        .orderByAsc(FollowUp::getDepth)
                        .orderByAsc(FollowUp::getSortOrder)
        );
        List<FollowUp> followUpTree = buildFollowUpTree(allFollowUps);

        // Query extended knowledge
        List<ExtendedKnowledge> extendedList = extendedKnowledgeMapper.selectList(
                new LambdaQueryWrapper<ExtendedKnowledge>()
                        .eq(ExtendedKnowledge::getSolutionId, id)
                        .orderByAsc(ExtendedKnowledge::getTypeCode)
                        .orderByAsc(ExtendedKnowledge::getSortOrder)
        );

        Problem problem = problemMapper.selectById(solution.getProblemId());
        String problemTitle = problem != null ? problem.getTitle() : null;

        return SolutionDetailVO.from(solution, problemTitle, keyPoints, followUpTree, extendedList);
    }

    @Override
    @Transactional
    public Long createSolution(Long problemId, SolutionCreateRequest request) {
        Solution solution = new Solution();
        solution.setProblemId(problemId);
        solution.setTitle(request.getTitle());
        solution.setContent(request.getContent());
        solution.setLanguage(request.getLanguage() != null ? request.getLanguage() : "Java");
        solution.setTimeComplexity(request.getTimeComplexity());
        solution.setSpaceComplexity(request.getSpaceComplexity());
        solution.setApproach(request.getApproach() != null ? request.getApproach() : "general");
        solution.setSortOrder(request.getSortOrder() != null ? request.getSortOrder() : 0);
        solutionMapper.insert(solution);
        return solution.getId();
    }

    @Override
    @Transactional
    public void updateSolution(Long id, SolutionCreateRequest request) {
        Solution solution = solutionMapper.selectById(id);
        if (solution == null) {
            throw new BusinessException(404, "题解不存在");
        }
        solution.setTitle(request.getTitle());
        solution.setContent(request.getContent());
        if (request.getLanguage() != null) solution.setLanguage(request.getLanguage());
        if (request.getTimeComplexity() != null) solution.setTimeComplexity(request.getTimeComplexity());
        if (request.getSpaceComplexity() != null) solution.setSpaceComplexity(request.getSpaceComplexity());
        if (request.getApproach() != null) solution.setApproach(request.getApproach());
        if (request.getSortOrder() != null) solution.setSortOrder(request.getSortOrder());
        solutionMapper.updateById(solution);
    }

    @Override
    @Transactional
    public void deleteSolution(Long id) {
        Solution solution = solutionMapper.selectById(id);
        if (solution == null) {
            throw new BusinessException(404, "题解不存在");
        }
        // Cascade soft delete sub-entities
        cascadeDelete(id);
        solutionMapper.deleteById(id);
    }

    private void cascadeDelete(Long solutionId) {
        List<KeyPoint> kps = keyPointMapper.selectList(
                new LambdaQueryWrapper<KeyPoint>().eq(KeyPoint::getSolutionId, solutionId)
        );
        for (KeyPoint kp : kps) {
            keyPointMapper.deleteById(kp.getId());
        }
        List<FollowUp> fus = followUpMapper.selectList(
                new LambdaQueryWrapper<FollowUp>().eq(FollowUp::getSolutionId, solutionId)
        );
        for (FollowUp fu : fus) {
            followUpMapper.deleteById(fu.getId());
        }
        List<ExtendedKnowledge> eks = extendedKnowledgeMapper.selectList(
                new LambdaQueryWrapper<ExtendedKnowledge>().eq(ExtendedKnowledge::getSolutionId, solutionId)
        );
        for (ExtendedKnowledge ek : eks) {
            extendedKnowledgeMapper.deleteById(ek.getId());
        }
    }

    @Override
    public List<SolutionDetailVO> getByProblemId(Long problemId) {
        List<Solution> solutions = solutionMapper.selectByProblemId(problemId);
        return solutions.stream()
                .map(s -> SolutionDetailVO.from(s, null, null, null, null))
                .collect(Collectors.toList());
    }

    @Override
    @Transactional
    public void sortSolutions(List<SortItem> items) {
        for (SortItem item : items) {
            Solution s = solutionMapper.selectById(item.getId());
            if (s != null) {
                s.setSortOrder(item.getSortOrder());
                solutionMapper.updateById(s);
            }
        }
    }

    /**
     * Build follow-up tree: filter roots (parentId==null), then recursively attach children.
     */
    private List<FollowUp> buildFollowUpTree(List<FollowUp> all) {
        Map<Long, List<FollowUp>> parentMap = all.stream()
                .filter(f -> f.getParentId() != null)
                .collect(Collectors.groupingBy(FollowUp::getParentId));

        List<FollowUp> roots = all.stream()
                .filter(f -> f.getParentId() == null)
                .collect(Collectors.toList());

        for (FollowUp root : roots) {
            root.setChildren(buildSubTree(root.getId(), parentMap));
        }
        return roots;
    }

    private List<FollowUp> buildSubTree(Long parentId, Map<Long, List<FollowUp>> parentMap) {
        List<FollowUp> children = parentMap.getOrDefault(parentId, Collections.emptyList());
        for (FollowUp child : children) {
            child.setChildren(buildSubTree(child.getId(), parentMap));
        }
        return children;
    }
}
