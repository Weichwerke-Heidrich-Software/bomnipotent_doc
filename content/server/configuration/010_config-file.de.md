+++
title = "Die Konfigurationsdatei"
slug = "config-file"
weight = 10
description = "Konfigurieren Sie BOMnipotent Server mit einer TOML-Datei. Erfahren Sie, wie Hot Reloading und Umgebungsvariablen die Konfiguration erleichtern."
+++

Ihre Instanz von BOMnipotent Server wird mithilfe einer Konfigurationsdatei konfiguriert. Sie enthält mehrere Werte, die im [TOML-Format](https://toml.io/en/) übergeben werden. Die [Anleitungen zum Starten des Servers]({{% relref "/server/setup/starting" %}}) enthalten jeweils eine Konfigurationsdatei, die Sie mit Ihren spezifischen Daten füllen können. Alle von BOMnipotent Server akzeptierten Konfigurationen werden im [Rest dieses Abschnitts]({{% relref "/server/configuration" %}}) beschrieben.

## (Neu-)Laden von Konfigurationen

Viele Konfigurationen unterstützen Hot Reloading. Dies bedeutet, dass Sie sie innerhalb der Datei ändern können und sie wirksam werden, ohne dass ein Neustart des Servers erforderlich ist. BOMnipotent Server erreicht dies, indem es auf Dateiänderungen in dem Verzeichnis lauscht, in dem sich die Konfigurationsdatei befindet. Sie können ein erfolgreiches Neuladen der Konfigurationen überprüfen, indem Sie sich die Protokolle ansehen:
```
docker logs bomnipotent_server -n 1
```
``` {wrap="false" title="output"}
2025-03-06 15:34:45 +00:00 [INFO] Configuration successfully reloaded from "/etc/bomnipotent_server/configs/config.toml"
```
Wenn etwas nicht wie vorgesehen funktioniert, informiert BOMnipotent Sie ebenfalls in den Protokollen darüber:
```
docker logs bomnipotent_server -n 6
```
``` {wrap="false" title="output"}
2025-03-06 16:11:03 +00:00 [ERROR] Failed to read config file "/etc/bomnipotent_server/configs/config.toml": Failed to parse config file: TOML parse error at line 5, column 1
  |
5 | starlight_throughput = "16 GW"
  | ^^^^^^^^^^^^^^^^^^^^
unknown field `starlight_throughput`, expected one of `allow_http`, `allow_tlp2`, `certificate_chain_path`, `db_url`, `default_tlp`, `domain`, `dos_prevention_limit`, `dos_prevention_period`, `log_level`, `provider_metadata_path`, `publisher_data`, `secret_key_path`, `tmp_admin`, `user_expiration_period`
```

> Wenn beim Laden der Konfiguration während des Serverstarts ein Fehler auftritt, wird der Vorgang abgebrochen. Wenn die Konfiguration für einen bereits laufenden Server nicht neu geladen werden kann, bleibt die letzte gültige Konfiguration unverändert.

Das offizielle [BOMnipotent Server-Docker-Image](https://hub.docker.com/r/wwhsoft/bomnipotent_server) sucht im Container unter dem Pfad `/etc/bomnipotent_server/configs/config.toml` nach der Konfigurationsdatei. Es wird empfohlen, den Containerpfad `/etc/bomnipotent_server/configs/` mit nur Leserechten an ein Verzeichnis Ihrer Wahl auf dem Hostcomputer zu binden.

Der Container läuft als Benutzer mit der uid und gid 65532, der die Konfigurationsdatei und alle darin referenzierten Dateien lesen können muss. Siehe die [Dateiberechtigungen]({{% relref "/server/setup/starting/010_docker-compose#dateiberechtigungen" %}}) der Einrichtungsanleitung.

> **Wichtig:** Damit das Hot Reloading funktioniert, muss Ihr Docker Volume an das **Verzeichnis** gebunden sein, in dem sich die Konfigurationsdatei befindet, **nicht an die Datei selbst**. Bei einer direkten Dateibindung empfängt BOMnipotent keine Dateiereignisse und kann die Konfiguration daher bei Änderungen nicht neu laden.

## Umgebungsvariablen

In Ihren Konfigurationsdateien können Sie auf Umgebungsvariablen verweisen. Verwenden Sie dazu einfach `${<irgendeine-Umbgeunsvariable>}` irgendwo in der Datei, wobei `<irgendeine-Umbgeunsvariable>` durch den Namen der Variable ersetzt wird.

Wenn Sie beispielsweise Folgendes angeben:
{{< tabs >}}
{{% tab title=".env" %}}
```
BOMNIPOTENT_DB_PW=eHD5B6S8Kze3
```
{{% /tab %}}
{{% tab title="bash" %}}
```
export BOMNIPOTENT_DB_PW=eHD5B6S8Kze3
```
{{% /tab %}}
{{% tab title="cmd" %}}
```
set BOMNIPOTENT_DB_PW=eHD5B6S8Kze3
```
{{% /tab %}}
{{% tab title="ps1" %}}
```
$env:BOMNIPOTENT_DB_PW = "eHD5B6S8Kze3"
```
{{% /tab %}}
{{% tab title="docker" %}}
```
docker run -e BOMNIPOTENT_DB_PW=eHD5B6S8Kze3 wwhsoft/bomnipotent_server --detach
```
{{% /tab %}}
{{< /tabs >}}
dann können Sie es in Ihrer config.toml wie folgt verwenden:
```toml
db_url = "postgres://bomnipotent_user:${BOMNIPOTENT_DB_PW}@bomnipotent_db:5432/bomnipotent_db"
```

> Sie würden dieses öffentlich verfügbare Beispielpasswort doch nicht wirklich verwenden, oder?

BOMnipotent Server unterstützt das Lesen von Variablen aus einer .env Datei. Wenn sich eine Datei mit genau diesem Namen, `.env`, neben Ihrer Konfigurationsdatei befindet, versucht der Server, sie auszuwerten, bevor die Konfiguration geladen wird. Ist eine Variable sowohl in der tatsächlichen Umgebung als auch in der .env-Datei gesetzt, hat die tatsächliche Umgebung Vorrang.

Das Ändern der .env-Datei während der Ausführung des BOMnipotent-Servers löst ein Hot Reloading und eine Neuauswertung sowohl der .env- als auch der Konfigurationsdatei aus.

### Geheimnisse aus Dateien lesen

Anstatt ein Geheimnis in einer Umgebungsvariable zu speichern, können Sie es in einer Datei ablegen. Auf diese Weise stellen zum Beispiel [Docker](https://docs.docker.com/compose/how-tos/use-secrets/) und Kubernetes Geheimnisse bereit. Hängen Sie dazu `_FILE` an den Namen der Variable an, und setzen Sie sie auf den Pfad der Datei:
```
BOMNIPOTENT_DB_PW_FILE=/run/secrets/bomnipotent_db_pw
```
Der Verweis in Ihrer config.toml bleibt `${BOMNIPOTENT_DB_PW}`. Zeilenumbrüche am Ende der Datei werden ignoriert. Sowohl `BOMNIPOTENT_DB_PW` als auch `BOMNIPOTENT_DB_PW_FILE` zu setzen ist ein Fehler.

> Innerhalb des Containers muss die Datei für die uid 65532 lesbar sein.

### Konfigurationswerte überschreiben

Umgebungsvariablen können Werte auch direkt setzen, ohne dass die Konfigurationsdatei auf sie verweist. Der Name einer solchen Variable besteht aus dem Präfix `BOMNIPOTENT`, den Abschnitten und dem Schlüssel, jeweils getrennt durch **zwei** Unterstriche:

| Umgebungsvariable | Entsprechung in der config.toml |
|---|---|
| `BOMNIPOTENT__DOMAIN=https://bomnipotent.example.com` | `domain = "https://bomnipotent.example.com"` |
| `BOMNIPOTENT__TLS__HTTP_MODE=redirect` | `http_mode = "redirect"` im Abschnitt `[tls]` |
| `BOMNIPOTENT__SMTP__SECRET_FILE=/run/secrets/smtp` | `secret = "<Inhalt der Datei>"` im Abschnitt `[smtp]` |

Diese Variablen haben Vorrang vor der Konfigurationsdatei, und können auch Werte ergänzen, die dort fehlen. Es gelten die folgenden Regeln:
- Wahrheitswerte, Zahlen, Arrays und Inline-Tabellen werden wie in TOML geschrieben. Alles andere wird als Zeichenkette gelesen. Falls eine Zeichenkette wie eine Zahl aussieht, setzen Sie sie in zusätzliche Anführungszeichen: `'"123"'`.
- Listen von Abschnitten, wie [`[[tasks]]`]({{% relref "/server/periodic-tasks/010_configuring-tasks" %}}), können nur als Ganzes ersetzt werden: `BOMNIPOTENT__TASKS='[{name = "database_backup", period = "1 day"}]'`.
- Ein unbekannter Abschnitt oder Schlüssel ist ein Fehler, genau wie in der Konfigurationsdatei.

### Betrieb ohne Konfigurationsdatei

Ab Version 2.3.0 können Sie auch auf eine Konfigurationsdatei verzichten, und die gesamte Konfiguration in diesen Variablen angeben. Starten Sie den Server dazu ohne den Pfad zu einer Konfigurationsdatei. Der Startbefehl des offiziellen Containers enthält diesen Pfad, daher müssen Sie ihn überschreiben. Eine minimale Konfiguration für einen Server [hinter einem Reverse Proxy]({{% relref "/server/setup/starting/020_docker-compose-with-proxy" %}}) sieht in einer Compose-Datei so aus:
```yaml
services:
  # ...
  bomnipotent_server:
    # ...
    command: ["/usr/local/bin/bomnipotent_server"]
    environment:
      BOMNIPOTENT__DB_URL: "postgres://bomnipotent_user:${BOMNIPOTENT_DB_PW}@bomnipotent_db:5432/bomnipotent_db"
      BOMNIPOTENT__DOMAIN: "https://bomnipotent.example.com"
      BOMNIPOTENT__TLS__HTTP_MODE: "serve" # Vor Version 2.4.0: BOMNIPOTENT__TLS__ALLOW_HTTP: "true"
      BOMNIPOTENT__PROVIDER_METADATA__PUBLISHER__NAME: "Example Company"
      BOMNIPOTENT__PROVIDER_METADATA__PUBLISHER__NAMESPACE: "https://example.com"
      BOMNIPOTENT__PROVIDER_METADATA__PUBLISHER__CATEGORY: "vendor"
```

Ohne Konfigurationsdatei liest der Server auch keine .env-Datei, und Hot Reloading ist nicht verfügbar. Docker Compose setzt weiterhin die Variablen aus der .env-Datei neben der Compose-Datei ein, wie für das Passwort in diesem Beispiel.
