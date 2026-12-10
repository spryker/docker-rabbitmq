# RabbitMQ

## Description

Extends the official RabbitMQ management Alpine image with the plugins and tools required by Spryker.

* Based on: Official `RabbitMQ 4.1`, `RabbitMQ 4.2`, `RabbitMQ 4.3` and `RabbitMQ 4.4` (`rabbitmq:<version>-management-alpine`).
* Enabled plugins: `rabbitmq_management`, `rabbitmq_management_agent`, `rabbitmq_prometheus`, `rabbitmq_shovel`, `rabbitmq_shovel_management`.
* `-amqp1` variants additionally enable `rabbitmq_amqp1_0`. Starting with 4.3, every image enables it: AMQP 1.0 is a core protocol since RabbitMQ 4.0 and the plugin is a no-op, so the `-amqp1` and `-shovel` tags are the same image as the main tag.
* `-sso` variants additionally enable `rabbitmq_auth_backend_oauth2` and let users log in to the management UI with OpenID Connect. See [SSO images](#sso-images).

> Note: Provided images require additional configuration for development, staging and production use.

## Tags

| Tag                                                                                 | RabbitMQ version | Dockerfile                                                                                 |
|:------------------------------------------------------------------------------------|:-----------------|:-------------------------------------------------------------------------------------------|
| [spryker/rabbitmq:latest](https://hub.docker.com/r/spryker/rabbitmq/tags)           | 4.2              | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.2/Dockerfile)            |
| [spryker/rabbitmq:4.1](https://hub.docker.com/r/spryker/rabbitmq/tags)              | 4.1              | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.1/Dockerfile)            |
| [spryker/rabbitmq:4.1-amqp1](https://hub.docker.com/r/spryker/rabbitmq/tags)        | 4.1-amqp1        | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.1/amqp1/Dockerfile)      |
| [spryker/rabbitmq:4.1-shovel](https://hub.docker.com/r/spryker/rabbitmq/tags)       | 4.1-shovel       | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.1/shovel/Dockerfile)     |
| [spryker/rabbitmq:4.1-sso](https://hub.docker.com/r/spryker/rabbitmq/tags)          | 4.1-sso          | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.1-sso/Dockerfile)        |
| [spryker/rabbitmq:4.1-sso-amqp1](https://hub.docker.com/r/spryker/rabbitmq/tags)    | 4.1-sso-amqp1    | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.1-sso/amqp1/Dockerfile)  |
| [spryker/rabbitmq:4.1-sso-shovel](https://hub.docker.com/r/spryker/rabbitmq/tags)   | 4.1-sso-shovel   | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.1-sso/shovel/Dockerfile) |
| [spryker/rabbitmq:4.2](https://hub.docker.com/r/spryker/rabbitmq/tags)              | 4.2              | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.2/Dockerfile)            |
| [spryker/rabbitmq:4.2-amqp1](https://hub.docker.com/r/spryker/rabbitmq/tags)        | 4.2-amqp1        | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.2/amqp1/Dockerfile)      |
| [spryker/rabbitmq:4.2-shovel](https://hub.docker.com/r/spryker/rabbitmq/tags)       | 4.2-shovel       | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.2/shovel/Dockerfile)     |
| [spryker/rabbitmq:4.2-sso](https://hub.docker.com/r/spryker/rabbitmq/tags)          | 4.2-sso          | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.2-sso/Dockerfile)        |
| [spryker/rabbitmq:4.2-sso-amqp1](https://hub.docker.com/r/spryker/rabbitmq/tags)    | 4.2-sso-amqp1    | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.2-sso/amqp1/Dockerfile)  |
| [spryker/rabbitmq:4.2-sso-shovel](https://hub.docker.com/r/spryker/rabbitmq/tags)   | 4.2-sso-shovel   | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.2-sso/shovel/Dockerfile) |
| [spryker/rabbitmq:4.3](https://hub.docker.com/r/spryker/rabbitmq/tags)              | 4.3              | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.3/Dockerfile)            |
| [spryker/rabbitmq:4.3-amqp1](https://hub.docker.com/r/spryker/rabbitmq/tags)        | 4.3-amqp1        | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.3/Dockerfile)            |
| [spryker/rabbitmq:4.3-shovel](https://hub.docker.com/r/spryker/rabbitmq/tags)       | 4.3-shovel       | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.3/Dockerfile)            |
| [spryker/rabbitmq:4.3-sso](https://hub.docker.com/r/spryker/rabbitmq/tags)          | 4.3-sso          | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.3-sso/Dockerfile)        |
| [spryker/rabbitmq:4.3-sso-amqp1](https://hub.docker.com/r/spryker/rabbitmq/tags)    | 4.3-sso-amqp1    | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.3-sso/Dockerfile)        |
| [spryker/rabbitmq:4.3-sso-shovel](https://hub.docker.com/r/spryker/rabbitmq/tags)   | 4.3-sso-shovel   | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.3-sso/Dockerfile)        |
| [spryker/rabbitmq:4.4](https://hub.docker.com/r/spryker/rabbitmq/tags)              | 4.4              | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.4/Dockerfile)            |
| [spryker/rabbitmq:4.4-amqp1](https://hub.docker.com/r/spryker/rabbitmq/tags)        | 4.4-amqp1        | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.4/Dockerfile)            |
| [spryker/rabbitmq:4.4-shovel](https://hub.docker.com/r/spryker/rabbitmq/tags)       | 4.4-shovel       | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.4/Dockerfile)            |
| [spryker/rabbitmq:4.4-sso](https://hub.docker.com/r/spryker/rabbitmq/tags)          | 4.4-sso          | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.4-sso/Dockerfile)        |
| [spryker/rabbitmq:4.4-sso-amqp1](https://hub.docker.com/r/spryker/rabbitmq/tags)    | 4.4-sso-amqp1    | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.4-sso/Dockerfile)        |
| [spryker/rabbitmq:4.4-sso-shovel](https://hub.docker.com/r/spryker/rabbitmq/tags)   | 4.4-sso-shovel   | [:link:](https://github.com/spryker/docker-rabbitmq/blob/master/4.4-sso/Dockerfile)        |

## How to use

### Pull image
```bash
$ docker pull spryker/rabbitmq:4.2
```

### Dockerfile
```dockerfile
FROM spryker/rabbitmq:4.2
```

### docker-compose.yml
```yaml
broker:
    image: spryker/rabbitmq:4.2
```

## SSO images

The `-sso` images add OAuth 2.0 as a second authentication backend: internal users, such as the ones applications and CLI tools use, keep working.
Users log in to the management UI with the identity provider, for example Keycloak. The roles of their OAuth 2.0 client grant the permissions:

| Client role     | Permissions                                       |
|:----------------|:--------------------------------------------------|
| `rmq_viewer`    | `management` tag, read                            |
| `rmq_developer` | `management` tag, read and write                  |
| `rmq_admin`     | `administrator` tag, read, write and configure    |

| Environment variable                             | Default | Description                                                                                                                 |
|:-------------------------------------------------|:--------|:----------------------------------------------------------------------------------------------------------------------------|
| `RABBITMQ_OIDC_PROVIDER_URL`                     |         | Issuer URL of the identity provider, for example `https://keycloak.example.com/realms/spryker`. Required for SSO.          |
| `RABBITMQ_OIDC_CLIENT_ID`                        |         | OAuth 2.0 client of the management UI. Roles are read from the `resource_access.<client ID>.roles` claim. Required for SSO. |
| `ENABLE_OAUTH_CONFIG`                            | `true`  | Set to `false` to start an SSO image without SSO.                                                                           |
| `RABBITMQ_OIDC_DISCOVERY_VERIFY_ISSUER`          |         | 4.4 and newer: set to `false` if the `issuer` of the identity provider does not match its discovery endpoint.               |
| `RABBITMQ_OIDC_DISCOVERY_VERIFY_HTTPS_ENDPOINTS` |         | 4.4 and newer: set to `false` if the identity provider serves `http://` endpoints, for example in local development.        |

```yaml
broker:
    image: spryker/rabbitmq:4.4-sso
    environment:
        RABBITMQ_OIDC_PROVIDER_URL: https://keycloak.example.com/realms/spryker
        RABBITMQ_OIDC_CLIENT_ID: rabbitmq
```

Starting with 4.3, if `RABBITMQ_OIDC_PROVIDER_URL` or `RABBITMQ_OIDC_CLIENT_ID` is empty, an SSO image starts without SSO and logs a warning.

## Feature flags

Starting with 4.3, the images enable all stable feature flags once RabbitMQ has started, and log `All stable feature flags are enabled`.
RabbitMQ refuses to upgrade a node to the next minor version unless all feature flags of the current one are enabled.
Set `ENABLE_ALL_FEATURE_FLAGS=false` to manage feature flags yourself.

## Upgrading to RabbitMQ 4.3 and 4.4

* Upgrade one minor version at a time: 4.2 → 4.3 → 4.4. RabbitMQ 4.3 can be upgraded to only from 4.2.
* Back up the data volume first, because an upgrade cannot be rolled back: RabbitMQ 4.2 does not start on data that 4.3 has used,
  and 4.4 writes a classic queue message store format that 4.3 cannot read.
* RabbitMQ 4.3 removed Mnesia: Khepri is the only metadata store. A 4.2 node still on Mnesia, because it was upgraded from 4.1 and the `khepri_db`
  feature flag was never enabled, is migrated to Khepri when 4.3 starts on its data. This was verified for a single node, as on Spryker Cloud.
  In a cluster, enable all feature flags on 4.2 before upgrading: `rabbitmqctl enable_feature_flag all`.
* RabbitMQ 4.3 rejects the following by default. The default Spryker queue configuration, with durable queues and per-consumer prefetch, is not affected.
  Check project-specific queue options.
  * Non-durable (transient) non-exclusive queues.
  * Global QoS: `basic.qos` with `global=true`.
  * The queue arguments `x-queue-mode` and `x-queue-version=1`: classic queues v1 storage was removed.
* In RabbitMQ 4.3, quorum queues count only failed delivery attempts against `delivery-limit`: requeues with `basic.nack` no longer count.
* RabbitMQ 4.4 validates OpenID Connect discovery strictly. See `RABBITMQ_OIDC_DISCOVERY_*` in [SSO images](#sso-images).

See the release notes of [RabbitMQ 4.3.0](https://github.com/rabbitmq/rabbitmq-server/releases/tag/v4.3.0) and [RabbitMQ 4.4.0](https://github.com/rabbitmq/rabbitmq-server/releases/tag/v4.4.0).

## Development

Build images from the repository root, because Dockerfiles copy shared files from it.
`.github/smoke-test.sh` boots an image and checks it. CI runs it for every push.

```bash
$ docker build -f 4.4-sso/Dockerfile -t spryker/rabbitmq:4.4-sso .
$ bash .github/smoke-test.sh spryker/rabbitmq:4.4-sso sso
```

## More information
* [RabbitMQ official images](https://github.com/docker-library/rabbitmq)
* [RabbitMQ OAuth 2.0 authentication backend](https://www.rabbitmq.com/docs/oauth2)
* [Upgrading RabbitMQ](https://www.rabbitmq.com/docs/upgrade)
