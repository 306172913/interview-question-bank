package com.iqb.module.problem.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.iqb.common.BusinessException;
import com.iqb.common.PageResult;
import com.iqb.module.problem.dto.ProblemCreateRequest;
import com.iqb.module.problem.dto.ProblemDetailVO;
import com.iqb.module.problem.dto.SolutionSummaryVO;
import com.iqb.module.problem.entity.Problem;
import com.iqb.module.problem.mapper.ProblemMapper;
import com.iqb.module.problem.service.ProblemService;
import com.iqb.module.solution.entity.ExtendedKnowledge;
import com.iqb.module.solution.entity.FollowUp;
import com.iqb.module.solution.entity.KeyPoint;
import com.iqb.module.solution.entity.Solution;
import com.iqb.module.solution.mapper.ExtendedKnowledgeMapper;
import com.iqb.module.solution.mapper.FollowUpMapper;
import com.iqb.module.solution.mapper.KeyPointMapper;
import com.iqb.module.solution.mapper.SolutionMapper;
import com.iqb.module.tag.entity.ProblemTag;
import com.iqb.module.tag.entity.Tag;
import com.iqb.module.tag.mapper.ProblemTagMapper;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ProblemServiceImpl implements ProblemService {

    private final ProblemMapper problemMapper;
    private final ProblemTagMapper problemTagMapper;
    private final SolutionMapper solutionMapper;
    private final KeyPointMapper keyPointMapper;
    private final FollowUpMapper followUpMapper;
    private final ExtendedKnowledgeMapper extendedKnowledgeMapper;
    private final HttpServletRequest httpRequest;

    @Override
    public PageResult<ProblemDetailVO> getProblemPage(int current, int size, String difficulty, String tagIds, String keyword, String sort) {
        Page<Problem> page = new Page<>(current, size);
        Long tagId = null;
        if (tagIds != null && !tagIds.isEmpty()) {
            tagId = Long.parseLong(tagIds.split(",")[0]);
        }
        IPage<Problem> result = problemMapper.selectProblemPage(page, difficulty, tagId, keyword, sort);

        List<ProblemDetailVO> vos = enrichProblemsWithTags(result.getRecords());
        return buildPageResult(vos, result.getTotal(), current, size);
    }

    private PageResult<ProblemDetailVO> buildPageResult(List<ProblemDetailVO> records, long total, long current, long size) {
        long pages = size > 0 ? (total + size - 1) / size : 0;
        PageResult<ProblemDetailVO> pr = new PageResult<>();
        pr.setRecords(records);
        pr.setTotal(total);
        pr.setCurrent(current);
        pr.setSize(size);
        pr.setPages(pages);
        return pr;
    }

    @Override
    public PageResult<ProblemDetailVO> getAdminProblemPage(int current, int size, String difficulty, String status, String keyword) {
        Page<Problem> page = new Page<>(current, size);
        IPage<Problem> result = problemMapper.selectAdminProblemPage(page, difficulty, null, keyword, null);
        List<ProblemDetailVO> vos = enrichProblemsWithTags(result.getRecords());
        return buildPageResult(vos, result.getTotal(), current, size);
    }

    @Override
    public ProblemDetailVO getDetail(Long id) {
        Problem problem = problemMapper.selectById(id);
        if (problem == null || problem.getIsDeleted() == 1) {
            throw new BusinessException(404, "题目不存在");
        }
        // Atomic increment view count (prevents race condition)
        problemMapper.incrementViewCount(id);

        List<Tag> tags = problemMapper.selectTagsByProblemId(id);
        List<Solution> solutions = solutionMapper.selectByProblemId(id);
        List<SolutionSummaryVO> solutionSummaries = solutions.stream()
                .map(SolutionSummaryVO::from)
                .collect(Collectors.toList());

        Problem prev = problemMapper.selectPrevProblem(id);
        Problem next = problemMapper.selectNextProblem(id);

        return ProblemDetailVO.from(problem, tags, solutionSummaries, prev, next);
    }

    @Override
    @Transactional
    public Long createProblem(ProblemCreateRequest request) {
        Problem problem = new Problem();
        problem.setTitle(request.getTitle());
        problem.setDescription(request.getDescription());
        problem.setDifficulty(request.getDifficulty());
        problem.setWeight(request.getWeight() != null ? request.getWeight() : 3);
        problem.setStatus(request.getStatus() != null ? request.getStatus() : "draft");
        Long userId = (Long) httpRequest.getAttribute("userId");
        problem.setAuthorId(userId != null ? userId : 1L);
        problem.setViewCount(0);
        problemMapper.insert(problem);

        // Save tag associations
        if (request.getTagIds() != null && !request.getTagIds().isEmpty()) {
            for (Long tagId : request.getTagIds()) {
                ProblemTag pt = new ProblemTag();
                pt.setProblemId(problem.getId());
                pt.setTagId(tagId);
                problemTagMapper.insert(pt);
            }
        }
        return problem.getId();
    }

    @Override
    @Transactional
    public void updateProblem(Long id, ProblemCreateRequest request) {
        Problem problem = problemMapper.selectById(id);
        if (problem == null) {
            throw new BusinessException(404, "题目不存在");
        }
        problem.setTitle(request.getTitle());
        problem.setDescription(request.getDescription());
        problem.setDifficulty(request.getDifficulty());
        if (request.getWeight() != null) problem.setWeight(request.getWeight());
        if (request.getStatus() != null) problem.setStatus(request.getStatus());
        problemMapper.updateById(problem);

        // Update tag associations: delete old, insert new
        problemTagMapper.delete(
                new LambdaQueryWrapper<ProblemTag>().eq(ProblemTag::getProblemId, id)
        );
        if (request.getTagIds() != null && !request.getTagIds().isEmpty()) {
            for (Long tagId : request.getTagIds()) {
                ProblemTag pt = new ProblemTag();
                pt.setProblemId(id);
                pt.setTagId(tagId);
                problemTagMapper.insert(pt);
            }
        }
    }

    @Override
    @Transactional
    public void deleteProblem(Long id) {
        Problem problem = problemMapper.selectById(id);
        if (problem == null) {
            throw new BusinessException(404, "题目不存在");
        }
        // Cascade soft delete solutions and their sub-entities
        List<Solution> solutions = solutionMapper.selectByProblemId(id);
        for (Solution s : solutions) {
            cascadeDeleteSolution(s.getId());
        }
        // Delete problem_tag associations
        problemTagMapper.delete(
                new LambdaQueryWrapper<ProblemTag>().eq(ProblemTag::getProblemId, id)
        );
        // Soft delete problem
        problemMapper.deleteById(id);
    }

    private void cascadeDeleteSolution(Long solutionId) {
        Solution s = new Solution();
        s.setId(solutionId);
        s.setIsDeleted(1);
        solutionMapper.updateById(s);

        // Soft delete key points
        List<KeyPoint> kps = keyPointMapper.selectList(
                new LambdaQueryWrapper<KeyPoint>().eq(KeyPoint::getSolutionId, solutionId)
        );
        for (KeyPoint kp : kps) {
            kp.setIsDeleted(1);
            keyPointMapper.updateById(kp);
        }

        // Soft delete follow-ups
        List<FollowUp> fus = followUpMapper.selectList(
                new LambdaQueryWrapper<FollowUp>().eq(FollowUp::getSolutionId, solutionId)
        );
        for (FollowUp fu : fus) {
            fu.setIsDeleted(1);
            followUpMapper.updateById(fu);
        }

        // Soft delete extended knowledge
        List<ExtendedKnowledge> eks = extendedKnowledgeMapper.selectList(
                new LambdaQueryWrapper<ExtendedKnowledge>().eq(ExtendedKnowledge::getSolutionId, solutionId)
        );
        for (ExtendedKnowledge ek : eks) {
            ek.setIsDeleted(1);
            extendedKnowledgeMapper.updateById(ek);
        }
    }

    @Override
    public PageResult<ProblemDetailVO> searchProblems(int current, int size, String keyword) {
        Page<Problem> page = new Page<>(current, size);
        IPage<Problem> result = problemMapper.searchProblems(page, keyword);
        List<ProblemDetailVO> vos = enrichProblemsWithTags(result.getRecords());
        return buildPageResult(vos, result.getTotal(), current, size);
    }

    private List<ProblemDetailVO> enrichProblemsWithTags(List<Problem> problems) {
        if (problems.isEmpty()) return Collections.emptyList();
        // Batch query to avoid N+1
        List<Long> problemIds = problems.stream().map(Problem::getId).toList();
        List<Tag> allTags = problemMapper.selectTagsByProblemIds(problemIds);
        // Group tags by problem ID (Tag needs a transient problemId field for grouping)
        Map<Long, List<Tag>> tagMap = new HashMap<>();
        for (Tag tag : allTags) {
            Long pid = tag.getProblemId();
            if (pid != null) {
                tagMap.computeIfAbsent(pid, k -> new ArrayList<>()).add(tag);
            }
        }
        return problems.stream()
                .map(p -> ProblemDetailVO.fromList(p,
                        tagMap.getOrDefault(p.getId(), Collections.emptyList()),
                        p.getSolutionCount()))
                .collect(Collectors.toList());
    }
}
