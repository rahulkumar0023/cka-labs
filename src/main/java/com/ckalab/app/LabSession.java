package com.ckalab.app;

public record LabSession(
        String mode,
        String sshCommand,
        String sshPassword,
        String docsUrl,
        String terminalHint,
        String filesHint,
        String machineHint
) {
}
