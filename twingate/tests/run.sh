#!/usr/bin/env bash

set -euo pipefail

service="$(dirname "$0")/../rootfs/etc/s6-overlay/s6-rc.d/twingate/run"

run_case() (
    case_name="$1"
    unset TWINGATE_NETWORK TWINGATE_ACCESS_TOKEN TWINGATE_REFRESH_TOKEN
    unset TWINGATE_DNS TWINGATE_LOG_ANALYTICS TWINGATE_API_ENDPOINT TWINGATE_CRASH_REPORTING_DIR

    bashio::config.has_value() {
        case "$1" in
            access_token) [[ "$case_name" != missing ]] ;;
            custom_dns_server) [[ "$case_name" == optional ]] ;;
            *) return 0 ;;
        esac
    }
    bashio::config() {
        case "$1" in
            network) printf '%s' test-network ;;
            access_token) printf '%s' test-access ;;
            refresh_token) printf '%s' test-refresh ;;
            custom_dns_server) printf '%s' 192.0.2.1 ;;
        esac
    }
    bashio::config.true() {
        [[ "$1" == local_connection_logs && "$case_name" == optional ]]
    }
    bashio::log.fatal() { printf '%s\n' "$*" >&2; }
    bashio::log.warning() { printf '%s\n' "$*" >&2; }
    mkdir() { :; }
    exec() {
        [[ "$1" == twingate-connector ]]
        [[ "$TWINGATE_NETWORK" == test-network ]]
        [[ "$TWINGATE_ACCESS_TOKEN" == test-access ]]
        [[ "$TWINGATE_REFRESH_TOKEN" == test-refresh ]]
        [[ "$TWINGATE_API_ENDPOINT" == /run/twingate/connector.sock ]]
        [[ "$TWINGATE_CRASH_REPORTING_DIR" == /data/twingate-connector ]]
        if [[ "$case_name" == optional ]]; then
            [[ "$TWINGATE_DNS" == 192.0.2.1 && "$TWINGATE_LOG_ANALYTICS" == v2 ]]
        else
            [[ -z "${TWINGATE_DNS+x}" && -z "${TWINGATE_LOG_ANALYTICS+x}" ]]
        fi
    }

    source "$service"
)

run_case default
run_case optional
if run_case missing; then
    echo "Missing credentials should fail" >&2
    exit 1
fi
echo "Twingate service tests passed"
