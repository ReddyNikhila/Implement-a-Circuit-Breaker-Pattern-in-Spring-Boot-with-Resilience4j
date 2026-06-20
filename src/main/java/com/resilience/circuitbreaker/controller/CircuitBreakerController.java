package com.resilience.circuitbreaker.controller;

import io.github.resilience4j.circuitbreaker.CircuitBreaker;
import io.github.resilience4j.circuitbreaker.CircuitBreakerRegistry;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/circuit-breaker")
public class CircuitBreakerController {

    private static final String CIRCUIT_BREAKER_NAME = "userService";

    private final CircuitBreakerRegistry circuitBreakerRegistry;

    public CircuitBreakerController(CircuitBreakerRegistry circuitBreakerRegistry) {
        this.circuitBreakerRegistry = circuitBreakerRegistry;
    }

    @GetMapping("/state")
    public ResponseEntity<String> getCircuitBreakerState() {
        CircuitBreaker cb = getCircuitBreaker();
        return ResponseEntity.ok(cb.getState().name());
    }

    @GetMapping("/metrics")
    public ResponseEntity<Map<String, Object>> getCircuitBreakerMetrics() {
        CircuitBreaker cb = getCircuitBreaker();
        CircuitBreaker.Metrics metrics = cb.getMetrics();

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("state", cb.getState().name());
        result.put("failureRate", metrics.getFailureRate());
        result.put("numberOfBufferedCalls", metrics.getNumberOfBufferedCalls());
        result.put("numberOfFailedCalls", metrics.getNumberOfFailedCalls());
        result.put("numberOfSuccessfulCalls", metrics.getNumberOfSuccessfulCalls());

        return ResponseEntity.ok(result);
    }

    private CircuitBreaker getCircuitBreaker() {
        return circuitBreakerRegistry.find(CIRCUIT_BREAKER_NAME)
                .orElseThrow(() -> new IllegalStateException(
                        "CircuitBreaker '" + CIRCUIT_BREAKER_NAME + "' is not registered"));
    }
}
