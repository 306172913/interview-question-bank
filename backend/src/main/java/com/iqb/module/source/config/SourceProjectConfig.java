package com.iqb.module.source.config;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;

@Data
@Component
@ConfigurationProperties(prefix = "source")
public class SourceProjectConfig {
    private String baseDir = "D:/project/interview-question-bank/data/sources";
    private List<Project> projects = new ArrayList<>();

    @Data
    public static class Project {
        private String id;
        private String name;
    }
}
