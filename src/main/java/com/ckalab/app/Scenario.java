package com.ckalab.app;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

import java.util.List;

@JsonIgnoreProperties(ignoreUnknown = true)
public record Scenario(
        String id,
        String title,
        String category,
        String difficulty,
        int estimatedTimeMinutes,
        String description,
        List<String> objectives,
        boolean automated,
        String script
) {

    public boolean canProvision() {
        return automated && script != null && !script.isBlank();
    }
}
