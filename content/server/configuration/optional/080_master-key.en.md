+++
title = "Master Key"
slug = "master-key"
weight = 80
description = "Learn how to encrypt the secrets that BOMnipotent Server stores in its database using a master key, and how to replace a leaked or lost one."
+++

BOMnipotent Server stores several secrets in its database:
- your [subscription key]({{% relref "/server/setup/030_subscription" %}}),
- a key that it generates itself to sign the links in verification emails,
- the secret key of the TLS certificate and the access to the ACME account, if the server [obtains its certificate automatically]({{% relref "/server/configuration/required/030_tls-config#automatic-certificates" %}}).

By default, they are stored in plain text, and are thus also readable in every [database backup]({{% relref "/server/periodic-tasks/unscheduled/010_database-backup" %}}).

Starting with version 2.3.0, you can provide a master key, with which the server encrypts these secrets.

> The master key only protects these secrets. All other content of the database, like BOMs and CSAF documents, is not encrypted by it.

## Setting a Master Key

The master key consists of 32 random bytes in base64 encoding. You can create one with OpenSSL:
```
openssl rand -base64 32
```

Provide it in the environment variable `BOMNIPOTENT_MASTER_KEY`. It is not part of the config file.

{{< tabs >}}
{{% tab title="docker compose" %}}
Add the key to your .env file:
```
BOMNIPOTENT_MASTER_KEY=<your-master-key>
```
Then pass it on to the server in your compose.yaml:
```yaml
services:
  # ...
  bomnipotent_server:
    # ...
    environment:
      # ...
      BOMNIPOTENT_MASTER_KEY: ${BOMNIPOTENT_MASTER_KEY}
```
{{% /tab %}}
{{% tab title="standalone" %}}
Add the key to the .env file next to your config file:
```
BOMNIPOTENT_MASTER_KEY=<your-master-key>
```
{{% /tab %}}
{{< /tabs >}}

Alternatively, you can [store the key in a file]({{% relref "/server/configuration/010_config-file#reading-secrets-from-files" %}}), and set `BOMNIPOTENT_MASTER_KEY_FILE` to its path.

The master key is only read when the server starts, so a restart is required. Secrets that are already in the database are encrypted during that start. The server logs whether it uses a master key:
``` {wrap="false" title="output"}
[INFO] Secrets in the database are encrypted.
```

> [!IMPORTANT]
> Store a copy of the master key in a safe place, separately from your database backups. A backup with encrypted secrets can only be fully used with the master key that was set when it was created, so keep the key for as long as you keep the backup.

If you run [several instances]({{% relref "/server/setup/040_multiple-instances" %}}) of the server, all of them need the same master key. To introduce one, stop all instances before starting them with the key.

## Replacing the Master Key

You can replace the master key at any time, for example because it was leaked:

1. Set `BOMNIPOTENT_MASTER_KEY` to the new key, and `BOMNIPOTENT_PREVIOUS_MASTER_KEY` to the old one. The latter also accepts the suffix `_FILE`.
2. Restart the server. It now encrypts all secrets with the new key. If you run several instances, stop all of them before starting them with the new key.
3. Once the server is [ready]({{% relref "/server/configuration/optional/070_monitoring#health" %}}), remove `BOMNIPOTENT_PREVIOUS_MASTER_KEY` again.

Keep the old key for as long as you have backups from before the change. To restore one of them, provide the old key as `BOMNIPOTENT_PREVIOUS_MASTER_KEY` again before starting the server.

> [!IMPORTANT]
> Replacing the master key does not change the secrets themselves. If somebody may have had access to both the old key and the content of the database or a backup, follow the steps for a [lost master key](#lost-master-key) instead. This also replaces the key for verification links, and the secrets for automatic TLS certificates.

## Wrong Master Key

If the database contains encrypted secrets, but the master key is missing or wrong, the server does not become ready. It logs an error that names all unreadable secrets, and exits after several attempts. Provide the correct key to solve this.

The secrets for [automatic TLS certificates]({{% relref "/server/configuration/required/030_tls-config#automatic-certificates" %}}) are an exception. If only these are unreadable, the server starts and logs an error, but it cannot use the stored certificate, so HTTPS connections fail.

## Lost Master Key

If the master key is lost, the secrets that were encrypted with it cannot be recovered, but they can be replaced. Your documents and users are not affected.

1. Stop BOMnipotent Server, including all instances.
2. Set `BOMNIPOTENT_MASTER_KEY` to a new key. Do not set `BOMNIPOTENT_PREVIOUS_MASTER_KEY`.
3. Run the server binary once with the option `--delete-unreadable-secrets`, and with the same config and environment as the server:

{{< tabs >}}
{{% tab title="docker compose" %}}
```
docker compose run --rm bomnipotent_server /usr/local/bin/bomnipotent_server --delete-unreadable-secrets /etc/bomnipotent_server/configs/config.toml
```
{{% /tab %}}
{{% tab title="standalone" %}}
```
/path/to/bomnipotent_server --delete-unreadable-secrets /path/to/bomnipotent_config/config.toml
```
{{% /tab %}}
{{< /tabs >}}

This does not start the server. It only deletes the secrets that cannot be decrypted, prints which ones these were, and exits.

4. Start the server.
5. [Activate your subscription]({{% relref "/server/setup/030_subscription" %}}) again, if its key was deleted.

The server generates a new key for verification links when it needs one. Links that have been sent before become invalid. Affected users can request a new one by repeating their [user request]({{% relref "/client/basics/020_account-creation" %}}).

If the secrets for automatic TLS certificates were deleted, the server registers a new ACME account and orders a new certificate. HTTPS connections fail until it has one. If the last order was only minutes ago, this takes 10 minutes or more.
