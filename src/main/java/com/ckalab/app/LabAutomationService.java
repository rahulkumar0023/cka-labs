package com.ckalab.app;

import org.springframework.stereotype.Service;

import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;

@Service
public class LabAutomationService {

    private final Path projectRoot = Paths.get("").toAbsolutePath().normalize();
    private final CommandRunner commandRunner;
    private final ScenarioCatalogService scenarioCatalogService;

    public LabAutomationService(CommandRunner commandRunner, ScenarioCatalogService scenarioCatalogService) {
        this.commandRunner = commandRunner;
        this.scenarioCatalogService = scenarioCatalogService;
    }

    public ExecutionResult createCluster() {
        return runScript("Cluster create", "scripts/cluster/create.sh");
    }

    public ExecutionResult resetCluster() {
        return runScript("Cluster reset", "scripts/cluster/reset.sh");
    }

    public ExecutionResult deleteCluster() {
        return runScript("Cluster delete", "scripts/cluster/delete.sh");
    }

    public ExecutionResult provisionScenario(String scenarioId) {
        return scenarioCatalogService.findById(scenarioId)
                .map(this::runScenario)
                .orElseGet(() -> new ExecutionResult(
                        false,
                        "Scenario provisioning",
                        "Scenario not found: " + scenarioId,
                        "catalog lookup"
                ));
    }

    private ExecutionResult runScenario(Scenario scenario) {
        if (!scenario.canProvision()) {
            return new ExecutionResult(
                    false,
                    scenario.title(),
                    "This catalog entry is marked as manual. Use the objectives as a checklist and add a script when you are ready to automate it.",
                    "manual-only"
            );
        }

        ExecutionResult executionResult = runScript("Scenario: " + scenario.title(), "scripts/scenarios/" + scenario.script());

        if (!executionResult.success()) {
            return executionResult;
        }

        return new ExecutionResult(
                executionResult.success(),
                executionResult.title(),
                executionResult.message(),
                executionResult.command(),
                buildLabSession(scenario)
        );
    }

    private ExecutionResult runScript(String title, String relativePath) {
        Path scriptPath = projectRoot.resolve(relativePath);
        return commandRunner.run(title, List.of("zsh", scriptPath.toString()), projectRoot);
    }

    private LabSession buildLabSession(Scenario scenario) {
        if ("mariadb-recovery-q1".equals(scenario.id())) {
            return new LabSession(
                    "ssh",
                    "ssh candidate@localhost -p 2222",
                    "cka",
                    "https://kubernetes.io/docs/",
                    "SSH into the shared lab server from your own terminal and run kubectl there.",
                    "The scenario files are mounted in ~/lab and symlinked into your home directory for quick access.",
                    "The same single lab VM is reused for each scenario; reprovisioning refreshes only the lab state."
            );
        }

        return null;
    }
}
