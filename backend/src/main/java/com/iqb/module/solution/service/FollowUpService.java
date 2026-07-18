package com.iqb.module.solution.service;

import com.iqb.module.solution.dto.FollowUpDTO;
import com.iqb.module.solution.dto.FollowUpSortItem;
import com.iqb.module.solution.entity.FollowUp;

import java.util.List;

public interface FollowUpService {
    List<FollowUp> getBySolutionId(Long solutionId);
    FollowUp create(Long solutionId, FollowUpDTO dto);
    FollowUp update(Long id, FollowUpDTO dto);
    void delete(Long id);
    void sort(List<FollowUpSortItem> items);
}
