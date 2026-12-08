#!/usr/bin/env bash
#
# Entrypoint of the Spryker RabbitMQ images, starting with RabbitMQ 4.3.
#
# A thin wrapper around the official docker-entrypoint.sh: RabbitMQ itself starts
# exactly as in the official image (same process tree, same signal handling), and
# the data directory is never touched.
#
# Before RabbitMQ starts (SSO images only):
#   Renders the OAuth 2.0 / OpenID Connect configuration into
#   /etc/rabbitmq/conf.d. See the "SSO images" section of README.md.
#
# After RabbitMQ has started (in the background):
#   Enables all stable feature flags. RabbitMQ refuses to upgrade a node to the
#   next minor version unless all of its feature flags are enabled.
#   Set ENABLE_ALL_FEATURE_FLAGS=false to opt out.

set -euo pipefail

readonly OAUTH_TEMPLATE="/etc/rabbitmq/templates/oauth2.conf"
readonly OAUTH_CONFIG="/etc/rabbitmq/conf.d/90-spryker-oauth2.conf"
readonly FEATURE_FLAGS_WAIT_SECONDS=1800

log() {
    printf '[%s] [spryker-entrypoint] %s\n' "$(date '+%F %T')" "$*" >&2
}

is_true() {
    case "${1:-}" in
        true | TRUE | True | 1 | yes | on) return 0 ;;
        *) return 1 ;;
    esac
}

# RabbitMQ 4.4+ validates OpenID Connect discovery documents strictly. These
# opt-in switches relax it for identity providers that do not comply, e.g. ones
# serving http:// endpoints. The keys do not exist before 4.4: a 4.3 node would
# refuse to boot with them, so they are skipped there.
render_discovery_setting() {
    local key="$1" value="$2"

    [ -n "$value" ] || return 0

    case "$value" in
        true | false) ;;
        *)
            log "WARNING: ignoring auth_oauth2.discovery.${key}=${value}: expected true or false"
            return 0
            ;;
    esac

    case "${RABBITMQ_VERSION:-}" in
        3.* | 4.[0-3].*)
            log "WARNING: ignoring auth_oauth2.discovery.${key}: requires RabbitMQ 4.4 or newer"
            return 0
            ;;
    esac

    printf 'auth_oauth2.discovery.%s = %s\n' "$key" "$value"
}

render_oauth_config() {
    # Never keep a configuration rendered by a previous start of this container.
    rm -f "$OAUTH_CONFIG" 2>/dev/null || log "WARNING: could not remove ${OAUTH_CONFIG}"

    # Images without SSO support do not ship the template.
    [ -f "$OAUTH_TEMPLATE" ] || return 0

    if ! is_true "${ENABLE_OAUTH_CONFIG:-true}"; then
        log "SSO is disabled (ENABLE_OAUTH_CONFIG=${ENABLE_OAUTH_CONFIG}): only internal users can log in"
        return 0
    fi

    if [ -z "${RABBITMQ_OIDC_PROVIDER_URL:-}" ] || [ -z "${RABBITMQ_OIDC_CLIENT_ID:-}" ]; then
        log "WARNING: RABBITMQ_OIDC_PROVIDER_URL and RABBITMQ_OIDC_CLIENT_ID must be set to enable SSO." \
            "Starting without SSO: only internal users can log in"
        return 0
    fi

    # $(VAR) placeholders in the template are interpolated by RabbitMQ itself.
    {
        cat "$OAUTH_TEMPLATE"
        render_discovery_setting verify_issuer "${RABBITMQ_OIDC_DISCOVERY_VERIFY_ISSUER:-}"
        render_discovery_setting verify_https_endpoints "${RABBITMQ_OIDC_DISCOVERY_VERIFY_HTTPS_ENDPOINTS:-}"
    } >"$OAUTH_CONFIG"

    log "SSO is enabled: issuer ${RABBITMQ_OIDC_PROVIDER_URL}, client ${RABBITMQ_OIDC_CLIENT_ID}"
}

enable_feature_flags() {
    local cookie="${HOME:-/var/lib/rabbitmq}/.erlang.cookie" waited=0

    # The CLI must not run before the server has created the Erlang cookie: if both
    # create it at the same time, one of them cannot open it, because OTP makes it
    # read-only, and the server fails to boot when it is the one.
    until [ -s "$cookie" ] && rabbitmq-diagnostics -q check_running >/dev/null 2>&1; do
        if [ "$waited" -ge "$FEATURE_FLAGS_WAIT_SECONDS" ]; then
            log "WARNING: RabbitMQ is not running after ${FEATURE_FLAGS_WAIT_SECONDS}s: feature flags were not enabled"
            return 0
        fi
        sleep 5
        waited=$((waited + 5))
    done

    if rabbitmqctl -q enable_feature_flag all >&2; then
        log "All stable feature flags are enabled"
    else
        log "WARNING: could not enable all feature flags." \
            "Run 'rabbitmqctl enable_feature_flag all' before upgrading RabbitMQ"
    fi
}

start_feature_flags_helper() {
    is_true "${ENABLE_ALL_FEATURE_FLAGS:-true}" || return 0

    # Run the CLI as the rabbitmq user, so that it leaves no root-owned files behind.
    if [ "$(id -u)" = '0' ]; then
        su-exec rabbitmq "${BASH_SOURCE[0]}" __enable-feature-flags &
    else
        "${BASH_SOURCE[0]}" __enable-feature-flags &
    fi
}

main() {
    if [ "${1:-}" = 'rabbitmq-server' ]; then
        render_oauth_config
        start_feature_flags_helper
    fi

    exec docker-entrypoint.sh "$@"
}

if [ "${1:-}" = '__enable-feature-flags' ]; then
    enable_feature_flags
else
    main "$@"
fi
