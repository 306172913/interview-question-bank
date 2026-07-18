package com.iqb.module.solution.service;

import com.iqb.module.solution.dto.ExtendedKnowledgeDTO;
import com.iqb.module.solution.dto.SortItem;
import com.iqb.module.solution.entity.ExtendedKnowledge;

import java.util.List;

public interface ExtendedKnowledgeService {
    List<ExtendedKnowledge> getBySolutionId(Long solutionId);
    ExtendedKnowledge create(Long solutionId, ExtendedKnowledgeDTO dto);
    ExtendedKnowledge update(Long id, ExtendedKnowledgeDTO dto);
    void delete(Long id);
    void sort(List<SortItem> items);
}
