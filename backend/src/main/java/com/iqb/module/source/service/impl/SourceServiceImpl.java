package com.iqb.module.source.service.impl;

import com.iqb.common.BusinessException;
import com.iqb.module.source.config.SourceProjectConfig;
import com.iqb.module.source.dto.*;
import com.iqb.module.source.service.SourceService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.io.File;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.*;

@Slf4j
@Service
@RequiredArgsConstructor
public class SourceServiceImpl implements SourceService {

    private final SourceProjectConfig config;

    // ── Projects & Versions ──

    @Override
    public List<SourceProjectConfig.Project> getProjects() {
        return config.getProjects();
    }

    @Override
    public List<String> getVersions(String project) {
        Path projectDir = getProjectDir(project);
        if (!Files.exists(projectDir)) return Collections.emptyList();
        File[] dirs = projectDir.toFile().listFiles(File::isDirectory);
        if (dirs == null) return Collections.emptyList();
        return Arrays.stream(dirs)
                .map(File::getName)
                .sorted()
                .toList();
    }

    // ── Package Tree (root packages only, for lazy loading) ──

    @Override
    public List<PackageTreeNode> getPackageTree(String project, String version) {
        Path versionDir = getVersionDir(project, version);
        checkExists(versionDir, project, version);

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

        return rootPackages.stream()
                .map(p -> new PackageTreeNode(p, p, "package"))
                .sorted(Comparator.comparing(PackageTreeNode::getName))
                .toList();
    }

    // ── Lazy Children ──

    @Override
    public PackageChildrenDTO getPackageChildren(String project, String version, String packagePath) {
        Path versionDir = getVersionDir(project, version);
        checkExists(versionDir, project, version);

        String relPath = packagePath.isEmpty() ? "" : packagePath.replace('.', File.separatorChar);
        Set<String> subPackages = new LinkedHashSet<>();
        Set<String> classes = new LinkedHashSet<>();

        File[] moduleDirs = versionDir.toFile().listFiles(File::isDirectory);
        if (moduleDirs == null) return new PackageChildrenDTO();

        for (File moduleDir : moduleDirs) {
            Path targetDir = relPath.isEmpty() ? moduleDir.toPath() : moduleDir.toPath().resolve(relPath);
            if (!Files.isDirectory(targetDir)) continue;
            File[] entries = targetDir.toFile().listFiles();
            if (entries == null) continue;
            for (File entry : entries) {
                if (entry.isDirectory()) {
                    String child = packagePath.isEmpty() ? entry.getName() : packagePath + "." + entry.getName();
                    subPackages.add(child);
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

    // ── Classes ──

    @Override
    public List<ClassInfo> getClasses(String project, String version, String packageName) {
        Path versionDir = getVersionDir(project, version);
        checkExists(versionDir, project, version);
        String pkgPath = packageName.replace('.', File.separatorChar);

        List<ClassInfo> results = new ArrayList<>();
        File[] moduleDirs = versionDir.toFile().listFiles(File::isDirectory);
        if (moduleDirs == null) return Collections.emptyList();

        for (File moduleDir : moduleDirs) {
            Path pkgDir = moduleDir.toPath().resolve(pkgPath);
            if (!Files.isDirectory(pkgDir)) continue;
            File[] files = pkgDir.toFile().listFiles((d, n) -> n.endsWith(".java"));
            if (files == null) continue;
            for (File f : files) {
                String cn = f.getName().replace(".java", "");
                String rp = versionDir.relativize(f.toPath()).toString().replace(File.separatorChar, '/');
                results.add(new ClassInfo(cn, rp));
            }
        }
        results.sort(Comparator.comparing(ClassInfo::getName));
        return results;
    }

    // ── Content ──

    @Override
    public SourceContentVO getContent(String project, String version, String className, Integer line) {
        Path versionDir = getVersionDir(project, version);
        checkExists(versionDir, project, version);
        File found = findJavaFile(versionDir.toFile(), className);
        if (found == null) {
            throw new BusinessException(404, "未找到类: " + className);
        }
        try {
            String content = Files.readString(found.toPath(), StandardCharsets.UTF_8);
            SourceContentVO vo = new SourceContentVO();
            vo.setProject(project);
            vo.setVersion(version);
            vo.setClassName(className);
            vo.setLines(content.split("\n").length);
            vo.setSource(content);
            if (line != null && line > 0 && line <= vo.getLines()) {
                vo.setHighlightLine(line);
            }
            return vo;
        } catch (Exception e) {
            log.error("Failed to read source: {}", found.getPath(), e);
            throw new BusinessException(500, "读取源码文件失败");
        }
    }

    // ── Search ──

    @Override
    public List<VersionSearchResult> search(String project, String className) {
        List<String> versions = getVersions(project);
        List<VersionSearchResult> results = new ArrayList<>();
        for (String v : versions) {
            Path vd = getVersionDir(project, v);
            if (!Files.exists(vd)) {
                results.add(new VersionSearchResult(project, v, null, false));
                continue;
            }
            File found = findJavaFile(vd.toFile(), className);
            if (found != null) {
                String rp = vd.relativize(found.toPath()).toString().replace(File.separatorChar, '/');
                results.add(new VersionSearchResult(project, v, rp, true));
            } else {
                results.add(new VersionSearchResult(project, v, null, false));
            }
        }
        return results;
    }

    // ── Helpers ──

    private Path getProjectDir(String project) {
        return Path.of(config.getBaseDir(), project);
    }

    private Path getVersionDir(String project, String version) {
        return getProjectDir(project).resolve(version);
    }

    private void checkExists(Path versionDir, String project, String version) {
        if (!Files.exists(versionDir)) {
            throw new BusinessException(404, "源码数据尚未就绪: " + project + "/" + version);
        }
    }

    private File findJavaFile(File dir, String className) {
        String simpleName = className.contains(".")
                ? className.substring(className.lastIndexOf('.') + 1) : className;
        String classPath = className.replace('.', File.separatorChar) + ".java";

        File[] moduleDirs = dir.listFiles(File::isDirectory);
        if (moduleDirs != null) {
            for (File md : moduleDirs) {
                File f = new File(md, classPath);
                if (f.exists()) return f;
            }
        }
        File flat = new File(dir, classPath);
        if (flat.exists()) return flat;
        return findByName(dir, simpleName + ".java");
    }

    private File findByName(File dir, String name) {
        File[] children = dir.listFiles();
        if (children == null) return null;
        for (File c : children) {
            if (c.isFile() && c.getName().equals(name)) return c;
            if (c.isDirectory()) {
                File found = findByName(c, name);
                if (found != null) return found;
            }
        }
        return null;
    }
}
