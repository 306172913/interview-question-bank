package com.iqb.module.importer.controller;

import com.iqb.common.BusinessException;
import com.iqb.common.Result;
import com.iqb.module.importer.dto.ImportConfirmRequest;
import com.iqb.module.importer.dto.ImportParseRequest;
import com.iqb.module.importer.dto.ImportPreviewVO;
import com.iqb.module.importer.service.ImportService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;
import reactor.core.publisher.Mono;

import java.util.Map;

@Slf4j
@RestController
@RequestMapping("/api/v1/admin/import")
@RequiredArgsConstructor
public class ImportController {

    private final ImportService importService;

    @PostMapping("/parse")
    public Mono<Result<ImportPreviewVO>> parse(@Valid @RequestBody ImportParseRequest request) {
        return importService.parse(request)
                .map(Result::success)
                .onErrorResume(e -> {
                    log.error("AI import parse error", e);
                    if (e instanceof BusinessException be) {
                        return Mono.just(Result.error(be.getCode(), be.getMessage()));
                    }
                    return Mono.just(Result.error(500, "AI 解析失败: " + e.getMessage()));
                });
    }

    @PostMapping("/confirm")
    public Result<Map<String, Object>> confirm(@Valid @RequestBody ImportConfirmRequest request) {
        Map<String, Object> result = importService.confirm(request);
        return Result.success("导入成功", result);
    }
}
