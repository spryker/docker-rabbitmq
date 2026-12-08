# RabbitMQ 4.3 without SSO.
#
# Self-contained on purpose: it does not build FROM another spryker/rabbitmq tag, so CI jobs
# do not depend on each other's pushes. The same build is published as 4.3-amqp1 and
# 4.3-shovel: AMQP 1.0 is a core protocol since RabbitMQ 4.0 (rabbitmq_amqp1_0 is a no-op
# plugin kept for compatibility) and the Shovel plugins are enabled here.
FROM rabbitmq:4.3-management-alpine

# Plugins are enabled by writing enabled_plugins, exactly as `rabbitmq-plugins enable --offline` would.
# That command starts an Erlang VM during the build: slow when the other architecture is emulated
# (multi-arch builds), and the Erlang 29 VM of RabbitMQ 4.4 crashes under some emulators.
RUN apk add --no-cache curl jq \
    && echo '[rabbitmq_amqp1_0,rabbitmq_management,rabbitmq_management_agent,rabbitmq_prometheus,rabbitmq_shovel,rabbitmq_shovel_management].' \
        > /etc/rabbitmq/enabled_plugins

COPY --chmod=0755 spryker-entrypoint.sh /usr/local/bin/spryker-entrypoint.sh

ENTRYPOINT ["spryker-entrypoint.sh"]
CMD ["rabbitmq-server"]
