package com.iqb.module.solution.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.iqb.common.BusinessException;
import com.iqb.module.solution.dto.ExtendedKnowledgeDTO;
import com.iqb.module.solution.dto.SortItem;
import com.iqb.module.solution.entity.ExtendedKnowledge;
import com.iqb.module.solution.mapper.ExtendedKnowledgeMapper;
import com.iqb.module.solution.service.ExtendedKnowledgeService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class ExtendedKnowledgeServiceImpl implements ExtendedKnowledgeService {

    private final ExtendedKnowledgeMapper extendedKnowledgeMapper;

    @Override
    public List<ExtendedKnowledge> getBySolutionId(Long solutionId) {
        return extendedKnowledgeMapper.selectList(
                new LambdaQueryWrapper<ExtendedKnowledge>()
                        .eq(ExtendedKnowledge::getSolutionId, solutionId)
                        .orderByAsc(ExtendedKnowledge::getTypeCode)
                        .orderByAsc(ExtendedKnowledge::getSortOrder)
        );
    }

    @Override
    @Transactional
    public ExtendedKnowledge create(Long solutionId, ExtendedKnowledgeDTO dto) {
        ExtendedKnowledge ek = new ExtendedKnowledge();
        ek.setSolutionId(solutionId);
        ek.setTypeCode(dto.getTypeCode());
        ek.setSortOrder(dto.getSortOrder() != null ? dto.getSortOrder() : 0);
        ek.setTitle(dto.getTitle());
        ek.setDescription(dto.getDescription());
        ek.setPayload(dto.getPayload());
        extendedKnowledgeMapper.insert(ek);
        return ek;
    }

    @Override
    @Transactional
    public ExtendedKnowledge update(Long id, ExtendedKnowledgeDTO dto) {
        ExtendedKnowledge ek = extendedKnowledgeMapper.selectById(id);
        if (ek == null) {
            throw new BusinessException(404, "拓展知识不存在");
        }
        if (dto.getTypeCode() != null) ek.setTypeCode(dto.getTypeCode());
        if (dto.getSortOrder() != null) ek.setSortOrder(dto.getSortOrder());
        if (dto.getTitle() != null) ek.setTitle(dto.getTitle());
        if (dto.getDescription() != null) ek.setDescription(dto.getDescription());
        if (dto.getPayload() != null) ek.setPayload(dto.getPayload());
        extendedKnowledgeMapper.updateById(ek);
        return ek;
    }

    @Override
    @Transactional
    public void delete(Long id) {
        extendedKnowledgeMapper.deleteById(id);
    }

    @Override
    @Transactional
    public void sort(List<SortItem> items) {
        for (SortItem item : items) {
            ExtendedKnowledge ek = extendedKnowledgeMapper.selectById(item.getId());
            if (ek != null) {
                ek.setSortOrder(item.getSortOrder());
                extendedKnowledgeMapper.updateById(ek);
            }
        }
    }
}
