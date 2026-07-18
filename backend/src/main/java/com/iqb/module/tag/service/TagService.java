package com.iqb.module.tag.service;

import com.iqb.module.tag.entity.Tag;

import java.util.List;

public interface TagService {
    List<Tag> getAll();
    List<Tag> getByCategory(String category);
    Tag createTag(String name, String category, String color, Integer sortOrder);
    Tag updateTag(Long id, String name, String category, String color, Integer sortOrder);
    void deleteTag(Long id);
    void mergeTags(Long sourceId, Long targetId);
}
