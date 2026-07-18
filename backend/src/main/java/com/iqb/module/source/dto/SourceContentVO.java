package com.iqb.module.source.dto;

import lombok.Data;

@Data
public class SourceContentVO {
    private String className;
    private String version;
    private int lines;
    private String source;
    private Integer highlightLine;
}
