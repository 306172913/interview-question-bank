package com.iqb.module.source.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class VersionSearchResult {
    private String project;
    private String version;
    private String path;
    private boolean exists;
}
