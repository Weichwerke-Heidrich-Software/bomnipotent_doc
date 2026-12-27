+++
title = "Datenbanksicherung"
slug = "database-backup"
weight = 10
description = "Erstellen Sie eine vollständige Sicherung ihrer BOMnipotent Datenbank um sie zu einem späteren Zeitpunkt wiederherstellen zu können."
+++

Diese Aufgabe erstellt eine vollständige Sicherung der Datenbank und speichert sie als SQL Datei.

Der Name dieser Aufgabe lautet `database_backup`. Sie akzeptiert die folgenden [Konfigurationen]({{% relref "/server/periodic-tasks/010_configuring-tasks" %}}):
```toml
[[tasks]]
name = "database_backup"
directory = "/var/lib/bomnipotent_server/backups/"
period = "1 day" # Optional
scheduled = true # Optional
```

> [!IMPORTANT]
> Die Sicherung wird mit dem [pg_dump](https://www.postgresql.org/docs/current/app-pgdump.html) erstellt, und mit [dropdb](https://www.postgresql.org/docs/current/app-dropdb.html), [createdb](https://www.postgresql.org/docs/current/app-createdb.html) und [psql](https://www.postgresql.org/docs/current/app-psql.html) wiederhergestellt. Der [offizielle BOMnipotent Container](https://hub.docker.com/r/wwhsoft/bomnipotent_server) hat diese Tools vorinstalliert, aber falls Ihr Setup direkt die BOMnipotent Server Binary verwendet müssen Sie sicherstellen, dass sie auf dem System verfügbar sind. Der Container enthält Version 17 dieser Tools, welche nicht mit einem Datenbankserver einer höheren Hauptversion funktionieren.

Der Dateiname der Sicherung enthält den Namen der Datenbank sowie einen Zeitstempel. Sie wird in den konfigurierten Ordner gespeichert.

Der Ordner bezieht sich auf einen Pfad auf dem Dateisystem, welches BOMnipotent Server sieht.

### Sicherungen mit Docker Compose

In den empfohlenen Setups läuft der offizielle Container mit einem schreibgeschützten Root-Dateisystem, und als Benutzer mit der uid und gid 65532. Um Sicherungen zu erstellen müssen Sie ein beschreibbares Verzeichnis in den Container einbinden, am besten unter `/var/lib/bomnipotent_server/backups/`, und denselben Pfad als `directory` konfigurieren.

Um die Sicherungen in einem Verzeichnis auf dem Host zu speichern, erstellen Sie es und übergeben Sie es an die uid 65532:
```
mkdir -p backups/bomnipotent_db
sudo chown -R 65532:65532 backups/bomnipotent_db
```
> [!IMPORTANT]
> Tun Sie dies, bevor Sie den Container starten. Docker erstellt ein fehlendes Verzeichnis als root, und BOMnipotent Server kann dann nicht hineinschreiben. Auch Sicherungen einer Server-Version vor 2.3.0 gehören root, weshalb der obige Befehl ebenfalls für ein bereits existierendes Verzeichnis nötig ist.

Fügen Sie dann ein Bind-Mount in Ihrer Docker compose Datei hinzu:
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
        read_only: false # BOMnipotent benötigt in diesem Fall Schreibrechte.
```
Von dort können Sie die Sicherung mit Ihrem Sicherungsserver synchronisieren.

Alternativ können Sie ein benanntes Volume verwenden, eingebunden unter `/var/lib/bomnipotent_server/backups`. Docker gibt einem neuen Volume automatisch den richtigen Eigentümer.

### Alte Sicherungen löschen

Standardmäßig werden Sicherungen für immer aufbewahrt. Seit Version 2.3.0 können Sie dies mit dem optionalen Parameter `retention_period` begrenzen:
```toml
[[tasks]]
name = "database_backup"
directory = "/var/lib/bomnipotent_server/backups/"
retention_period = "30 days"
```
Bei jeder Ausführung löscht die Aufgabe die Sicherungen derselben Datenbank in diesem Verzeichnis, die älter als dieser Zeitraum sind. Andere Dateien bleiben unberührt.

> [!NOTE]
> Alte Sicherungen werden gelöscht, bevor die neue erstellt wird, auch wenn deren Erstellung dann fehlschlägt. Behalten Sie Ihre Logs im Auge, und wählen Sie einen Zeitraum, der Ihnen genügend Zeit zum Reagieren lässt.

## Sicherung wiederherstellen

Um eine Sicherung wiederherzustellen können Sie den [`database-backup completely-restore`]({{% relref "/client/manager/040_backup-management#vollständige-wiederherstellung" %}}) Befehl von BOMnipotent Client verwenden.
