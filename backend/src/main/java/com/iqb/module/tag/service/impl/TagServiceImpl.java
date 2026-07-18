package com.iqb.module.tag.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.iqb.common.BusinessException;
import com.iqb.module.tag.entity.ProblemTag;
import com.iqb.module.tag.entity.Tag;
import com.iqb.module.tag.mapper.ProblemTagMapper;
import com.iqb.module.tag.mapper.TagMapper;
import com.iqb.module.tag.service.TagService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class TagServiceImpl implements TagService {

    private final TagMapper tagMapper;
    private final ProblemTagMapper problemTagMapper;

    @Override
    public List<Tag> getAll() {
        return tagMapper.selectAllWithProblemCount();
    }

    @Override
    public List<Tag> getByCategory(String category) {
        return tagMapper.selectByCategory(category);
    }

    @Override
    @Transactional
    public Tag createTag(String name, String category, String color, Integer sortOrder) {
        Long count = tagMapper.selectCount(
                new LambdaQueryWrapper<Tag>().eq(Tag::getName, name)
        );
        if (count > 0) {
            throw new BusinessException(409, "标签名已存在");
        }
        Tag tag = new Tag();
        tag.setName(name);
        tag.setCategory(category);
        tag.setColor(color != null ? color : "#409EFF");
        tag.setSortOrder(sortOrder != null ? sortOrder : 0);
        tagMapper.insert(tag);
        return tag;
    }

    @Override
    @Transactional
    public Tag updateTag(Long id, String name, String category, String color, Integer sortOrder) {
        Tag tag = tagMapper.selectById(id);
        if (tag == null) {
            throw new BusinessException(404, "标签不存在");
        }
        if (name != null && !name.equals(tag.getName())) {
            Long count = tagMapper.selectCount(
                    new LambdaQueryWrapper<Tag>().eq(Tag::getName, name).ne(Tag::getId, id)
            );
            if (count > 0) {
                throw new BusinessException(409, "标签名已存在");
            }
            tag.setName(name);
        }
        if (category != null) tag.setCategory(category);
        if (color != null) tag.setColor(color);
        if (sortOrder != null) tag.setSortOrder(sortOrder);
        tagMapper.updateById(tag);
        return tag;
    }

    @Override
    @Transactional
    public void deleteTag(Long id) {
        Tag tag = tagMapper.selectById(id);
        if (tag == null) {
            throw new BusinessException(404, "标签不存在");
        }
        // Delete problem_tag associations
        problemTagMapper.delete(
                new LambdaQueryWrapper<ProblemTag>().eq(ProblemTag::getTagId, id)
        );
        // Soft delete tag
        tagMapper.deleteById(id);
    }

    @Override
    @Transactional
    public void mergeTags(Long sourceId, Long targetId) {
        Tag source = tagMapper.selectById(sourceId);
        Tag target = tagMapper.selectById(targetId);
        if (source == null || target == null) {
            throw new BusinessException(404, "标签不存在");
        }
        // Move all problem_tag records from source to target (skip duplicates)
        List<ProblemTag> sourceTags = problemTagMapper.selectList(
                new LambdaQueryWrapper<ProblemTag>().eq(ProblemTag::getTagId, sourceId)
        );
        for (ProblemTag pt : sourceTags) {
            Long exists = problemTagMapper.selectCount(
                    new LambdaQueryWrapper<ProblemTag>()
                            .eq(ProblemTag::getProblemId, pt.getProblemId())
                            .eq(ProblemTag::getTagId, targetId)
            );
            if (exists == 0) {
                pt.setTagId(targetId);
                problemTagMapper.updateById(pt);
            } else {
                problemTagMapper.deleteById(pt.getId());
            }
        }
        // Soft delete source tag
        tagMapper.deleteById(sourceId);
    }
}
