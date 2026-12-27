+++
title = "Database Backup"
slug = "database-backup"
weight = 10
description = "Create a full backup of the BOMnipotent database to be able to restore it at a later point."
+++

This task creates a full backup of the database and stores it to an SQL file.

The name of this task is `database_backup`, and it accepts the following [configurations]({{% relref "/server/periodic-tasks/010_configuring-tasks" %}}):
```toml
[[tasks]]
name = "database_backup"
directory = "/var/lib/bomnipotent_server/backups/"
period = "1 day" # Optional
scheduled = true # Optional
```

> [!IMPORTANT]
> The backup is created with the [pg_dump](https://www.postgresql.org/docs/current/app-pgdump.html) tool, and restored with [dropdb](https://www.postgresql.org/docs/current/app-dropdb.html), [createdb](https://www.postgresql.org/docs/current/app-createdb.html) and [psql](https://www.postgresql.org/docs/current/app-psql.html). The [official BOMnipotent container](https://hub.docker.com/r/wwhsoft/bomnipotent_server) comes with these tools pre-installed, but if your setup is directly running the BOMnipotent Server binary you need to make sure that they are available on the system. The container contains version 17 of these tools, which does not work with a database server of a higher major version.

The filename of the backup contains the name of the database and a timestamp. It is stored in the configured directory.

The directory refers to a path on the filesystem visible to BOMnipotent Server.

### Backups with Docker Compose

The official container runs with a read-only root filesystem in the recommended setups, and as a user with uid and gid 65532. To create backups, you need to mount a writable directory into it, preferably at `/var/lib/bomnipotent_server/backups/`, and configure the same path as `directory`.

To store the backups in a directory on the host, create it and hand it over to uid 65532:
```
mkdir -p backups/bomnipotent_db
sudo chown -R 65532:65532 backups/bomnipotent_db
```
> [!IMPORTANT]
> Do this before starting the container. Docker creates a missing directory as root, and BOMnipotent Server cannot write to it then. Backups from a server version before 2.3.0 belong to root as well, so the command above is also necessary for an existing directory.

Then add a bind mount to your Docker compose file:
```yaml
# ...
services:
  # ...
  bomnipotent_server:
    # ...
    volumes:
      # ...
      - type: bind
        source: ./backups/bomnipotent_db
        target: /var/lib/bomnipotent_server/backups/
        read_only: false # BOMnipotent requires write access in this case.
```
From there you can synchronise the backups with your backup server.

Alternatively you can use a named volume, mounted at `/var/lib/bomnipotent_server/backups`. Docker automatically gives a new volume the correct owner.

### Deleting Old Backups

By default, backups are kept forever. Since version 2.3.0 you can limit this with the optional `retention_period` parameter:
```toml
[[tasks]]
name = "database_backup"
directory = "/var/lib/bomnipotent_server/backups/"
retention_period = "30 days"
```
Every time the task runs, it deletes the backups of the same database in that directory that are older than this period. Other files are left alone.

> [!NOTE]
> Old backups are deleted before the new one is created, even if creating it then fails. Keep an eye on your logs, and choose a period which gives you enough time to react.

## Restoring a Backup

To restore a backup you can use the [`database-backup completely-restore`]({{% relref "/client/manager/040_backup-management#completely-restore" %}}) command of BOMnipotent Client.
