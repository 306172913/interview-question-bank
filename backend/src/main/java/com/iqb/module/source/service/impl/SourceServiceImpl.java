package com.iqb.module.source.service.impl;

import cn.hutool.core.io.FileUtil;
import cn.hutool.core.util.StrUtil;
import com.iqb.common.BusinessException;
import com.iqb.module.source.dto.ClassInfo;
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
import java.util.stream.Stream;

@Slf4j
@Service
public class SourceServiceImpl implements SourceService {

    @Value("${source.base-dir:../data/sources}")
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

    @Override
    public List<PackageTreeNode> getPackageTree(String version) {
        Path versionDir = getVersionDir(version);
        if (!Files.exists(versionDir)) {
            throw new BusinessException(404, "版本 " + version + " 的源码数据尚未就绪");
        }

        Map<String, PackageTreeNode> packageMap = new LinkedHashMap<>();
        try (Stream<Path> stream = Files.walk(versionDir)) {
            stream.filter(Files::isRegularFile)
                    .filter(p -> p.toString().endsWith(".java"))
                    .forEach(p -> {
                        Path relative = versionDir.relativize(p);
                        String relPath = relative.toString().replace(File.separatorChar, '/');
                        // Strip module prefix for JDK 9+ layout
                        int firstSlash = relPath.indexOf('/');
                        if (firstSlash > 0) {
                            relPath = relPath.substring(firstSlash + 1);
                        }
                        String packagePath = relPath.contains("/")
                                ? relPath.substring(0, relPath.lastIndexOf('/'))
                                : "";
                        String className = relPath.substring(relPath.lastIndexOf('/') + 1).replace(".java", "");
                        String packageName = packagePath.replace('/', '.');
                        String fullClassName = packageName.isEmpty() ? className : packageName + "." + className;

                        // Build package nodes
                        if (!packageName.isEmpty()) {
                            String[] parts = packageName.split("\\.");
                            StringBuilder cur = new StringBuilder();
                            for (int i = 0; i < parts.length; i++) {
                                if (i > 0) cur.append(".");
                                cur.append(parts[i]);
                                String key = cur.toString();
                                packageMap.putIfAbsent(key,
                                    new PackageTreeNode(key, parts[i], "package", new ArrayList<>()));
                            }
                        }

                        // Add class node under its package
                        PackageTreeNode classNode = new PackageTreeNode(fullClassName, className, "class", new ArrayList<>());
                        if (!packageName.isEmpty()) {
                            PackageTreeNode pkg = packageMap.get(packageName);
                            if (pkg != null) {
                                pkg.getChildren().add(classNode);
                            }
                        }
                    });
        } catch (Exception e) {
            log.error("Failed to scan source directory: {}", versionDir, e);
            throw new BusinessException(500, "扫描源码目录失败");
        }

        // Build tree hierarchy
        List<PackageTreeNode> roots = new ArrayList<>();
        for (PackageTreeNode node : packageMap.values()) {
            int lastDot = node.getFullName().lastIndexOf('.');
            if (lastDot == -1) {
                roots.add(node);
            } else {
                String parentName = node.getFullName().substring(0, lastDot);
                PackageTreeNode parent = packageMap.get(parentName);
                if (parent != null) {
                    parent.getChildren().add(node);
                } else {
                    roots.add(node);
                }
            }
        }
        roots.sort(Comparator.comparing(PackageTreeNode::getName));
        for (PackageTreeNode node : packageMap.values()) {
            node.getChildren().sort(Comparator.comparing(PackageTreeNode::getName));
        }
        return roots;
    }

    @Override
    public List<ClassInfo> getClasses(String version, String packageName) {
        Path versionDir = getVersionDir(version);
        String packagePath = packageName.replace('.', File.separatorChar);

        // JDK 9+: search in all module subdirectories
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

    @Override
    public SourceContentVO getContent(String version, String className, Integer line) {
        Path versionDir = getVersionDir(version);

        // Search for the .java file across module subdirectories (JDK 9+) or flat (JDK 8)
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

    private Path getVersionDir(String version) {
        return Path.of(baseDir, version);
    }

    private File findJavaFile(File dir, String className) {
        String simpleName = className.contains(".")
                ? className.substring(className.lastIndexOf('.') + 1)
                : className;
        String fileName = simpleName + ".java";

        // Try classPath under each module subdirectory (JDK 9+ structure)
        String classPath = className.replace('.', File.separatorChar) + ".java";
        File[] moduleDirs = dir.listFiles(File::isDirectory);
        if (moduleDirs != null) {
            for (File moduleDir : moduleDirs) {
                File exactFile = new File(moduleDir, classPath);
                if (exactFile.exists()) return exactFile;
            }
        }

        // Fallback: try as flat path (JDK 8 structure)
        File flatFile = new File(dir, classPath);
        if (flatFile.exists()) return flatFile;

        // Last resort: recursive search by simple class name
        List<File> matches = FileUtil.loopFiles(dir, file ->
                file.getName().equals(fileName) && file.isFile());
        return matches.isEmpty() ? null : matches.get(0);
    }
}
