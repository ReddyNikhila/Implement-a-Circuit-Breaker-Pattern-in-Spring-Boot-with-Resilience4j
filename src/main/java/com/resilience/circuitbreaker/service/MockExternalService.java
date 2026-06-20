package com.resilience.circuitbreaker.service;

import com.resilience.circuitbreaker.dto.UserDto;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.util.concurrent.ThreadLocalRandom;

/**
 * Simulates an unreliable external dependency that fails roughly 50% of the time.
 * In a real system this would be a REST client calling another microservice.
 */
@Service
public class MockExternalService {

    private static final Logger log = LoggerFactory.getLogger(MockExternalService.class);

    public UserDto fetchUser(String userId) {
        if (ThreadLocalRandom.current().nextBoolean()) {
            log.warn("Mock external service FAILED for userId={}", userId);
            throw new ExternalServiceException("External service unavailable for userId=" + userId);
        }

        log.info("Mock external service succeeded for userId={}", userId);
        return new UserDto(userId, "John Doe", "john@example.com");
    }

    /**
     * Typed exception for external service failures — avoids catching unrelated RuntimeExceptions.
     */
    public static class ExternalServiceException extends RuntimeException {
        public ExternalServiceException(String message) {
            super(message);
        }
    }
}
