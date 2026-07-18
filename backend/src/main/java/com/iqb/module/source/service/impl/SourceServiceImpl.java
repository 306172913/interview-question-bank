package com.iqb.module.source.service.impl;

import cn.hutool.core.util.StrUtil;
import com.iqb.common.BusinessException;
import com.iqb.module.source.dto.ClassInfo;
import com.iqb.module.source.dto.PackageChildrenDTO;
import com.iqb.module.source.dto.PackageTreeNode;
import com.iqb.module.source.dto.SourceContentVO;
import com.iqb.module.source.dto.VersionSearchResult;
import com.iqb.module.source.service.SourceService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.File;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.*;
import java.util.stream.Collectors;

@Slf4j
@Service
public class SourceServiceImpl implements SourceService {

    @Value("${source.base-dir:D:/project/interview-question-bank/data/sources}")
    private String baseDir;

    @Value("${source.versions:jdk-8,jdk-11,jdk-17,jdk-21}")
    private String versionsStr;

    @Override
    public List<String> getVersions() {
        return StrUtil.split(versionsStr, ',')
                .stream()
                .map(String::trim)
                .collect(Collectors.toList());
    }

    // ──────────────────────────────────────────────
    //  Package Tree — root packages only (lazy load foundation)
    // ──────────────────────────────────────────────

    @Override
    public List<PackageTreeNode> getPackageTree(String version) {
        Path versionDir = getVersionDir(version);
        if (!Files.exists(versionDir)) {
            throw new BusinessException(404, "版本 " + version + " 的源码数据尚未就绪");
        }

        Set<String> rootPackages = new LinkedHashSet<>();
        File[] moduleDirs = versionDir.toFile().listFiles(File::isDirectory);
        if (moduleDirs == null) return Collections.emptyList();

        for (File moduleDir : moduleDirs) {
            File[] pkgDirs = moduleDir.listFiles(File::isDirectory);
            if (pkgDirs == null) continue;
            for (File pkgDir : pkgDirs) {
                rootPackages.add(pkgDir.getName());
            }
        }

        List<PackageTreeNode> roots = new ArrayList<>();
        for (String pkg : rootPackages) {
            roots.add(new PackageTreeNode(pkg, pkg, "package"));
        }
        roots.sort(Comparator.comparing(PackageTreeNode::getName));
        return roots;
    }

    // ──────────────────────────────────────────────
    //  Lazy children — sub-packages + classes under a package
    // ──────────────────────────────────────────────

    @Override
    public PackageChildrenDTO getPackageChildren(String version, String packagePath) {
        Path versionDir = getVersionDir(version);
        if (!Files.exists(versionDir)) {
            throw new BusinessException(404, "版本 " + version + " 的源码数据尚未就绪");
        }

        String relPath = packagePath.isEmpty() ? "" : packagePath.replace('.', File.separatorChar);
        Set<String> subPackages = new LinkedHashSet<>();
        Set<String> classes = new LinkedHashSet<>();

        File[] moduleDirs = versionDir.toFile().listFiles(File::isDirectory);
        if (moduleDirs == null) return new PackageChildrenDTO();

        for (File moduleDir : moduleDirs) {
            Path targetDir = relPath.isEmpty()
                    ? moduleDir.toPath()
                    : moduleDir.toPath().resolve(relPath);
            if (!Files.isDirectory(targetDir)) continue;

            File[] entries = targetDir.toFile().listFiles();
            if (entries == null) continue;

            for (File entry : entries) {
                if (entry.isDirectory()) {
                    String childPkg = packagePath.isEmpty()
                            ? entry.getName()
                            : packagePath + "." + entry.getName();
                    subPackages.add(childPkg);
                } else if (entry.getName().endsWith(".java")) {
                    classes.add(entry.getName().replace(".java", ""));
                }
            }
        }

        PackageChildrenDTO dto = new PackageChildrenDTO();
        dto.setPackages(new ArrayList<>(subPackages));
        dto.getPackages().sort(Comparator.naturalOrder());
        dto.setClasses(new ArrayList<>(classes));
        dto.getClasses().sort(Comparator.naturalOrder());
        return dto;
    }

    // ──────────────────────────────────────────────
    //  Classes (existing — unchanged)
    // ──────────────────────────────────────────────

    @Override
    public List<ClassInfo> getClasses(String version, String packageName) {
        Path versionDir = getVersionDir(version);
        String packagePath = packageName.replace('.', File.separatorChar);

        List<ClassInfo> results = new ArrayList<>();
        File[] moduleDirs = versionDir.toFile().listFiles(File::isDirectory);
        if (moduleDirs == null) return Collections.emptyList();

        for (File moduleDir : moduleDirs) {
            Path pkgDir = moduleDir.toPath().resolve(packagePath);
            if (Files.exists(pkgDir) && Files.isDirectory(pkgDir)) {
                File[] files = pkgDir.toFile().listFiles((dir, name) -> name.endsWith(".java"));
                if (files != null) {
                    for (File f : files) {
                        String className = f.getName().replace(".java", "");
                        String relativePath = versionDir.relativize(f.toPath()).toString().replace(File.separatorChar, '/');
                        results.add(new ClassInfo(className, relativePath));
                    }
                }
            }
        }
        results.sort(Comparator.comparing(ClassInfo::getName));
        return results;
    }

    // ──────────────────────────────────────────────
    //  Content (existing — unchanged)
    // ──────────────────────────────────────────────

    @Override
    public SourceContentVO getContent(String version, String className, Integer line) {
        Path versionDir = getVersionDir(version);
        File found = findJavaFile(versionDir.toFile(), className);
        if (found == null) {
            throw new BusinessException(404, "未找到类: " + className + " (版本: " + version + ")");
        }
        Path filePath = found.toPath();

        try {
            String content = Files.readString(filePath, StandardCharsets.UTF_8);
            int totalLines = content.split("\n").length;

            SourceContentVO vo = new SourceContentVO();
            vo.setClassName(className);
            vo.setVersion(version);
            vo.setLines(totalLines);
            vo.setSource(content);
            if (line != null && line > 0 && line <= totalLines) {
                vo.setHighlightLine(line);
            }
            return vo;
        } catch (Exception e) {
            log.error("Failed to read source file: {}", filePath, e);
            throw new BusinessException(500, "读取源码文件失败");
        }
    }

    // ──────────────────────────────────────────────
    //  Search (existing — unchanged)
    // ──────────────────────────────────────────────

    @Override
    public List<VersionSearchResult> search(String className) {
        List<String> versions = StrUtil.split(versionsStr, ',');
        List<VersionSearchResult> results = new ArrayList<>();

        for (String version : versions) {
            version = version.trim();
            Path versionDir = getVersionDir(version);
            if (!Files.exists(versionDir)) {
                results.add(new VersionSearchResult(version, null, false));
                continue;
            }
            File found = findJavaFile(versionDir.toFile(), className);
            if (found != null) {
                String relativePath = versionDir.relativize(found.toPath()).toString().replace(File.separatorChar, '/');
                results.add(new VersionSearchResult(version, relativePath, true));
            } else {
                results.add(new VersionSearchResult(version, null, false));
            }
        }
        return results;
    }

    // ──────────────────────────────────────────────
    //  Helpers
    // ──────────────────────────────────────────────

    private Path getVersionDir(String version) {
        return Path.of(baseDir, version);
    }

    private File findJavaFile(File dir, String className) {
        String simpleName = className.contains(".")
                ? className.substring(className.lastIndexOf('.') + 1)
                : className;
        String fileName = simpleName + ".java";

        String classPath = className.replace('.', File.separatorChar) + ".java";
        File[] moduleDirs = dir.listFiles(File::isDirectory);
        if (moduleDirs != null) {
            for (File moduleDir : moduleDirs) {
                File exactFile = new File(moduleDir, classPath);
                if (exactFile.exists()) return exactFile;
            }
        }

        File flatFile = new File(dir, classPath);
        if (flatFile.exists()) return flatFile;

        // Fallback: recursive file walk (simpler than Hutool dep for just this)
        return findByName(dir, fileName);
    }

    private File findByName(File dir, String name) {
        File[] children = dir.listFiles();
        if (children == null) return null;
        for (File child : children) {
            if (child.isFile() && child.getName().equals(name)) return child;
            if (child.isDirectory()) {
                File found = findByName(child, name);
                if (found != null) return found;
            }
        }
        return null;
    }
}
