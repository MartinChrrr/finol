package com.martin.finol.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.*;
import java.math.BigDecimal;
import java.util.concurrent.TimeUnit;

@Service
public class CobolService {

    @Value("${cobol.binary.path}")
    private String cobolBinaryPath;

    public BigDecimal calculer(String typeCalcul, BigDecimal montant, BigDecimal taux, Integer dureeMois) {
        try {
            ProcessBuilder pb = new ProcessBuilder(cobolBinaryPath);
            pb.redirectErrorStream(false);
            Process process = pb.start();

            try (BufferedWriter writer = new BufferedWriter(
                    new OutputStreamWriter(process.getOutputStream()))) {
                writer.write(typeCalcul);
                writer.newLine();
                writer.write(montant.toPlainString());
                writer.newLine();
                writer.write(taux.toPlainString());
                writer.newLine();
                writer.write(String.valueOf(dureeMois != null ? dureeMois : 0));
                writer.newLine();
                writer.flush();
            }

            String output;
            try (BufferedReader reader = new BufferedReader(
                    new InputStreamReader(process.getInputStream()))) {
                output = reader.readLine();
            }

            boolean finished = process.waitFor(5, TimeUnit.SECONDS);
            if (!finished) {
                process.destroyForcibly();
                throw new RuntimeException("COBOL process timed out");
            }
            if (process.exitValue() != 0) {
                String stderr = new String(process.getErrorStream().readAllBytes());
                throw new RuntimeException("COBOL process failed (exit " + process.exitValue() + "): " + stderr);
            }

            if (output != null && output.startsWith("OK ")) {
                return new BigDecimal(output.substring(3).trim());
            }
            throw new RuntimeException("COBOL error: " + output);

        } catch (IOException | InterruptedException e) {
            throw new RuntimeException("Failed to execute COBOL program", e);
        }
    }
}
