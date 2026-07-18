package com.iqb.module.source.controller;

import com.iqb.common.Result;
import com.iqb.module.source.config.SourceProjectConfig;
import com.iqb.module.source.dto.*;
import com.iqb.module.source.service.SourceService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/source")
@RequiredArgsConstructor
public class SourceController {

    private final SourceService sourceService;

    @GetMapping("/projects")
    public Result<List<SourceProjectConfig.Project>> projects() {
        return Result.success(sourceService.getProjects());
    }

    @GetMapping("/versions")
    public Result<List<String>> versions(@RequestParam(defaultValue = "jdk") String project) {
        return Result.success(sourceService.getVersions(project));
    }

    @GetMapping("/packages")
    public Result<List<PackageTreeNode>> packages(
            @RequestParam(defaultValue = "jdk") String project,
            @RequestParam(defaultValue = "jdk-21") String version) {
        return Result.success(sourceService.getPackageTree(project, version));
    }

    @GetMapping("/children")
    public Result<PackageChildrenDTO> children(
            @RequestParam(defaultValue = "jdk") String project,
            @RequestParam(defaultValue = "jdk-21") String version,
            @RequestParam(defaultValue = "") String packagePath) {
        return Result.success(sourceService.getPackageChildren(project, version, packagePath));
    }

    @GetMapping("/classes")
    public Result<List<ClassInfo>> classes(
            @RequestParam(defaultValue = "jdk") String project,
            @RequestParam(defaultValue = "jdk-21") String version,
            @RequestParam String packageName) {
        return Result.success(sourceService.getClasses(project, version, packageName));
    }

    @GetMapping("/content")
    public Result<SourceContentVO> content(
            @RequestParam(defaultValue = "jdk") String project,
            @RequestParam(defaultValue = "jdk-21") String version,
            @RequestParam String className,
            @RequestParam(required = false) Integer line) {
        return Result.success(sourceService.getContent(project, version, className, line));
    }

    @GetMapping("/search")
    public Result<List<VersionSearchResult>> search(
            @RequestParam(defaultValue = "jdk") String project,
            @RequestParam String className) {
        return Result.success(sourceService.search(project, className));
    }
}
