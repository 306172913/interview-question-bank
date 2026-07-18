package com.iqb.module.solution.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.iqb.common.BusinessException;
import com.iqb.module.solution.dto.FollowUpDTO;
import com.iqb.module.solution.dto.FollowUpSortItem;
import com.iqb.module.solution.entity.FollowUp;
import com.iqb.module.solution.mapper.FollowUpMapper;
import com.iqb.module.solution.service.FollowUpService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class FollowUpServiceImpl implements FollowUpService {

    private final FollowUpMapper followUpMapper;

    @Override
    public List<FollowUp> getBySolutionId(Long solutionId) {
        List<FollowUp> all = followUpMapper.selectList(
                new LambdaQueryWrapper<FollowUp>()
                        .eq(FollowUp::getSolutionId, solutionId)
                        .orderByAsc(FollowUp::getDepth)
                        .orderByAsc(FollowUp::getSortOrder)
        );
        return buildTree(all);
    }

    @Override
    @Transactional
    public FollowUp create(Long solutionId, FollowUpDTO dto) {
        int depth = dto.getDepth() != null ? dto.getDepth() : 1;
        if (depth > 3) {
            throw new BusinessException(400, "追问深度不能超过3级");
        }
        if (dto.getParentId() != null) {
            FollowUp parent = followUpMapper.selectById(dto.getParentId());
            if (parent == null) {
                throw new BusinessException(404, "父追问不存在");
            }
            if (parent.getDepth() >= 3) {
                throw new BusinessException(400, "父追问已达最大深度，无法添加子追问");
            }
        }
        FollowUp fu = new FollowUp();
        fu.setSolutionId(solutionId);
        fu.setParentId(dto.getParentId());
        fu.setDepth(depth);
        fu.setSortOrder(dto.getSortOrder() != null ? dto.getSortOrder() : 0);
        fu.setTriggerContext(dto.getTriggerContext());
        fu.setQuestion(dto.getQuestion());
        fu.setHint(dto.getHint());
        fu.setReferenceAnswer(dto.getReferenceAnswer());
        fu.setDifficulty(dto.getDifficulty() != null ? dto.getDifficulty() : "Medium");
        followUpMapper.insert(fu);
        return fu;
    }

    @Override
    @Transactional
    public FollowUp update(Long id, FollowUpDTO dto) {
        FollowUp fu = followUpMapper.selectById(id);
        if (fu == null) {
            throw new BusinessException(404, "追问不存在");
        }
        if (dto.getParentId() != null) fu.setParentId(dto.getParentId());
        if (dto.getDepth() != null) fu.setDepth(dto.getDepth());
        if (dto.getSortOrder() != null) fu.setSortOrder(dto.getSortOrder());
        if (dto.getTriggerContext() != null) fu.setTriggerContext(dto.getTriggerContext());
        if (dto.getQuestion() != null) fu.setQuestion(dto.getQuestion());
        if (dto.getHint() != null) fu.setHint(dto.getHint());
        if (dto.getReferenceAnswer() != null) fu.setReferenceAnswer(dto.getReferenceAnswer());
        if (dto.getDifficulty() != null) fu.setDifficulty(dto.getDifficulty());
        followUpMapper.updateById(fu);
        return fu;
    }

    @Override
    @Transactional
    public void delete(Long id) {
        FollowUp fu = followUpMapper.selectById(id);
        if (fu == null) {
            throw new BusinessException(404, "追问不存在");
        }
        // Cascade delete children
        deleteChildren(id);
        followUpMapper.deleteById(id);
    }

    private void deleteChildren(Long parentId) {
        List<FollowUp> children = followUpMapper.selectList(
                new LambdaQueryWrapper<FollowUp>().eq(FollowUp::getParentId, parentId)
        );
        for (FollowUp child : children) {
            deleteChildren(child.getId());
            followUpMapper.deleteById(child.getId());
        }
    }

    @Override
    @Transactional
    public void sort(List<FollowUpSortItem> items) {
        for (FollowUpSortItem item : items) {
            FollowUp fu = followUpMapper.selectById(item.getId());
            if (fu != null) {
                if (item.getParentId() != null) fu.setParentId(item.getParentId());
                if (item.getDepth() != null) fu.setDepth(item.getDepth());
                fu.setSortOrder(item.getSortOrder());
                followUpMapper.updateById(fu);
            }
        }
    }

    private List<FollowUp> buildTree(List<FollowUp> all) {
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
