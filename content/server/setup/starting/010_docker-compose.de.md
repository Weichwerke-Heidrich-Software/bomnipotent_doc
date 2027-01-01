+++
title = "Docker Compose"
slug = "docker-compose"
weight = 10
description = "Erfahren Sie, wie Sie den BOMnipotent-Server mit Docker Compose einrichten und direkt aus dem Internet verfügbar machen."
+++

Das empfohlene und einfachste Setup für BOMnipotent Server verwendet [Docker Compose](https://docs.docker.com/compose/). Diese Variante des Setups macht BOMnipotent Server direkt vom Internet erreichbar. Falls Sie den Traffic über einen Reverse Proxy handhaben wollen, nutzen Sie stattdessen eine [andere Anleitung]({{% relref "/server/setup/starting/020_docker-compose-with-proxy" %}}).

## Vorgeschlagene Dateistruktur

Die vorgeschlagene Dateistruktur im Lieblingsverzeichnis Ihres Servers sieht folgendermaßen aus:
```
├── .env
├── bomnipotent_config
│   ├── config.toml
│   ├── config.toml.default
│   ├── open_pgp_public_key.asc
│   └── open_pgp_secret_key.asc
└── compose.yaml
```

Dieses Tutorial führt Sie durch die Dateien und erklärt sie einzeln.

## .env

BOMnipotent-Server benötigt einige geschützte Informationen. Dazu gehören die Passwörter für die SQL Datenbank, für den geheimen OpenPGP Schlüssel, und für den SMTP Server.

Es empfiehlt sich, diese Passwörter in einer separaten .env-Datei zu speichern, anstatt direkt im compose.yaml.

> Der Name der Datei muss `.env` lauten, ansonsten erkennt Docker sie nicht.

Ihre .env-Datei sollte so aussehen:
```
BOMNIPOTENT_DB_PW=<Ihr-Datenbank-Passwort>
PGP_PASSPHRASE=<Die-Passphrase-zu-Ihrem-OpenPGP-Schlüssel>
SMTP_SECRET=<Ihr-SMTP-Authentifizierungs-Geheimnis>
```

> [!NOTE]
> Falls Sie ein Versionierungssystem zum Speichern Ihres Setups verwenden, vergessen Sie nicht, `.env` zu Ihrer .gitignore oder analogen Ignore-Datei hinzuzufügen!

## config.toml

BOMnipotent Server benötigt eine Konfigurationsdatei, die in [einem anderen Abschnitt]({{% relref "/server/configuration/010_config-file" %}}) ausführlicher erläutert wird.

> Der Name der Datei ist grundsätzlich beliebig, aber der einsatzbereite Docker-Container von BOMnipotent Server ist so eingerichtet, dass er nach `config.toml` sucht.

Eine beispielhafte Konfiguration sieht so aus:
```toml {wrap="false" title="config.toml"}
# Die db_url hat die Struktur [db_client]://[Benutzer]:[Passwort]@[Container]:[Port]/[db]
# Beachten Sie, dass ${BOMNIPOTENT_DB_PW} auf eine Umgebungsvariable verweist.
db_url = "postgres://bomnipotent_user:${BOMNIPOTENT_DB_PW}@bomnipotent_db:5432/bomnipotent_db"
# Domain, hinter der der Bomnipotent-Server gehostet wird
domain = "https://bomnipotent.<Ihre-Domain>.<Top-Level>"

# Optional, aber empfohlen
[open_pgp]
# Der Pfad zu Ihrem öffentlichen OpenPGP Schlüssel
public_key_path = "/etc/bomnipotent_server/configs/open_pgp_public_key.asc"
# Der Pfad zu Ihrem geheimen OpenPGP Schlüssel
secret_key_path = "/etc/bomnipotent_server/configs/open_pgp_secret_key.asc"
# Eine optionale Passphrase um auf ihren geheimen OpenPGP Schlüssel zuzugreifen
passphrase = "${PGP_PASSPHRASE}"

[tls]
# Der Pfad zu Ihrer vollständigen TLS-Zertifikatskette
certificate_chain_path = "/etc/ssl/certs/<Ihre-TLS-Zertifikatskette.crt>"
# Der Pfad zu Ihrem geheimen TLS-Schlüssel
secret_key_path = "/etc/ssl/private/<Ihr-geheimer-TLS-Schlüssel>"

[smtp]
# Der Nutzername für den Mail-Anbieter, üblicherweise Ihre Mail Adresse
user = "<you@yourdomain.com>"
# Der SMTP Endpunkt Ihres Mail-Anbieters
endpoint = "<your.smtp.host>"
# Das Geheimnis um sich gegenüber dem Mail-Anbieter zu authentifizierenn, üblicherweise Ihr Passwort
secret = "${SMTP_SECRET}"

# Herausgeberdaten gemäß dem unten verlinkten CSAF-Standard
[provider_metadata.publisher]
name = "<Geben Sie den Namen Ihrer Organisation an>"
# Namespace Ihrer Organisation in Form einer vollständigen URL
namespace = "https://<Ihre Domain>.<Top-Level>"
# Dies ist höchstwahrscheinlich die gewünschte Kategorie
category = "vendor"
# Kontaktdaten sind optional und in freier Form
contact_details = "<Bei Sicherheitsfragen kontaktieren Sie uns bitte unter...>"
```
Füllen Sie die Klammern mit Ihren Daten aus.

> Der [Abschnitt über TLS Konfiguration]({{% relref "/server/configuration/required/030_tls-config" %}}) enthält detailliertere Information wie Sie übliche Fallstricke verhindern können.
>
> Ab Version 2.4.0 kann der Server das Zertifikat auch [automatisch beziehen]({{% relref "/server/configuration/required/030_tls-config#automatische-zertifikate" %}}). Sie benötigen dann keine Zertifikatsdateien, und können das Einbinden von `/etc/ssl` in der [compose.yaml](#composeyaml) weglassen.

Falls Sie es bevorzugen, eine lokal laufende SMTP Relay Station zu nutzen, schauen Sie sich die [notwendigen Anpassungen]({{% relref "/integration/010_smtp-server#kommunikation-über-smtp-relay" %}}) der compose Datei an.

Die Herausgeberdaten werden verwendet, um dem [OASIS CSAF-Standard](https://docs.oasis-open.org/csaf/csaf/v2.0/os/csaf-v2.0-os.html#3218-document-property---publisher) zu entsprechen.

> Der [Abschnitt über Provider-Metadata]({{% relref "/server/configuration/required/050_provider-metadata" %}}) enthält mehr Details dazu was die verschiedenen Felder bedeuten.

Es wird empfohlen, Ihre config.toml-Datei in einem dedizierten Verzeichnis zu speichern, in diesem Beispiel `bomnipotent_config`. Die Docker-Compose-Datei gewährt Lesezugriff auf diesen Ordner. Dieses Setup hat zwei Vorteile:
- Im unwahrscheinlichen Fall einer Sicherheitsverletzung des BOMnipotent Server-Containers hätte ein Angreifer nur Zugriff auf Ihr Konfigurationsverzeichnis und sonst nichts auf Ihrem Server.
- BOMnipotent Server überwacht das Verzeichnis auf Änderungen und versucht, die Konfigurationsdatei neu zu laden, wenn sie geändert wurde. Dies funktioniert **nicht**, wenn nur eine einzige Datei dem Docker-Container zugänglich gemacht wird.

> Viele Konfigurationseinstellungen unterstützen Hot Reloading, d. h. sie können geändert werden, ohne den Server neu zu starten.

Nachdem Sie Ihre config.toml eingerichtet haben, möchten Sie sie möglicherweise beispielsweise als config.toml.default kopieren, um Ihre ursprüngliche Konfiguration schnell wiederherstellen zu können. Dies ist jedoch völlig optional.

## open_pgp_*_key.asc

OpenPGP ist ein Standard zum Verschlüsseln und Signieren von Dateien und Nachrichten. Eine [andere Seite]({{% relref "/integration/060_open-pgp" %}}) dieser Dokumentation bietet einen Überblick sowie einen leichten Einstieg in das Thema.

Der geheime Schlüssel wird verwendet, um heruntergeladene [BOMs]({{% relref "/client/consumer/010_boms#herunterladen" %}}) und [CSAF Dokumente]({{% relref "/client/consumer/040_csaf-docs#herunterladen" %}}) zu signieren.

Falls Ihr geheimer Schlüssel durch eine Passphrase geschützt ist, müssen Sie diese in der [.env](#env) Datei angeben und in der [config.toml](#configtoml) verwenden. Andernfalls können Sie das Argument weglassen.

Der öffentliche Schlüssel wird von den Verwendern Ihres Servers benötigt, um die Signatur zu überprüfen. Er ist deswegen unter der URL `<Ihre-Domain>/openpgp-key.asc` zu finden.

> BOMnipotent Server bemerkt, falls Sie aus Versehen öffentlichen und geheimen Schlüssel vertauschen, oder falls diese nicht zusammenpassen.

Nur falls Sie beide Schlüsseldateien in der [config.toml](#configtoml) angeben darf BOMnipotent Server sie als [csaf_trusted_provider](https://docs.oasis-open.org/csaf/csaf/v2.0/os/csaf-v2.0-os.html#723-role-csaf-trusted-provider) ausweisen.

## Dateiberechtigungen

Der BOMnipotent-Server-Container läuft nicht als root, sondern mit der User-ID (uid) und Group-ID (gid) 65532. Alle Dateien, die er benötigt, müssen für diesen Benutzer lesbar sein. Übergeben Sie auf dem Host das Konfigurationsverzeichnis an die Gruppe 65532:
```
sudo chgrp -R 65532 bomnipotent_config
sudo chmod 2750 bomnipotent_config
sudo chmod 640 bomnipotent_config/*
```
So bleiben Sie Eigentümer der Dateien, der Server kann sie lesen, und niemand sonst hat Zugriff auf Ihren geheimen OpenPGP-Schlüssel. Die führende `2` sorgt dafür, dass auch neue Dateien im Verzeichnis der Gruppe 65532 gehören.

Auch der geheime TLS-Schlüssel muss lesbar sein. Er liegt üblicherweise in `/etc/ssl/private`, worauf nur root und, bei manchen Distributionen, Mitglieder einer eigenen Gruppe zugreifen können. Mit einer Access Control List können Sie der uid 65532 Zugriff gewähren, ohne die bestehenden Berechtigungen zu ändern (auf Debian-basierten Systemen ist `setfacl` Teil des Pakets `acl`):
```
sudo setfacl -m u:65532:x /etc/ssl/private
sudo setfacl -m u:65532:r /etc/ssl/private/<Ihr-geheimer-TLS-Schlüssel>
```

> [!IMPORTANT]
> Beim Erneuern Ihres Zertifikats kann eine neue Schlüsseldatei entstehen. In diesem Fall müssen Sie den Lesezugriff erneut gewähren. Ab Version 2.4.0 [verwendet der Server das neue Zertifikat]({{% relref "/server/configuration/required/030_tls-config#erneuern-der-zertifikatsdateien" %}}) dann ohne Neustart.

Die Zertifikatskette in `/etc/ssl/certs` ist öffentlich und üblicherweise bereits für alle lesbar.

## compose.yaml

In der Compose-Datei geben Sie das Container-Setup an. Sobald es reibungslos läuft, muss es nicht mehr so ​​oft geändert werden, aber wenn Sie Docker noch nicht kennen, kann es einige Zeit dauern, bis Sie es verstanden haben.

> Die Datei muss `compose.yaml` heißen, da kann Docker etwas pingelig sein.

Eine vollständig einsatzbereite Compose-Datei sieht so aus:
{{< tabs >}}
{{% tab title="kommentiert" %}}
```yaml
# Es ist optional, dem Setup einen Namen zu geben, andernfalls wird er von Docker hergeleitet.
name: bomnipotent_server_containers

# Die Docker-Container müssen kommunizieren und benötigen dafür ein Netzwerk.
networks:
  # Dieses Netzwerk benötigt eine Referenz
  bomnipotent_network:
    # Da sich die Container auf demselben Docker-Host befinden, ist "bridge" eine sinnvolle Treiberwahl.
    driver: bridge
    # Es ist in Ordnung, dem Netzwerk denselben Namen wie der Referenz zu geben.
    name: bomnipotent_network

volumes:
  # Definieren Sie das Volume für die dauerhafte Speicherung der Datenbank
  bomnipotent_data:
    driver: local

services:
  bomnipotent_db:
    # Name des Datenbankcontainers
    container_name: bomnipotent_db
    deploy:
      resources:
        limits:
          # Begrenzen Sie die CPU-Auslastung auf 0,5 Kerne
          cpus: "0.5"
          # Begrenzen Sie die Speicherauslastung auf 512 MB
          memory: "512M"
    environment:
      # Legen Sie den Datenbanknamen fest
      POSTGRES_DB: bomnipotent_db
      # Legen Sie den Datenbankbenutzer fest
      POSTGRES_USER: bomnipotent_user
      # Legen Sie das Datenbankkennwort aus der .env-Dateivariable fest
      POSTGRES_PASSWORD: ${BOMNIPOTENT_DB_PW}
    healthcheck:
      # Überprüfen Sie, ob die Datenbank bereit ist
      test: ["CMD-SHELL", "pg_isready -U bomnipotent_user -d bomnipotent_db"]
      # Intervall zwischen Integritätsprüfungen
      interval: 60s
      # Timeout für jede Integritätsprüfung
      timeout: 10s
      # Anzahl der Wiederholungsversuche, bevor der Container als fehlerhaft betrachtet wird
      retries: 5
      # Startzeitraum vor der ersten Integritätsprüfung
      start_period: 10s
    # Verwenden Sie das angegebene PostgreSQL-Image
    # Sie können den Container-Tag anpassen, aber Datenbank-Backups funktionieren nicht mit einer Hauptversion über 17
    image: postgres:17
    logging:
      # Verwenden Sie den lokalen Protokollierungstreiber
      driver: local
      options:
        # Begrenzen Sie die Protokollgröße auf 10 MB
        max-size: "10m"
        # Bewahren Sie maximal 3 Protokolldateien auf
        max-file: "3"
    networks:
      # Stellen Sie eine Verbindung zum angegebenen Netzwerk her
      - bomnipotent_network
    # Starten Sie den Container neu, wenn er aus einem anderen Grund als einem Benutzerbefehl angehalten wurde
    restart: always
    volumes:
      # Mounten Sie das Volume für die dauerhafte Datenspeicherung
      - bomnipotent_data:/var/lib/postgresql

  bomnipotent_server:
    # Der Server benötigt keine Linux-Capabilities
    cap_drop:
      - ALL
    # Name des Servercontainers
    container_name: bomnipotent_server
    depends_on:
      # Stellen Sie sicher, dass der Datenbankdienst fehlerfrei ist, bevor Sie den Server starten
      bomnipotent_db:
        condition: service_healthy
    deploy:
      resources:
        limits:
          # Begrenzen Sie die CPU-Auslastung auf 0,5 Kerne
          cpus: "0.5"
          # Begrenzen Sie die Speicherauslastung auf 512 MB
          memory: "512M"
    environment:
      # Geben Sie das Datenbankkennwort an den Server weiter.
      BOMNIPOTENT_DB_PW: ${BOMNIPOTENT_DB_PW}
      # Geben Sie das SMTP Geheimnis an den Server weiter.
      SMTP_SECRET: ${SMTP_SECRET}
      # Die OpenPGP-Passphrase an den Server weitergeben.
      PGP_PASSPHRASE: ${PGP_PASSPHRASE}
    healthcheck:
      # Das Image enthält kein curl, daher prüft sich die Server-Binärdatei selbst
      # Für die Loopback-Adresse 127.0.0.1 wird das TLS-Zertifikat nicht validiert
      test: ["CMD", "/usr/local/bin/bomnipotent_server", "--health-check", "https://127.0.0.1:8443/health"]
      # Intervall zwischen den Integritätsprüfungen
      interval: 60s
      # Timeout für jede Integritätsprüfung
      timeout: 10s
      # Anzahl der Wiederholungsversuche, bevor der Container als fehlerhaft betrachtet wird
      retries: 5
      # Startzeitraum vor dem ersten Integritätscheck
      start_period: 10s
    # Dies ist das offizielle Docker-Image, auf dem eine BOMnipotent-Serverinstanz ausgeführt wird.
    image: wwhsoft/bomnipotent_server:latest
    logging:
      # Verwenden Sie den lokalen Protokollierungstreiber
      driver: local
      options:
        # Begrenzen Sie die Protokollgröße auf 10 MB
        max-size: "10m"
        # Bewahren Sie maximal 3 Protokolldateien auf
        max-file: "3"
    networks:
      # Stellen Sie eine Verbindung zum angegebenen Netzwerk her
      - bomnipotent_network
    ports:
      # Ordnen Sie Port 443 auf dem Host Port 8443 auf dem Container zu
      # Dies ermöglicht die Verbindung über verschlüsselte Kommunikation 
      - target: 8443
        published: 443
    # Starten Sie den Container neu, wenn er aus einem anderen Grund als einem Benutzerbefehl angehalten wurde
    restart: always
    # Der Server muss nur nach /tmp schreiben (und in das Backup-Verzeichnis, falls konfiguriert)
    read_only: true
    # Prozesse im Container können keine zusätzlichen Privilegien erlangen
    security_opt:
      - no-new-privileges:true
    tmpfs:
      - /tmp
    volumes:
      # Mounten Sie den Konfigurationsordner auf dem Host per Bind
      - type: bind
        source: ./bomnipotent_config
        target: /etc/bomnipotent_server/configs/
        read_only: true
      # Mounten Sie das SSL-Verzeichnis per Bind, damit BOMnipotent das TLS-Zertifikat und den Schlüssel findet.
      - type: bind
        source: /etc/ssl
        target: /etc/ssl
        read_only: true
```
{{% /tab %}}
{{% tab title="unkommentiert" %}}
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

Speichern Sie diese Datei als `compose.yaml`. Dann rufen Sie:
{{< tabs >}}
{{% tab title="lang" %}}
```
docker compose up --detach
```
{{% /tab %}}
{{% tab title="kurz" %}}
```
docker compose up -d
```
{{% /tab %}}
{{< /tabs >}}

Ihr Server ist jetzt einsatzbereit!

Rufen Sie `docker ps` um den Zustand des Servers zu überprüfen.
