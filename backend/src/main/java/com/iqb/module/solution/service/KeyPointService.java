package com.iqb.module.solution.service;

import com.iqb.module.solution.dto.KeyPointDTO;
import com.iqb.module.solution.dto.SortItem;
import com.iqb.module.solution.entity.KeyPoint;

import java.util.List;

public interface KeyPointService {
    List<KeyPoint> getBySolutionId(Long solutionId);
    KeyPoint create(Long solutionId, KeyPointDTO dto);
    KeyPoint update(Long id, KeyPointDTO dto);
    void delete(Long id);
    void sort(List<SortItem> items);
}
