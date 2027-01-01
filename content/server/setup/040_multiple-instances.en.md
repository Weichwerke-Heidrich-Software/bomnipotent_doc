+++
title = "Running Several Instances"
slug = "multiple-instances"
weight = 40
description = "Learn how to run several instances of BOMnipotent Server with a shared database behind a load balancer, and which limits apply per instance."
+++

A single instance of BOMnipotent Server is sufficient for most use cases. If you want your service to remain available while one instance is down, you can run several of them behind a load balancer. This is supported starting with version 2.3.0.

## Requirements

- All instances use the same database, meaning the same [`db_url`]({{% relref "/server/configuration/required/010_db-url" %}}).
- All instances use the same configuration. This includes the `domain`, because users sign their requests for it.
- If you use a [master key]({{% relref "/server/configuration/optional/080_master-key" %}}), all instances need the same one.
- If you use [database backups]({{% relref "/server/periodic-tasks/unscheduled/010_database-backup" %}}), all instances need access to the same backup directory. A backup is restored by whichever instance receives the request, and it only finds the files in its own directory.

You only need to [activate your subscription]({{% relref "/server/setup/030_subscription" %}}) once, because the key is stored in the database. Verification links are accepted by all instances, regardless of which one has sent them.

## Load Balancer

Use the endpoint [`/health/ready`]({{% relref "/server/configuration/optional/070_monitoring#health" %}}) of each instance to decide whether it should receive requests.

If your load balancer handles the TLS encryption, it needs to pass on the IP address of the sender in the header `X-Forwarded-For`, as in the [setup with a reverse proxy]({{% relref "/server/setup/starting/020_docker-compose-with-proxy" %}}). Otherwise, all requests without a login appear to come from the load balancer, and [DoS prevention]({{% relref "/server/configuration/optional/050_dos-prevention" %}}) may block them collectively.

## TLS Certificates

Starting with version 2.4.0, the instances can [obtain a TLS certificate automatically]({{% relref "/server/configuration/required/030_tls-config#automatic-certificates" %}}). They share it via the database: one instance orders it, and all others start using it after a few seconds. It does not matter which instance the certificate authority reaches for its check.

This requires that your load balancer passes encrypted connections on to the instances without decrypting them. If it handles the TLS encryption itself, it needs its own certificate.

## Rate Limits

Every instance only counts the requests that it receives itself. This concerns all limits for [DoS prevention]({{% relref "/server/configuration/optional/050_dos-prevention" %}}). With three instances, up to three times as many requests may get through. If you need a strict limit, configure it in your load balancer.

## Periodic Tasks

The instances coordinate their [periodic tasks]({{% relref "/server/periodic-tasks/010_configuring-tasks" %}}) via the database. A task never runs in two instances at the same time, and it only runs once per period, no matter how many instances there are. If a run fails, another instance may repeat it before the period is over.

> If you connect to the database through a pooling service, it has to reserve a connection for each session. PgBouncer in transaction mode, for example, does not do this, so tasks may run at the same time after all. The same applies to ordering TLS certificates.

## Metrics

Each instance provides its own [metrics]({{% relref "/server/configuration/optional/070_monitoring#metrics" %}}), so collect them from every instance directly instead of through the load balancer.
