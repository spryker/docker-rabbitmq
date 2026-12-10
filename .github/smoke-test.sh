#!/bin/bash
#
# Boots a RabbitMQ 4.3+ image and checks that it works as expected.
#
#   bash .github/smoke-test.sh <image> [sso]
#
# Used by .github/workflows/smoke-test.yml. Runs locally as well: it only needs Docker.

set -euo pipefail

IMAGE="${1:?usage: smoke-test.sh <image> [sso]}"
FLAVOR="${2:-}"

readonly USER_NAME="spryker"
readonly USER_PASS="smoke-test"
readonly OIDC_PROVIDER_URL="https://idp.example.com/realms/spryker"
readonly OIDC_CLIENT_ID="spryker-rmq"
readonly NAME_PREFIX="rmq-smoke-$$"

PLUGINS=(
    rabbitmq_management
    rabbitmq_management_agent
    rabbitmq_prometheus
    rabbitmq_shovel
    rabbitmq_shovel_management
    rabbitmq_amqp1_0
)

CONTAINERS=()
CONTAINER=""

cleanup() {
    for container in "${CONTAINERS[@]}"; do
        docker rm -f "$container" >/dev/null 2>&1 || true
    done
}
trap cleanup EXIT

pass() { echo "PASS: $*"; }

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

# start <suffix> [docker run options...]: starts a container and sets CONTAINER.
start() {
    CONTAINER="${NAME_PREFIX}-$1"
    shift
    CONTAINERS+=("$CONTAINER")
    docker run -d --name "$CONTAINER" \
        -e RABBITMQ_DEFAULT_USER="$USER_NAME" \
        -e RABBITMQ_DEFAULT_PASS="$USER_PASS" \
        "$@" "$IMAGE" >/dev/null
}

# cli <name> <command...>: runs a RabbitMQ CLI command in the container. Never as root: if a root
# CLI creates the Erlang cookie before the server does, the server cannot read it and fails to boot.
cli() {
    local name="$1"
    shift
    docker exec -u rabbitmq "$name" "$@"
}

wait_running() {
    local name="$1"

    for _ in $(seq 1 60); do
        if docker exec "$name" test -s /var/lib/rabbitmq/.erlang.cookie \
            && cli "$name" rabbitmq-diagnostics -q check_running >/dev/null 2>&1; then
            return 0
        fi
        [ "$(docker inspect -f '{{.State.Running}}' "$name")" = "true" ] || break
        sleep 3
    done

    docker logs "$name" >&2 || true
    fail "$name: RabbitMQ did not start"
}

# wait_log <name> <fixed string>
wait_log() {
    local name="$1" text="$2" logs

    for _ in $(seq 1 40); do
        logs="$(docker logs "$name" 2>&1)"
        if grep -qF -- "$text" <<<"$logs"; then
            return 0
        fi
        sleep 3
    done

    echo "$logs" >&2
    fail "$name: log line not found: $text"
}

enabled_plugins() {
    cli "$1" rabbitmq-plugins -q list -e -m
}

# app_env <name> <application> <key>
app_env() {
    cli "$1" rabbitmqctl -q eval "application:get_env($2, $3)."
}

check_common() {
    local name="$1" plugins plugin overview metrics flags

    plugins="$(enabled_plugins "$name")"
    for plugin in "${PLUGINS[@]}"; do
        grep -qx "$plugin" <<<"$plugins" || fail "$name: plugin $plugin is not enabled"
    done
    pass "plugins enabled: ${PLUGINS[*]}"

    overview="$(docker exec "$name" curl -fsS -u "${USER_NAME}:${USER_PASS}" http://localhost:15672/api/overview)" \
        || fail "$name: management API is not available"
    grep -q '"rabbitmq_version"' <<<"$overview" || fail "$name: unexpected management API response"
    pass "management API answers to the internal user"

    metrics="$(docker exec "$name" curl -fsS http://localhost:15692/metrics)" \
        || fail "$name: Prometheus endpoint is not available"
    grep -q '^rabbitmq_' <<<"$metrics" || fail "$name: unexpected Prometheus response"
    pass "Prometheus endpoint answers"

    wait_log "$name" "All stable feature flags are enabled"
    flags="$(cli "$name" rabbitmqctl -q list_feature_flags name state stability)"
    if [ -n "$(awk '$2 == "disabled" && $3 == "stable"' <<<"$flags")" ]; then
        fail "$name: some stable feature flags are disabled"
    fi
    pass "all stable feature flags are enabled"
}

check_graceful_stop() {
    local name="$1" code

    docker stop -t 60 "$name" >/dev/null
    code="$(docker inspect -f '{{.State.ExitCode}}' "$name")"
    [ "$code" = "0" ] || fail "$name: exit code $code after SIGTERM, expected 0"
    pass "stops gracefully on SIGTERM"
}

check_sso_enabled() {
    local name="$1"

    grep -qx rabbitmq_auth_backend_oauth2 <<<"$(enabled_plugins "$name")" \
        || fail "$name: plugin rabbitmq_auth_backend_oauth2 is not enabled"
    grep -qF 'rabbit_auth_backend_internal,rabbit_auth_backend_oauth2' <<<"$(app_env "$name" rabbit auth_backends)" \
        || fail "$name: auth backends are not [internal, oauth2]"
    grep -qx '{ok,true}' <<<"$(app_env "$name" rabbitmq_management oauth_enabled)" \
        || fail "$name: management OAuth is not enabled"
    grep -qF "$OIDC_PROVIDER_URL" <<<"$(app_env "$name" rabbitmq_management oauth_provider_url)" \
        || fail "$name: RABBITMQ_OIDC_PROVIDER_URL is not interpolated"
    # auth_oauth2.additional_scopes_key is stored as extra_scopes_source.
    grep -qF "resource_access.${OIDC_CLIENT_ID}.roles" \
        <<<"$(app_env "$name" rabbitmq_auth_backend_oauth2 extra_scopes_source)" \
        || fail "$name: RABBITMQ_OIDC_CLIENT_ID is not interpolated"
    pass "SSO is enabled and the OIDC settings are interpolated"
}

check_sso_disabled() {
    local name="$1"

    if grep -qF 'rabbit_auth_backend_oauth2' <<<"$(app_env "$name" rabbit auth_backends)"; then
        fail "$name: the OAuth 2.0 auth backend is configured"
    fi
    if grep -qx '{ok,true}' <<<"$(app_env "$name" rabbitmq_management oauth_enabled)"; then
        fail "$name: management OAuth is enabled"
    fi
    pass "SSO is not configured"
}

echo "=== ${IMAGE}: defaults ==="
start default -e RABBITMQ_OIDC_PROVIDER_URL="$OIDC_PROVIDER_URL" -e RABBITMQ_OIDC_CLIENT_ID="$OIDC_CLIENT_ID"
wait_running "$CONTAINER"
check_common "$CONTAINER"
if [ "$FLAVOR" = "sso" ]; then
    check_sso_enabled "$CONTAINER"
else
    if grep -qx rabbitmq_auth_backend_oauth2 <<<"$(enabled_plugins "$CONTAINER")"; then
        fail "$CONTAINER: plugin rabbitmq_auth_backend_oauth2 is enabled in an image without SSO"
    fi
    check_sso_disabled "$CONTAINER"
fi
check_graceful_stop "$CONTAINER"

if [ "$FLAVOR" = "sso" ]; then
    echo "=== ${IMAGE}: ENABLE_OAUTH_CONFIG=false ==="
    start disabled -e ENABLE_OAUTH_CONFIG=false \
        -e RABBITMQ_OIDC_PROVIDER_URL="$OIDC_PROVIDER_URL" -e RABBITMQ_OIDC_CLIENT_ID="$OIDC_CLIENT_ID"
    wait_running "$CONTAINER"
    wait_log "$CONTAINER" "SSO is disabled"
    check_sso_disabled "$CONTAINER"

    echo "=== ${IMAGE}: OIDC settings missing ==="
    start unset -e RABBITMQ_OIDC_PROVIDER_URL= -e RABBITMQ_OIDC_CLIENT_ID=
    wait_running "$CONTAINER"
    wait_log "$CONTAINER" "Starting without SSO"
    check_sso_disabled "$CONTAINER"

    echo "=== ${IMAGE}: OIDC discovery validation switches ==="
    start discovery -e RABBITMQ_OIDC_DISCOVERY_VERIFY_ISSUER=false \
        -e RABBITMQ_OIDC_PROVIDER_URL="$OIDC_PROVIDER_URL" -e RABBITMQ_OIDC_CLIENT_ID="$OIDC_CLIENT_ID"
    wait_running "$CONTAINER"
    check_sso_enabled "$CONTAINER"
    case "$(docker exec "$CONTAINER" printenv RABBITMQ_VERSION)" in
        3.* | 4.[0-3].*)
            wait_log "$CONTAINER" "requires RabbitMQ 4.4 or newer"
            pass "discovery switches are skipped before RabbitMQ 4.4"
            ;;
        *)
            docker exec "$CONTAINER" grep -qx 'auth_oauth2.discovery.verify_issuer = false' \
                /etc/rabbitmq/conf.d/90-spryker-oauth2.conf || fail "$CONTAINER: discovery switch is not rendered"
            pass "discovery switches are rendered"
            ;;
    esac
fi

echo "All smoke tests passed for ${IMAGE}"
