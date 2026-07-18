package com.iqb.module.source.service;

import com.iqb.module.source.dto.ClassInfo;
import com.iqb.module.source.dto.PackageTreeNode;
import com.iqb.module.source.dto.SourceContentVO;
import com.iqb.module.source.dto.VersionSearchResult;

import java.util.List;

public interface SourceService {
    List<String> getVersions();
    List<PackageTreeNode> getPackageTree(String version);
    List<ClassInfo> getClasses(String version, String packageName);
    SourceContentVO getContent(String version, String className, Integer line);
    List<VersionSearchResult> search(String className);
}
