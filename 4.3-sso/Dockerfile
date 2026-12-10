# RabbitMQ 4.3 with SSO (OAuth 2.0 / OpenID Connect), see "SSO images" in README.md.
#
# 4.3/Dockerfile plus the OAuth 2.0 auth backend and its configuration template. Self-contained
# for the same reason. The same build is published as 4.3-sso-amqp1 and 4.3-sso-shovel.
FROM rabbitmq:4.3-management-alpine

# Plugins are enabled by writing enabled_plugins, exactly as `rabbitmq-plugins enable --offline` would.
# That command starts an Erlang VM during the build: slow when the other architecture is emulated
# (multi-arch builds), and the Erlang 29 VM of RabbitMQ 4.4 crashes under some emulators.
RUN apk add --no-cache curl jq \
    && echo '[rabbitmq_amqp1_0,rabbitmq_auth_backend_oauth2,rabbitmq_management,rabbitmq_management_agent,rabbitmq_prometheus,rabbitmq_shovel,rabbitmq_shovel_management].' \
        > /etc/rabbitmq/enabled_plugins

COPY rabbitmq-sso.conf /etc/rabbitmq/templates/oauth2.conf
COPY --chmod=0755 spryker-entrypoint.sh /usr/local/bin/spryker-entrypoint.sh

ENTRYPOINT ["spryker-entrypoint.sh"]
CMD ["rabbitmq-server"]
