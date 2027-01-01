+++
title = "Docker Compose"
slug = "docker-compose"
weight = 10
description = "Learn how to set up BOMnipotent Server using Docker Compose, making it directly available from the internet."
+++

The recommended and easiest setup for BOMnipotent Server uses [docker compose](https://docs.docker.com/compose/). This variant of the setup will make BOMnipotent Server directly reachable from the internet. If you want to handle traffic through a reverse proxy, check out [another setup]({{% relref "/server/setup/starting/020_docker-compose-with-proxy" %}}) instead.

## Suggested File Structure

The suggested file structure in the favourite directory of your server looks like this:
```
├── .env
├── bomnipotent_config
│   ├── config.toml
│   ├── config.toml.default
│   ├── open_pgp_public_key.asc
│   └── open_pgp_secret_key.asc
└── compose.yaml
```

This tutorial will walk through the files and explain them one by one.

## .env

BOMnipotent Server requires some protected information. This includes the passwords for the SQL database, for the secret OpenPGP key, and for the SMTP server.

It is best practice to store these password inside a separate .env file instead of directly in the compose.yaml.

> The name of the file must be `.env`, otherwise docker will not recognise it.

Your .env file should look like this:
```
BOMNIPOTENT_DB_PW=<your-database-password>
PGP_PASSPHRASE=<the-passphrase-for-your-open-pgp-key>
SMTP_SECRET=<your-smtp-authentication-secret>
```

> [!NOTE]
> If you are using a versioning system to store your setup, do not forget to add `.env` to your .gitignore or analogous ignore file!

## config.toml

BOMnipotent Server needs a configuration file, which is explained in more detail in [another section]({{% relref "/server/configuration/010_config-file" %}}).

> The name of the file is arbitrary in principle, but the ready-to-deploy BOMnipotent Server docker container is set up to look for `config.toml`.

An exemplary configuration looks like this:
```toml {wrap="false" title="config.toml"}
# The db_url has the structure [db_client]://[user]:[password]@[container]:[port]/[db]
# Note that ${BOMNIPOTENT_DB_PW} references an environment variable.
db_url = "postgres://bomnipotent_user:${BOMNIPOTENT_DB_PW}@bomnipotent_db:5432/bomnipotent_db"
# Domain behind which bomnipotent server will be hosted
domain = "https://bomnipotent.<your-domain>.<top-level>"

# Optional, but recommended
[open_pgp]
# The path to your public OpenPGP key
public_key_path = "/etc/bomnipotent_server/configs/open_pgp_public_key.asc"
# The path to your secret OpenPGP key
secret_key_path = "/etc/bomnipotent_server/configs/open_pgp_secret_key.asc"
# An optional passphrase to access your secret OpenPGP key
passphrase = "${PGP_PASSPHRASE}"

[tls]
# The path to your full TLS certificate chain
certificate_chain_path = "/etc/ssl/certs/<your-TLS-certificate-chain.crt>"
# The path to your secret TLS key
secret_key_path = "/etc/ssl/private/<your-secret-TLS-key>"

[smtp]
# The username for your mail provider, typically your mail address
user = "<you@yourdomain.com>"
# The smtp endpoint of your mail provider
endpoint = "<your.smtp.host>"
# The secret to authenticate against the mail provider, typically your password
secret = "${SMTP_SECRET}"

# Publisher data according to the CSAF Standard linked below
[provider_metadata.publisher]
name = "<Provide the name of your organsiation>"
# Namespace of your organisation, in form of a complete URL
namespace = "https://<your-domain>.<top-level>"
# This is most likely the enum variant you want
category = "vendor"
# Contact details are optional and in free form
contact_details = "<For security inquiries, please contact us at...>"
```
Fill in the braces with your data.

> The [section about TLS configuration]({{% relref "/server/configuration/required/030_tls-config" %}}) contains more detailed information to avoid common pitfalls.
>
> Starting with version 2.4.0, the server can also [obtain the certificate automatically]({{% relref "/server/configuration/required/030_tls-config#automatic-certificates" %}}). You then do not need any certificate files, and can leave out the bind mount of `/etc/ssl` in the [compose.yaml](#composeyaml).

If you prefer using a local smtp relay station, have a look at the [necessary adjustments]({{% relref "/integration/010_smtp-server#communication-via-smtp-relay" %}}) to the compose file.

The publisher data is used to comply with the [OASIS CSAF standard](https://docs.oasis-open.org/csaf/csaf/v2.0/os/csaf-v2.0-os.html#3218-document-property---publisher).

> The [section about provider-metadata]({{% relref "/server/configuration/required/050_provider-metadata" %}}) goes into more details what the fields actually mean.

It is recommended to store your config.toml file inside a dedicated directory, `bomnipotent_config` in this example. The docker compose file will grant read access to this folder. This setup has two advantages:
- In the unlikely case of a security breach of the BOMnipotent Server container, an attacker would only have access to you config directory, and nothing else on your server.
- BOMnipotent Server will watch the directory for changes and will try to reload the configuration file if it has changed. This does **not** work when exposing only a single file to the docker container.

> Many configuration values support hot reloading, meaning they can be modified without restarting the server.

After having set up your config.toml, you may want to copy it as for example config.toml.default, to be able to quickly restore your initial configuration. This is entirely optional, though.

## open_pgp_*_key.asc

OpenPGP is a standard for encrypting and signing files and messages. [Another page]({{% relref "/integration/060_open-pgp" %}}) of this documentation contains an overview and a comprehensive introduction to the topic.

The secret key is used to sign the downloaded [BOMs]({{% relref "/client/consumer/010_boms#download" %}}) and [CSAF documents]({{% relref "/client/consumer/040_csaf-docs#download" %}}).

If your secret key is protected by a passphrase, you have to provide it in the [.env](#env) file and use it in the [config.toml](#configtoml). Otherwise you can omit this argument.

The public key is required by the users of your server to verify the signature. For this reason, it is found under `<your-domain>/openpgp-key.asc`.

> BOMnipotent Server realises if you accidentally mixed up public and secret key, or if they do not fit together.

Only if you provide both key files in the [config.toml](#configtoml) can BOMnipotent Server mark you as a [csaf_trusted_provider](https://docs.oasis-open.org/csaf/csaf/v2.0/os/csaf-v2.0-os.html#723-role-csaf-trusted-provider).

## File Permissions

The BOMnipotent Server container does not run as root, but with the user ID (uid) and group ID (gid) 65532. All files it needs have to be readable for this user. On the host, hand the config directory to the group 65532:
```
sudo chgrp -R 65532 bomnipotent_config
sudo chmod 2750 bomnipotent_config
sudo chmod 640 bomnipotent_config/*
```
This way you stay the owner of the files, the server can read them, and nobody else can access your secret OpenPGP key. The leading `2` makes new files in the directory belong to the group 65532 as well.

The secret TLS key needs to be readable as well. It is typically located in `/etc/ssl/private`, which is only accessible for root and, on some distributions, members of a dedicated group. You can grant access to uid 65532 without changing the existing permissions by using an access control list (on Debian based systems, `setfacl` is part of the package `acl`):
```
sudo setfacl -m u:65532:x /etc/ssl/private
sudo setfacl -m u:65532:r /etc/ssl/private/<your-secret-TLS-key>
```

> [!IMPORTANT]
> Renewing your certificate may create a new key file. In that case, you need to grant the read access again. Starting with version 2.4.0, the server then [uses the new certificate]({{% relref "/server/configuration/required/030_tls-config#renewing-the-certificate-files" %}}) without a restart.

The certificate chain in `/etc/ssl/certs` is public and usually readable for everyone already.

## compose.yaml

The compose file is where you specify the container setup. Once it is running smoothly, it does not need to be modified very often, but initially understanding it can take some time if you are new to docker.

> The file needs to be called `compose.yaml`, docker can be a bit picky otherwise.

A completely ready to deploy compose file looks like this:
{{< tabs >}}
{{% tab title="annotated" %}}
```yaml
# Giving the setup a name is optional, it will be derived by docker otherwise.
name: bomnipotent_server_containers

# The docker containers need to communicate, and they need a network for that.
networks:
  # This network needs a reference
  bomnipotent_network:
    # Since the containers are on the same docker host, "bridge" is a reasonable driver choice.
    driver: bridge
    # Giving the network the same name as the reference is ok.
    name: bomnipotent_network

volumes:
  # Define the volume for persistent storage of the database
  bomnipotent_data:
    driver: local

services:
  bomnipotent_db:
    # Name of the database container
    container_name: bomnipotent_db
    deploy:
      resources:
        limits:
          # Limit the CPU usage to 0.5 cores
          cpus: "0.5"
          # Limit the memory usage to 512MB
          memory: "512M"
    environment:
      # Set the database name
      POSTGRES_DB: bomnipotent_db
      # Set the database user
      POSTGRES_USER: bomnipotent_user
      # Set the database password from the .env file variable
      POSTGRES_PASSWORD: ${BOMNIPOTENT_DB_PW}
    healthcheck:
      # Check if the database is ready
      test: ["CMD-SHELL", "pg_isready -U bomnipotent_user -d bomnipotent_db"]
      # Interval between health checks
      interval: 60s
      # Timeout for each health check
      timeout: 10s
      # Number of retries before considering the container unhealthy
      retries: 5
      # Start period before the first health check
      start_period: 10s
    # Use the specified PostgreSQL image
    # You may adjust the container tag, but database backups do not work with a major version above 17
    image: postgres:17
    logging:
      # Use the local logging driver
      driver: local
      options:
        # Limit the log size to 10MB
        max-size: "10m"
        # Keep a maximum of 3 log files
        max-file: "3"
    networks:
      # Connect to the specified network
      - bomnipotent_network
    # Restart the container if it has stopped for some reason other than a user command
    restart: always
    volumes:
      # Mount the volume for persistent data storage
      - bomnipotent_data:/var/lib/postgresql

  bomnipotent_server:
    # The server does not need any Linux capabilities
    cap_drop:
      - ALL
    # Name of the server container
    container_name: bomnipotent_server
    depends_on:
      # Ensure the database service is healthy before starting the server
      bomnipotent_db:
        condition: service_healthy
    deploy:
      resources:
        limits:
          # Limit the CPU usage to 0.5 cores
          cpus: "0.5"
          # Limit the memory usage to 512MB
          memory: "512M"
    environment:
      # Pass the database password on to the server.
      BOMNIPOTENT_DB_PW: ${BOMNIPOTENT_DB_PW}
      # Pass the SMTP secret on to the server.
      SMTP_SECRET: ${SMTP_SECRET}
      # Pass the OpenPGP passphrase on to the server.
      PGP_PASSPHRASE: ${PGP_PASSPHRASE}
    healthcheck:
      # The image contains no curl, so the server binary checks itself
      # The TLS certificate is not validated for the loopback address 127.0.0.1
      test: ["CMD", "/usr/local/bin/bomnipotent_server", "--health-check", "https://127.0.0.1:8443/health"]
      # Interval between health checks
      interval: 60s
      # Timeout for each health check
      timeout: 10s
      # Number of retries before considering the container unhealthy
      retries: 5
      # Start period before the first health check
      start_period: 10s
    # This is the official docker image running a BOMnipotent Server instance.
    image: wwhsoft/bomnipotent_server:latest
    logging:
      # Use the local logging driver
      driver: local
      options:
        # Limit the log size to 10MB
        max-size: "10m"
        # Keep a maximum of 3 log files
        max-file: "3"
    networks:
      # Connect to the specified network
      - bomnipotent_network
    ports:
      # Map port 443 on the host to port 8443 on the container
      # This allows to connect to it via encrypted communication from the internet
      - target: 8443
        published: 443
    # Restart the container if it has stopped for some reason other than a user command
    restart: always
    # The server only needs to write to /tmp (and to the backup directory, if configured)
    read_only: true
    # Processes inside the container cannot gain additional privileges
    security_opt:
      - no-new-privileges:true
    tmpfs:
      - /tmp
    volumes:
      # Bind mount the config folder on the host
      - type: bind
        source: ./bomnipotent_config
        target: /etc/bomnipotent_server/configs/
        read_only: true
      # Bind mount the SSL directory, so that BOMnipotent can find the TLS certificate and key
      - type: bind
        source: /etc/ssl
        target: /etc/ssl
        read_only: true
```
{{% /tab %}}
{{% tab title="not annotated" %}}
```yaml
name: bomnipotent_server_containers

networks:
  bomnipotent_network:
    driver: bridge
    name: bomnipotent_network

volumes:
  bomnipotent_data:
    driver: local

services:
  bomnipotent_db:
    container_name: bomnipotent_db
    deploy:
      resources:
        limits:
          cpus: "0.5"
          memory: "512M"
    environment:
      POSTGRES_DB: bomnipotent_db
      POSTGRES_USER: bomnipotent_user
      POSTGRES_PASSWORD: ${BOMNIPOTENT_DB_PW}
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U bomnipotent_user -d bomnipotent_db"]
      interval: 60s
      timeout: 10s
      retries: 5
      start_period: 10s
    image: postgres:17
    logging:
      driver: local
      options:
        max-size: "10m"
        max-file: "3"
    networks:
      - bomnipotent_network
    restart: always
    volumes:
      - bomnipotent_data:/var/lib/postgresql

  bomnipotent_server:
    cap_drop:
      - ALL
    container_name: bomnipotent_server
    depends_on:
      bomnipotent_db:
        condition: service_healthy
    deploy:
      resources:
        limits:
          cpus: "0.5"
          memory: "512M"
    environment:
      BOMNIPOTENT_DB_PW: ${BOMNIPOTENT_DB_PW}
      SMTP_SECRET: ${SMTP_SECRET}
      PGP_PASSPHRASE: ${PGP_PASSPHRASE}
    healthcheck:
      test: ["CMD", "/usr/local/bin/bomnipotent_server", "--health-check", "https://127.0.0.1:8443/health"]
      interval: 60s
      timeout: 10s
      retries: 5
      start_period: 10s
    image: wwhsoft/bomnipotent_server:latest
    logging:
      driver: local
      options:
        max-size: "10m"
        max-file: "3"
    networks:
      - bomnipotent_network
    ports:
      - target: 8443
        published: 443
    restart: always
    read_only: true
    security_opt:
      - no-new-privileges:true
    tmpfs:
      - /tmp
    volumes:
      - type: bind
        source: ./bomnipotent_config
        target: /etc/bomnipotent_server/configs/
        read_only: true
      - type: bind
        source: /etc/ssl
        target: /etc/ssl
        read_only: true
```
{{% /tab %}}
{{< /tabs >}}

Store this as `compose.yaml`. Then, call:
{{< tabs >}}
{{% tab title="long" %}}
```
docker compose up --detach
```
{{% /tab %}}
{{% tab title="short" %}}
```
docker compose up -d
```
{{% /tab %}}
{{< /tabs >}}

Your server is now up and running!

Run `docker ps` to check if it is healthy.
