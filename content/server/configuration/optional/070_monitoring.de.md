+++
title = "Überwachung"
slug = "monitoring"
weight = 70
description = "Erfahren Sie, wie Sie BOMnipotent Server mithilfe seiner Health-Endpunkte und Metriken im Prometheus-Format überwachen."
+++

## Zustand

BOMnipotent Server bietet Endpunkte an, die Auskunft darüber geben, ob er funktioniert. Sie benötigen keine Konfiguration:

| Endpunkt | Erfolgreich, falls |
|---|---|
| `/health/live` | Der Server überhaupt antwortet. |
| `/health/ready` | Der Server Anfragen bearbeiten kann: Die Datenbank ist erreichbar und auf dem aktuellen Stand, und der Server fährt nicht gerade herunter. |
| `/health` | Wie `/health/ready`. |

Bei Erfolg antwortet ein Endpunkt mit dem Statuscode 200, andernfalls antwortet `/health/ready` mit 503.

Falls Ihre Container-Plattform Container neu startet, die eine Prüfung nicht bestehen, verwenden Sie dafür `/health/live`. Ein Neustart hilft nicht, wenn die Datenbank nicht erreichbar ist. Verwenden Sie `/health/ready`, um zu entscheiden, ob der Server Anfragen erhalten soll.

Die Server-Binärdatei kann diese Endpunkte selbst abfragen. Auf diese Weise prüft das [Docker-Compose-Setup]({{% relref "/server/setup/starting/010_docker-compose#composeyaml" %}}) den Zustand des Containers:
```
bomnipotent_server --health-check https://127.0.0.1:8443/health
```

## Metriken

BOMnipotent Server kann Metriken im Format von [Prometheus](https://prometheus.io/) bereitstellen. Um sie zu aktivieren, wählen Sie einen Port in Ihrer Konfigurationsdatei:
```toml
[metrics] # Dieser Abschnitt ist optional, ohne ihn gibt es keine Metriken
port = 9464
address = "127.0.0.1" # Optional, Standard ist "0.0.0.0", also alle IPv4-Adressen
```
Die Metriken sind dann über HTTP unter dem Pfad `/metrics` dieses Ports verfügbar. Eine Änderung dieses Abschnitts erfordert einen Neustart des Servers.

> [!IMPORTANT]
> Die Metriken sind weder verschlüsselt noch zugriffsbeschränkt. Stellen Sie sicher, dass der Port nur für das Programm erreichbar ist, das sie sammelt.

Behalten Sie innerhalb eines Containers die Standardadresse bei, weil die Metriken sonst nicht von außen erreichbar sind. Veröffentlichen Sie den Port nicht in Ihrer Compose-Datei. Fügen Sie stattdessen den sammelnden Container demselben Docker-Netzwerk hinzu, wo er die Metriken unter `http://bomnipotent_server:9464/metrics` erreicht.

Die folgenden Metriken sind verfügbar:

| Metrik | Labels | Bedeutung |
|---|---|---|
| `http_requests_total` | `method`, `status` | Anzahl der beantworteten Anfragen, ohne Health-Checks |
| `http_request_duration_seconds` | `method` | Histogramm der Antwortzeiten, ohne Health-Checks |
| `task_runs_total` | `task`, `result` | Anzahl der Ausführungen [zyklischer Aufgaben]({{% relref "/server/periodic-tasks" %}}), wobei das Ergebnis `success`, `failure`, oder `skipped` ist, falls die Aufgabe gerade in [einer anderen Instanz]({{% relref "/server/setup/040_multiple-instances" %}}) lief, oder innerhalb ihrer Zeitspanne bereits ausgeführt wurde |
| `db_pool_connections` | `state` | Anzahl der offenen Datenbankverbindungen, entweder `idle` (unbenutzt) oder `used` (benutzt) |
| `db_pool_max_connections` | | Maximale Anzahl der Datenbankverbindungen |
| `documents` | `kind` | Anzahl der Dokumente in der Datenbank, entweder der Art `bom`, `csaf`, oder `external_csaf` für [heruntergeladene CSAF-Dokumente]({{% relref "/server/periodic-tasks/unscheduled/020_download-csafs" %}}) |
| `tls_certificate_expiry_timestamp_seconds` | | Wann das verwendete [TLS-Zertifikat]({{% relref "/server/configuration/required/030_tls-config" %}}) abläuft, als Unix-Zeitstempel. Fehlt, falls es keines gibt. Ab Version 2.4.0 verfügbar |
| `acme_orders_total` | `result` | Anzahl der Versuche dieser Instanz, [automatisch ein TLS-Zertifikat zu beziehen]({{% relref "/server/configuration/required/030_tls-config#automatische-zertifikate" %}}), wobei das Ergebnis `success` oder `failure` ist. Ab Version 2.4.0 verfügbar |
