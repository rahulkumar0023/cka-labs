package com.ckalab.app;

import org.springframework.stereotype.Component;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.concurrent.TimeUnit;

@Component
public class CommandRunner {

    private static final long TIMEOUT_SECONDS = 600;

    public ExecutionResult run(String title, List<String> command, Path workingDirectory) {
        if (command.size() < 2) {
            return new ExecutionResult(false, title, "No executable command was provided.", String.join(" ", command));
        }

        Path scriptPath = Path.of(command.get(1));
        if (!Files.exists(scriptPath)) {
            return new ExecutionResult(false, title, "Script not found: " + scriptPath, String.join(" ", command));
        }

        ProcessBuilder processBuilder = new ProcessBuilder(command);
        processBuilder.directory(workingDirectory.toFile());
        processBuilder.redirectErrorStream(true);

        try {
            Process process = processBuilder.start();
            boolean finished = process.waitFor(TIMEOUT_SECONDS, TimeUnit.SECONDS);

            if (!finished) {
                process.destroyForcibly();
                return new ExecutionResult(
                        false,
                        title,
                        "Command timed out after " + TIMEOUT_SECONDS + " seconds.",
                        String.join(" ", command)
                );
            }

            String output = new String(process.getInputStream().readAllBytes(), StandardCharsets.UTF_8).trim();
            String message = output.isBlank() ? "Command completed without output." : output;

            return new ExecutionResult(
                    process.exitValue() == 0,
                    title,
                    message,
                    String.join(" ", command)
            );
        } catch (InterruptedException exception) {
            Thread.currentThread().interrupt();
            return new ExecutionResult(
                    false,
                    title,
                    "Command execution was interrupted.",
                    String.join(" ", command)
            );
        } catch (IOException exception) {
            return new ExecutionResult(
                    false,
                    title,
                    "Failed to execute command: " + exception.getMessage(),
                    String.join(" ", command)
            );
        }
    }
}
