package com.resilience.circuitbreaker.service;

import com.resilience.circuitbreaker.dto.UserDto;
import io.github.resilience4j.circuitbreaker.annotation.CircuitBreaker;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

@Service
public class UserService {

    private static final Logger log = LoggerFactory.getLogger(UserService.class);

    private final MockExternalService externalService;

    public UserService(MockExternalService externalService) {
        this.externalService = externalService;
    }

    @CircuitBreaker(name = "userService", fallbackMethod = "getFallbackUser")
    public UserDto getUserById(String userId) {
        log.debug("Requesting user with id={}", userId);
        return externalService.fetchUser(userId);
    }

    /**
     * Fallback invoked when the circuit breaker is open or the downstream call fails.
     * Must be package-private or wider — Spring AOP proxies cannot reach private methods.
     */
    protected UserDto getFallbackUser(String userId, Throwable throwable) {
        log.warn("Fallback triggered for userId={}, reason={}", userId, throwable.getMessage());
        return UserDto.fallback();
    }
}
