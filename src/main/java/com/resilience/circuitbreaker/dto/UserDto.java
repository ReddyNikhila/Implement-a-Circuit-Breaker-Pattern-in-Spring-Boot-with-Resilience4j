package com.resilience.circuitbreaker.dto;

public record UserDto(String id, String name, String email) {

    public static UserDto fallback() {
        return new UserDto("fallback", "Default User", "default@example.com");
    }
}
