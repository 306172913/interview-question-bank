package com.iqb.module.tag.controller;

import com.iqb.common.Result;
import com.iqb.module.tag.entity.Tag;
import com.iqb.module.tag.service.TagService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/tags")
@RequiredArgsConstructor
public class TagController {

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
}
