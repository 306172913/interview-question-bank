package com.iqb.module.source.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.ArrayList;
import java.util.List;

/**
 * Response for lazy-loading package children (sub-packages + classes).
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class PackageChildrenDTO {
    /** Full-qualified sub-package names, e.g. ["java.util.concurrent", "java.util.stream"] */
    private List<String> packages = new ArrayList<>();
    /** Simple class names under this package, e.g. ["ArrayList", "HashMap"] */
    private List<String> classes = new ArrayList<>();
}
