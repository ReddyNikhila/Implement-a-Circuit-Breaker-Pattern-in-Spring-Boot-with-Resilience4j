# Circuit Breaker Demo — Spring Boot 3 + Resilience4j

A fault-tolerant Spring Boot microservice demonstrating Resilience4j Circuit Breaker pattern with automatic state transitions, fallback responses, and comprehensive monitoring.

---

## Project Overview

This service wraps calls to a simulated unreliable external dependency with a circuit breaker. When the downstream failure rate exceeds the configured threshold, the breaker opens and serves a fallback response instead of continuing to pound the failing service. After a cooldown period the breaker transitions to half-open, probes the dependency, and either closes (healthy) or reopens (still failing).

**Key components:**

| Layer | Class | Responsibility |
|-------|-------|----------------|
| Controller | `UserController` | Exposes `GET /api/users/{id}` |
| Controller | `CircuitBreakerController` | Exposes breaker state and metrics |
| Service | `UserService` | Calls external service with `@CircuitBreaker` |
| Service | `MockExternalService` | Simulates ~50% failure rate |
| Config | `CircuitBreakerEventConfig` | Logs state transitions |
| DTO | `UserDto` | Immutable data carrier (Java record) |

---

## Build Instructions

**Prerequisites:** Java 17+, Maven 3.8+

```bash
# Clone and build
mvn clean package -DskipTests

# Build with tests
mvn clean package
```

---

## Run Instructions

```bash
# Option 1: Maven
mvn spring-boot:run

# Option 2: JAR
java -jar target/circuit-breaker-demo-1.0.0.jar
```

The application starts on **http://localhost:8080**.

---

## API Endpoints

### Application Endpoints

| Method | URL | Description |
|--------|-----|-------------|
| `GET` | `/api/users/{id}` | Fetch user (circuit-breaker protected) |
| `GET` | `/api/circuit-breaker/state` | Current breaker state (`CLOSED`, `OPEN`, `HALF_OPEN`) |
| `GET` | `/api/circuit-breaker/metrics` | Detailed breaker metrics (JSON) |

### Actuator Endpoints

| Method | URL | Description |
|--------|-----|-------------|
| `GET` | `/actuator/health` | Application health with circuit breaker details |
| `GET` | `/actuator/circuitbreakers` | All registered circuit breakers |
| `GET` | `/actuator/circuitbreakerevents` | Recent circuit breaker events |
| `GET` | `/actuator/metrics` | All available metrics |

---

## Circuit Breaker Configuration

| Property | Value | Description |
|----------|-------|-------------|
| `failure-rate-threshold` | `50` | Opens when ≥50% of calls fail |
| `wait-duration-in-open-state` | `10s` | Time to wait before transitioning to half-open |
| `sliding-window-size` | `10` | Number of calls in the sliding window |
| `sliding-window-type` | `COUNT_BASED` | Window based on call count |
| `minimum-number-of-calls` | `5` | Minimum calls before failure rate is calculated |
| `permitted-number-of-calls-in-half-open-state` | `2` | Probe calls allowed in half-open |

### State Machine

```
CLOSED ──(failure rate ≥ 50%)──► OPEN
  ▲                                │
  │                          (wait 10s)
  │                                │
  │                                ▼
  └──(probe calls succeed)──── HALF_OPEN
                                   │
                         (probe calls fail)
                                   │
                                   ▼
                                 OPEN
```

---

## Testing Instructions

### Manual Testing with curl

```bash
# Fetch a user (may succeed or return fallback)
curl http://localhost:8080/api/users/1

# Check circuit breaker state
curl http://localhost:8080/api/circuit-breaker/state

# View detailed metrics
curl http://localhost:8080/api/circuit-breaker/metrics

# Actuator circuit breaker info
curl http://localhost:8080/actuator/circuitbreakers
```

### Automated Test Script

```bash
chmod +x test-circuit-breaker.sh
./test-circuit-breaker.sh
```

The script walks through the full lifecycle:

1. Verifies initial `CLOSED` state
2. Sends 20 rapid requests to trigger failures
3. Confirms `OPEN` state and fallback response
4. Waits 12 seconds for `HALF_OPEN` transition
5. Sends probe requests in `HALF_OPEN`
6. Reports final state

---

## Expected Output

### Successful response

```json
{
  "id": "1",
  "name": "John Doe",
  "email": "john@example.com"
}
```

### Fallback response (breaker open or call failed)

```json
{
  "id": "fallback",
  "name": "Default User",
  "email": "default@example.com"
}
```

### Circuit breaker metrics

```json
{
  "state": "CLOSED",
  "failureRate": -1.0,
  "numberOfBufferedCalls": 0,
  "numberOfFailedCalls": 0,
  "numberOfSuccessfulCalls": 0
}
```

### State transition logs

```
WARN  CircuitBreaker 'userService' changed state from CLOSED to OPEN
WARN  CircuitBreaker 'userService' changed state from OPEN to HALF_OPEN
WARN  CircuitBreaker 'userService' changed state from HALF_OPEN to CLOSED
```
