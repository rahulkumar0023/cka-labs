package com.ckalab.app;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.annotation.PostConstruct;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.io.InputStream;
import java.util.Comparator;
import java.util.List;
import java.util.Optional;

@Service
public class ScenarioCatalogService {

    private final ObjectMapper objectMapper;
    private List<Scenario> scenarios = List.of();

    public ScenarioCatalogService(ObjectMapper objectMapper) {
        this.objectMapper = objectMapper;
    }

    @PostConstruct
    void loadCatalog() {
        try (InputStream inputStream = new ClassPathResource("scenarios/catalog.json").getInputStream()) {
            List<Scenario> loadedScenarios = objectMapper.readValue(inputStream, new TypeReference<>() {
            });
            this.scenarios = loadedScenarios.stream()
                    .sorted(Comparator.comparing(Scenario::category).thenComparing(Scenario::title))
                    .toList();
        } catch (IOException exception) {
            throw new IllegalStateException("Unable to load scenario catalog", exception);
        }
    }

    public List<Scenario> findAll() {
        return scenarios;
    }

    public Optional<Scenario> findById(String scenarioId) {
        return scenarios.stream()
                .filter(scenario -> scenario.id().equalsIgnoreCase(scenarioId))
                .findFirst();
    }
}
