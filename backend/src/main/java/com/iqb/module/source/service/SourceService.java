package com.iqb.module.source.service;

import com.iqb.module.source.config.SourceProjectConfig;
import com.iqb.module.source.dto.*;
import java.util.List;

public interface SourceService {
    /** List configured projects with their versions */
    List<SourceProjectConfig.Project> getProjects();
    /** List versions available for a project */
    List<String> getVersions(String project);
    /** Get root packages for a project version */
    List<PackageTreeNode> getPackageTree(String project, String version);
    /** Get classes in a package */
    List<ClassInfo> getClasses(String project, String version, String packageName);
    /** Lazy-load sub-packages and classes under a package */
    PackageChildrenDTO getPackageChildren(String project, String version, String packagePath);
    /** Get source code content */
    SourceContentVO getContent(String project, String version, String className, Integer line);
    /** Search class across all versions of a project */
    List<VersionSearchResult> search(String project, String className);
}
