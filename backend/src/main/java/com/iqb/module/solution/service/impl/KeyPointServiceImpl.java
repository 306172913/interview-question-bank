package com.iqb.module.solution.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.iqb.common.BusinessException;
import com.iqb.module.solution.dto.KeyPointDTO;
import com.iqb.module.solution.dto.SortItem;
import com.iqb.module.solution.entity.KeyPoint;
import com.iqb.module.solution.mapper.KeyPointMapper;
import com.iqb.module.solution.service.KeyPointService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class KeyPointServiceImpl implements KeyPointService {

    private final KeyPointMapper keyPointMapper;

    @Override
    public List<KeyPoint> getBySolutionId(Long solutionId) {
        return keyPointMapper.selectList(
                new LambdaQueryWrapper<KeyPoint>()
                        .eq(KeyPoint::getSolutionId, solutionId)
                        .orderByAsc(KeyPoint::getSortOrder)
        );
    }

    @Override
    @Transactional
    public KeyPoint create(Long solutionId, KeyPointDTO dto) {
        KeyPoint kp = new KeyPoint();
        kp.setSolutionId(solutionId);
        kp.setTitle(dto.getTitle());
        kp.setBrief(dto.getBrief());
        kp.setWeight(dto.getWeight() != null ? dto.getWeight() : "P1");
        kp.setSortOrder(dto.getSortOrder() != null ? dto.getSortOrder() : 0);
        keyPointMapper.insert(kp);
        return kp;
    }

    @Override
    @Transactional
    public KeyPoint update(Long id, KeyPointDTO dto) {
        KeyPoint kp = keyPointMapper.selectById(id);
        if (kp == null) {
            throw new BusinessException(404, "回答重点不存在");
        }
        if (dto.getTitle() != null) kp.setTitle(dto.getTitle());
        if (dto.getBrief() != null) kp.setBrief(dto.getBrief());
        if (dto.getWeight() != null) kp.setWeight(dto.getWeight());
        if (dto.getSortOrder() != null) kp.setSortOrder(dto.getSortOrder());
        keyPointMapper.updateById(kp);
        return kp;
    }

    @Override
    @Transactional
    public void delete(Long id) {
        keyPointMapper.deleteById(id);
    }

    @Override
    @Transactional
    public void sort(List<SortItem> items) {
        for (SortItem item : items) {
            KeyPoint kp = keyPointMapper.selectById(item.getId());
            if (kp != null) {
                kp.setSortOrder(item.getSortOrder());
                keyPointMapper.updateById(kp);
            }
        }
    }
}
