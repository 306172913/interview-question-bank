package com.iqb.module.tag.controller;

import com.iqb.common.Result;
import com.iqb.module.tag.dto.TagCreateRequest;
import com.iqb.module.tag.dto.TagMergeRequest;
import com.iqb.module.tag.entity.Tag;
import com.iqb.module.tag.service.TagService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/admin/tags")
@RequiredArgsConstructor
public class AdminTagController {

    private final TagService tagService;

    @GetMapping
    public Result<List<Tag>> list(@RequestParam(required = false) String category) {
        List<Tag> tags;
        if (category != null && !category.isEmpty()) {
            tags = tagService.getByCategory(category);
        } else {
            tags = tagService.getAll();
        }
        return Result.success(tags);
    }

    @PostMapping
    public Result<Tag> create(@Valid @RequestBody TagCreateRequest request) {
        Tag tag = tagService.createTag(
                request.getName(), request.getCategory(),
                request.getColor(), request.getSortOrder()
        );
        return Result.success(tag);
    }

    @PutMapping("/{id}")
    public Result<Tag> update(@PathVariable Long id, @Valid @RequestBody TagCreateRequest request) {
        Tag tag = tagService.updateTag(
                id, request.getName(), request.getCategory(),
                request.getColor(), request.getSortOrder()
        );
        return Result.success(tag);
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        tagService.deleteTag(id);
        return Result.success("删除成功", null);
    }

    @PostMapping("/merge")
    public Result<Void> merge(@Valid @RequestBody TagMergeRequest request) {
        tagService.mergeTags(request.getSourceId(), request.getTargetId());
        return Result.success("合并成功", null);
    }
}
