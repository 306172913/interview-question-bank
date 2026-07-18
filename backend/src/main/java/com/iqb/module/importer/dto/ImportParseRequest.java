package com.iqb.module.importer.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

import java.util.Map;

@Data
public class ImportParseRequest {
    @NotBlank(message = "来源类型不能为空")
    private String sourceType; // url / text

    @NotBlank(message = "来源内容不能为空")
    private String sourceContent;

    private Map<String, Boolean> options; // autoTag, autoDifficulty, autoWeight
}
