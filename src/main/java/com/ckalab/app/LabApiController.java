package com.ckalab.app;

import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api")
@CrossOrigin(originPatterns = {"http://localhost:*", "http://127.0.0.1:*"})
public class LabApiController {

    private final ScenarioCatalogService scenarioCatalogService;
    private final LabAutomationService labAutomationService;

    public LabApiController(ScenarioCatalogService scenarioCatalogService, LabAutomationService labAutomationService) {
        this.scenarioCatalogService = scenarioCatalogService;
        this.labAutomationService = labAutomationService;
    }

    @GetMapping("/health")
    public Map<String, String> health() {
        return Map.of("status", "ok");
    }

    @GetMapping("/scenarios")
    public List<Scenario> scenarios() {
        return scenarioCatalogService.findAll();
    }

    @PostMapping("/cluster/create")
    public ExecutionResult createCluster() {
        return labAutomationService.createCluster();
    }

    @PostMapping("/cluster/reset")
    public ExecutionResult resetCluster() {
        return labAutomationService.resetCluster();
    }

    @PostMapping("/cluster/delete")
    public ExecutionResult deleteCluster() {
        return labAutomationService.deleteCluster();
    }

    @PostMapping("/scenarios/{scenarioId}/provision")
    public ExecutionResult provisionScenario(@PathVariable String scenarioId) {
        return labAutomationService.provisionScenario(scenarioId);
    }
}
