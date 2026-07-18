package com.iqb.module.source.controller;

import com.iqb.common.Result;
import com.iqb.module.source.dto.ClassInfo;
import com.iqb.module.source.dto.PackageChildrenDTO;
import com.iqb.module.source.dto.PackageTreeNode;
import com.iqb.module.source.dto.SourceContentVO;
import com.iqb.module.source.dto.VersionSearchResult;
import com.iqb.module.source.service.SourceService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/source")
@RequiredArgsConstructor
public class SourceController {

    private final SourceService sourceService;

    @GetMapping("/versions")
    public Result<List<String>> versions() {
        return Result.success(sourceService.getVersions());
    }

    @GetMapping("/packages")
    public Result<List<PackageTreeNode>> packages(@RequestParam(defaultValue = "jdk-17") String version) {
        return Result.success(sourceService.getPackageTree(version));
    }

    @GetMapping("/classes")
    public Result<List<ClassInfo>> classes(
            @RequestParam(defaultValue = "jdk-17") String version,
            @RequestParam String packageName) {
        return Result.success(sourceService.getClasses(version, packageName));
    }

    @GetMapping("/content")
    public Result<SourceContentVO> content(
            @RequestParam(defaultValue = "jdk-17") String version,
            @RequestParam String className,
            @RequestParam(required = false) Integer line) {
        return Result.success(sourceService.getContent(version, className, line));
    }

    @GetMapping("/children")
    public Result<PackageChildrenDTO> children(
            @RequestParam(defaultValue = "jdk-17") String version,
            @RequestParam(defaultValue = "") String packagePath) {
        return Result.success(sourceService.getPackageChildren(version, packagePath));
    }

    @GetMapping("/search")
    public Result<List<VersionSearchResult>> search(@RequestParam String className) {
        return Result.success(sourceService.search(className));
    }
}
