+++
title = "Hauptschlüssel"
slug = "master-key"
weight = 80
description = "Erfahren Sie, wie Sie Geheimnisse in der Datenbank von BOMnipotent Server mit einem Hauptschlüssel verschlüsseln und diesen ersetzen."
+++

BOMnipotent Server speichert mehrere Geheimnisse in seiner Datenbank:
- Ihren [Abonnementschlüssel]({{% relref "/server/setup/030_subscription" %}}),
- einen selbst generierten Schlüssel, mit dem er die Links in Verifizierungsmails signiert,
- den geheimen Schlüssel des TLS-Zertifikats und den Zugang zum ACME-Konto, falls der Server [sein Zertifikat automatisch bezieht]({{% relref "/server/configuration/required/030_tls-config#automatische-zertifikate" %}}).

Standardmäßig werden sie im Klartext gespeichert, und sind somit auch in jeder [Datenbanksicherung]({{% relref "/server/periodic-tasks/unscheduled/010_database-backup" %}}) lesbar.

Ab Version 2.3.0 können Sie einen Hauptschlüssel (englisch "master key") angeben, mit dem der Server diese Geheimnisse verschlüsselt.

> Der Hauptschlüssel schützt nur diese Geheimnisse. Alle anderen Inhalte der Datenbank, wie BOMs und CSAF-Dokumente, werden damit nicht verschlüsselt.

## Einen Hauptschlüssel setzen

Der Hauptschlüssel besteht aus 32 zufälligen Bytes in base64-Kodierung. Sie können ihn mit OpenSSL erstellen:
```
openssl rand -base64 32
```

Geben Sie ihn in der Umgebungsvariable `BOMNIPOTENT_MASTER_KEY` an. Er ist kein Teil der Konfigurationsdatei.

{{< tabs >}}
{{% tab title="docker compose" %}}
Fügen Sie den Schlüssel Ihrer .env-Datei hinzu:
```
BOMNIPOTENT_MASTER_KEY=<Ihr-Hauptschlüssel>
```
Geben Sie ihn dann in Ihrer compose.yaml an den Server weiter:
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
Fügen Sie den Schlüssel der .env-Datei neben Ihrer Konfigurationsdatei hinzu:
```
BOMNIPOTENT_MASTER_KEY=<Ihr-Hauptschlüssel>
```
{{% /tab %}}
{{< /tabs >}}

Alternativ können Sie den Schlüssel [in einer Datei speichern]({{% relref "/server/configuration/010_config-file#geheimnisse-aus-dateien-lesen" %}}), und `BOMNIPOTENT_MASTER_KEY_FILE` auf deren Pfad setzen.

Der Hauptschlüssel wird nur beim Start des Servers gelesen, daher ist ein Neustart erforderlich. Geheimnisse, die sich bereits in der Datenbank befinden, werden bei diesem Start verschlüsselt. Der Server protokolliert, ob er einen Hauptschlüssel verwendet:
``` {wrap="false" title="output"}
[INFO] Secrets in the database are encrypted.
```

> [!IMPORTANT]
> Bewahren Sie eine Kopie des Hauptschlüssels an einem sicheren Ort auf, getrennt von Ihren Datenbanksicherungen. Eine Sicherung mit verschlüsselten Geheimnissen ist nur mit dem Hauptschlüssel vollständig nutzbar, der bei ihrer Erstellung gesetzt war. Behalten Sie den Schlüssel daher so lange wie die Sicherung.

Falls Sie [mehrere Instanzen]({{% relref "/server/setup/040_multiple-instances" %}}) des Servers betreiben, benötigen alle denselben Hauptschlüssel. Um ihn einzuführen, stoppen Sie alle Instanzen, bevor Sie sie mit dem Schlüssel starten.

## Den Hauptschlüssel ersetzen

Sie können den Hauptschlüssel jederzeit ersetzen, zum Beispiel weil er in fremde Hände gelangt ist:

1. Setzen Sie `BOMNIPOTENT_MASTER_KEY` auf den neuen Schlüssel, und `BOMNIPOTENT_PREVIOUS_MASTER_KEY` auf den alten. Auch bei Letzterem können Sie `_FILE` anhängen.
2. Starten Sie den Server neu. Er verschlüsselt nun alle Geheimnisse mit dem neuen Schlüssel. Falls Sie mehrere Instanzen betreiben, stoppen Sie alle, bevor Sie sie mit dem neuen Schlüssel starten.
3. Sobald der Server [bereit]({{% relref "/server/configuration/optional/070_monitoring#zustand" %}}) ist, entfernen Sie `BOMNIPOTENT_PREVIOUS_MASTER_KEY` wieder.

Behalten Sie den alten Schlüssel, solange Sie Sicherungen aus der Zeit vor der Änderung haben. Um eine davon wiederherzustellen, geben Sie den alten Schlüssel vor dem Start des Servers wieder als `BOMNIPOTENT_PREVIOUS_MASTER_KEY` an.

> [!IMPORTANT]
> Das Ersetzen des Hauptschlüssels ändert die Geheimnisse selbst nicht. Falls jemand sowohl auf den alten Schlüssel als auch auf den Inhalt der Datenbank oder einer Sicherung Zugriff gehabt haben könnte, folgen Sie stattdessen den Schritten für einen [verlorenen Hauptschlüssel](#verlorener-hauptschlüssel). Dadurch werden auch der Schlüssel für Verifizierungslinks und die Geheimnisse für automatische TLS-Zertifikate ersetzt.

## Falscher Hauptschlüssel

Falls die Datenbank verschlüsselte Geheimnisse enthält, der Hauptschlüssel aber fehlt oder falsch ist, wird der Server nicht bereit. Er protokolliert einen Fehler, der alle nicht lesbaren Geheimnisse benennt, und beendet sich nach mehreren Versuchen. Geben Sie den richtigen Schlüssel an, um dies zu beheben.

Die Geheimnisse für [automatische TLS-Zertifikate]({{% relref "/server/configuration/required/030_tls-config#automatische-zertifikate" %}}) sind eine Ausnahme. Falls nur diese nicht lesbar sind, startet der Server und protokolliert einen Fehler, kann das gespeicherte Zertifikat aber nicht verwenden, sodass HTTPS-Verbindungen fehlschlagen.

## Verlorener Hauptschlüssel

Falls der Hauptschlüssel verloren ist, können die damit verschlüsselten Geheimnisse nicht wiederhergestellt, aber ersetzt werden. Ihre Dokumente und Benutzer sind davon nicht betroffen.

1. Stoppen Sie BOMnipotent Server, einschließlich aller Instanzen.
2. Setzen Sie `BOMNIPOTENT_MASTER_KEY` auf einen neuen Schlüssel. Setzen Sie `BOMNIPOTENT_PREVIOUS_MASTER_KEY` nicht.
3. Führen Sie die Server-Binärdatei einmal mit der Option `--delete-unreadable-secrets` aus, mit derselben Konfiguration und Umgebung wie den Server:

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

Dies startet den Server nicht. Es löscht nur die Geheimnisse, die nicht entschlüsselt werden können, gibt aus, welche dies waren, und beendet sich.

4. Starten Sie den Server.
5. [Aktivieren Sie Ihr Abonnement]({{% relref "/server/setup/030_subscription" %}}) erneut, falls dessen Schlüssel gelöscht wurde.

Der Server generiert einen neuen Schlüssel für Verifizierungslinks, sobald er ihn benötigt. Zuvor versendete Links werden ungültig. Betroffene Benutzer können einen neuen anfordern, indem sie ihre [Benutzeranfrage]({{% relref "/client/basics/020_account-creation" %}}) wiederholen.

Falls die Geheimnisse für automatische TLS-Zertifikate gelöscht wurden, registriert der Server ein neues ACME-Konto und bestellt ein neues Zertifikat. Bis er es hat, schlagen HTTPS-Verbindungen fehl. Falls die letzte Bestellung erst wenige Minuten her ist, dauert dies 10 Minuten oder länger.
