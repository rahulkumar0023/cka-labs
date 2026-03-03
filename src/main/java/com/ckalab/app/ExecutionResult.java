package com.ckalab.app;

public record ExecutionResult(
        boolean success,
        String title,
        String message,
        String command,
        LabSession labSession
) {

    public ExecutionResult(boolean success, String title, String message, String command) {
        this(success, title, message, command, null);
    }
}
