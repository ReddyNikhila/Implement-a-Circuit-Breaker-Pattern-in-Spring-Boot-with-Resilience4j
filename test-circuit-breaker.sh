#!/bin/bash

# ============================================================================
# Circuit Breaker Test Script
# Demonstrates the full lifecycle: CLOSED -> OPEN -> HALF_OPEN -> CLOSED
# ============================================================================

set -euo pipefail

BASE_URL="http://localhost:8080"
USER_ENDPOINT="${BASE_URL}/api/users/1"
STATE_ENDPOINT="${BASE_URL}/api/circuit-breaker/state"
METRICS_ENDPOINT="${BASE_URL}/api/circuit-breaker/metrics"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

print_header() {
    echo ""
    echo -e "${CYAN}============================================================${NC}"
    echo -e "${CYAN}  $1${NC}"
    echo -e "${CYAN}============================================================${NC}"
    echo ""
}

print_state() {
    local state
    state=$(curl -s "${STATE_ENDPOINT}")
    echo -e "  Circuit Breaker State: ${YELLOW}${state}${NC}"
}

format_json() {
    if command -v jq &>/dev/null; then
        jq .
    elif command -v python3 &>/dev/null; then
        python3 -m json.tool
    elif command -v python &>/dev/null; then
        python -m json.tool
    else
        cat
    fi
}

print_metrics() {
    echo -e "  ${CYAN}Metrics:${NC}"
    curl -s "${METRICS_ENDPOINT}" | format_json
    echo ""
}

extract_name() {
    local json="$1"
    # Handle both "name":"value" and "name" : "value" formats
    echo "${json}" | grep -oP '"name"\s*:\s*"[^"]*"' | head -1
}

# --------------------------------------------------------------------------
# Phase 1: Initial state – breaker should be CLOSED
# --------------------------------------------------------------------------
print_header "Phase 1: Verify Initial State (CLOSED)"
print_state
print_metrics

# --------------------------------------------------------------------------
# Phase 2: Send requests to trigger failures and open the breaker
# With ~50% failure rate the breaker should trip after the minimum 5 calls
# once the failure rate meets or exceeds the 50% threshold.
# --------------------------------------------------------------------------
print_header "Phase 2: Sending 20 Requests to Trigger Circuit Breaker"

for i in $(seq 1 20); do
    response=$(curl -s "${USER_ENDPOINT}")
    name=$(extract_name "${response}")
    echo -e "  Request ${i}: ${name}"
    sleep 0.2
done

echo ""
print_state
print_metrics

# --------------------------------------------------------------------------
# Phase 3: Verify the breaker is OPEN
# --------------------------------------------------------------------------
print_header "Phase 3: Confirming OPEN State"
print_state

echo ""
echo -e "  Sending request while OPEN (should return fallback):"
response=$(curl -s "${USER_ENDPOINT}")
echo -e "  Response: ${response}"

# --------------------------------------------------------------------------
# Phase 4: Wait for the breaker to transition to HALF_OPEN
# wait-duration-in-open-state is configured to 10s
# --------------------------------------------------------------------------
print_header "Phase 4: Waiting 12 Seconds for HALF_OPEN Transition"

for i in $(seq 12 -1 1); do
    printf "\r  Waiting... %ds remaining " "${i}"
    sleep 1
done
printf "\r  Waiting... done.              \n"

echo ""
echo -e "  Sending a request to trigger HALF_OPEN evaluation:"
curl -s "${USER_ENDPOINT}" > /dev/null
print_state
print_metrics

# --------------------------------------------------------------------------
# Phase 5: Send requests in HALF_OPEN to close the breaker
# permitted-number-of-calls-in-half-open-state is 2
# --------------------------------------------------------------------------
print_header "Phase 5: Sending Requests in HALF_OPEN State"

for i in $(seq 1 3); do
    response=$(curl -s "${USER_ENDPOINT}")
    name=$(extract_name "${response}")
    echo -e "  Request ${i}: ${name}"
    sleep 0.5
done

echo ""
print_state
print_metrics

# --------------------------------------------------------------------------
# Phase 6: Final summary
# --------------------------------------------------------------------------
print_header "Phase 6: Final State Check"
print_state
print_metrics

echo -e "${GREEN}Test complete.${NC}"
echo ""
