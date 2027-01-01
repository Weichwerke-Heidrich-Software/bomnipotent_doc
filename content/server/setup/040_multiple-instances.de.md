+++
title = "Mehrere Instanzen betreiben"
slug = "multiple-instances"
weight = 40
description = "Erfahren Sie, wie Sie mehrere Instanzen von BOMnipotent Server mit gemeinsamer Datenbank hinter einem Load Balancer betreiben."
+++

Eine einzelne Instanz von BOMnipotent Server ist für die meisten Anwendungsfälle ausreichend. Falls Ihr Dienst verfügbar bleiben soll, während eine Instanz ausfällt, können Sie mehrere davon hinter einem Load Balancer betreiben. Dies wird ab Version 2.3.0 unterstützt.

## Voraussetzungen

- Alle Instanzen verwenden dieselbe Datenbank, also dieselbe [`db_url`]({{% relref "/server/configuration/required/010_db-url" %}}).
- Alle Instanzen verwenden dieselbe Konfiguration. Dies schließt die `domain` ein, weil Benutzer ihre Anfragen für diese signieren.
- Falls Sie einen [Hauptschlüssel]({{% relref "/server/configuration/optional/080_master-key" %}}) verwenden, benötigen alle Instanzen denselben.
- Falls Sie [Datenbanksicherungen]({{% relref "/server/periodic-tasks/unscheduled/010_database-backup" %}}) verwenden, benötigen alle Instanzen Zugriff auf dasselbe Sicherungsverzeichnis. Eine Sicherung wird von derjenigen Instanz wiederhergestellt, welche die Anfrage erhält, und diese findet nur die Dateien in ihrem eigenen Verzeichnis.

Sie müssen Ihr [Abonnement]({{% relref "/server/setup/030_subscription" %}}) nur einmal aktivieren, weil der Schlüssel in der Datenbank gespeichert wird. Verifizierungslinks werden von allen Instanzen akzeptiert, unabhängig davon, welche sie versendet hat.

## Load Balancer

Verwenden Sie den Endpunkt [`/health/ready`]({{% relref "/server/configuration/optional/070_monitoring#zustand" %}}) jeder Instanz, um zu entscheiden, ob sie Anfragen erhalten soll.

Falls Ihr Load Balancer die TLS-Verschlüsselung übernimmt, muss er die IP-Adresse des Absenders im Header `X-Forwarded-For` weitergeben, wie im [Setup mit Reverse Proxy]({{% relref "/server/setup/starting/020_docker-compose-with-proxy" %}}). Andernfalls scheinen alle Anfragen ohne Anmeldung vom Load Balancer zu stammen, und die [DoS-Prävention]({{% relref "/server/configuration/optional/050_dos-prevention" %}}) blockiert sie möglicherweise gemeinsam.

## TLS-Zertifikate

Ab Version 2.4.0 können die Instanzen [automatisch ein TLS-Zertifikat beziehen]({{% relref "/server/configuration/required/030_tls-config#automatische-zertifikate" %}}). Sie teilen es sich über die Datenbank: Eine Instanz bestellt es, und alle anderen verwenden es nach wenigen Sekunden ebenfalls. Dabei spielt es keine Rolle, welche Instanz die Zertifizierungsstelle bei ihrer Prüfung erreicht.

Dies setzt voraus, dass Ihr Load Balancer verschlüsselte Verbindungen an die Instanzen weitergibt, ohne sie zu entschlüsseln. Falls er die TLS-Verschlüsselung selbst übernimmt, benötigt er ein eigenes Zertifikat.

## Anfragelimits

Jede Instanz zählt nur die Anfragen, die sie selbst erhält. Dies betrifft alle Limits der [DoS-Prävention]({{% relref "/server/configuration/optional/050_dos-prevention" %}}). Bei drei Instanzen kommen also bis zu dreimal so viele Anfragen durch. Falls Sie ein striktes Limit benötigen, konfigurieren Sie es in Ihrem Load Balancer.

## Zyklische Aufgaben

Die Instanzen stimmen ihre [zyklischen Aufgaben]({{% relref "/server/periodic-tasks/010_configuring-tasks" %}}) über die Datenbank ab. Eine Aufgabe läuft nie in zwei Instanzen gleichzeitig, und sie läuft nur einmal pro Zeitspanne, unabhängig von der Anzahl der Instanzen. Schlägt eine Ausführung fehl, kann eine andere Instanz sie wiederholen, bevor die Zeitspanne vorüber ist.

> Falls Sie sich über einen Connection Pooler mit der Datenbank verbinden, muss dieser für jede Sitzung eine Verbindung reservieren. PgBouncer im Transaktionsmodus tut dies zum Beispiel nicht, sodass Aufgaben doch gleichzeitig laufen können. Dasselbe gilt für das Bestellen von TLS-Zertifikaten.

## Metriken

Jede Instanz stellt ihre eigenen [Metriken]({{% relref "/server/configuration/optional/070_monitoring#metriken" %}}) bereit. Sammeln Sie diese daher direkt von jeder Instanz, statt über den Load Balancer.
