package com.iqb.module.importer.service;

import com.iqb.module.importer.dto.ImportConfirmRequest;
import com.iqb.module.importer.dto.ImportParseRequest;
import com.iqb.module.importer.dto.ImportPreviewVO;
import reactor.core.publisher.Mono;

import java.util.Map;

public interface ImportService {
    Mono<ImportPreviewVO> parse(ImportParseRequest request);
    Map<String, Object> confirm(ImportConfirmRequest request);
}
