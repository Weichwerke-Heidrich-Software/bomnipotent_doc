+++
title = "TLS-Konfiguration"
slug = "tls-config"
weight = 30
description = "Erfahren Sie, wie Sie TLS für Ihren BOMnipotent-Server konfigurieren, um sichere HTTPS-Verbindungen zu gewährleisten. Schritt-für-Schritt-Anleitung inklusive."
+++

> Der TLS-Abschnitt der Konfigurationsdatei **unterstützt kein** Hot Reloading. Sie müssen den Server nach der Änderung neu starten. Nur der *Inhalt* der [Zertifikatsdateien](#erneuern-der-zertifikatsdateien) wird im laufenden Betrieb neu geladen.

## Was ist TLS?

> Dieser Abschnitt soll Personen, die noch nie mit TLS zu tun hatten, ein allgemeines Verständnis des Prozesses vermitteln. Sie können gerne direkt zum [Abschnitt über die Konfiguration](#tls-konfiguration) springen.

Transport Layer Security (TLS), manchmal auch mit seinem alten Namen Secure Socket Layer (SSL) bezeichnet, ist für das "S" in "HTTPS" verantwortlich. Es ist eine sehr ausgereifte, intelligente und weit verbreitete Methode zur Ende-zu-Ende Verschlüsselung der Kommunikation über das Internet. Es kann aber auch zu viel Kopfzerbrechen führen.

Grob umrissen funktioniert TLS wie in den folgenden Absätzen beschrieben:

Ihr Server generiert ein Paar aus geheimem und öffentlichem Schlüssel. Jeder kann den öffentlichen Schlüssel verwenden, um entweder eine Nachricht zu *ver*schlüsseln, die nur der geheime Schlüssel *ent*schlüsseln kann, oder um eine Nachricht zu *ent*schlüsseln, die mit dem geheimen Schlüssel *ver*schlüsselt wurde.

Wenn ein Client Ihren Server kontaktiert und um Verschlüsselung bittet, antwortet dieser mit dem Senden eines TLS-Zertifikats. Es enthält mehrere wichtige Felder:
- Den öffentlichen Schlüssel Ihres Servers, mit dem der Client nun Nachrichten senden kann, die nur der Server lesen kann.
- Die Domäne(n), für die dieses Zertifikat gültig ist. Diese werden normalerweise im Feld "Subject Alternative Names" (SAN) gespeichert und sollen sicherstellen, dass der Client wirklich mit der Adresse kommuniziert, die er erreichen wollte.
- Eine digitale Signatur, die kryptografisch beweist, dass das Zertifikat unterwegs nicht verändert wurde.
- Vieles mehr. Sehen Sie sich einfach ein beliebiges Zertifikat in Ihrem Browser an.

Die digitale Signatur wird *nicht* mit dem geheimen Schlüssel des Servers erstellt, da der Client diesem Schlüssel noch nicht vertraut. Stattdessen sind auf Ihrem Computer einige (mehrere hundert) öffentliche Schlüssel gespeichert, die zu sogenannten "Root Certificate Authorities" oder "Stammzertifizierungsstellen" gehören. Ihre Aufgabe ist es, Serverzertifikate zu signieren, nachdem sie überprüft haben, dass der Inhaber des geheimen Schlüssels auch der Besitzer der Domänen ist, auf die sie Anspruch erheben.

Aus praktischen Gründen signieren die Stammzertifizierungsstellen normalerweise kein Serverzertifikat direkt, sondern ein Zwischenzertifikat, welches dann zum Signieren des endgültigen Zertifikats verwendet wird.

Insgesamt sieht die Vertrauenskette also folgendermaßen aus:
1. Der Client vertraut der Stammzertifizierungsstelle.
1. Die Stammzertifizierungsstelle vertraut der Zwischenzertifizierungsstelle.
1. Die Zwischenzertifizierungsstelle vertraut dem Server.

Daher entscheidet sich der Client, dem Server zu vertrauen und eine verschlüsselte Verbindung aufzubauen.

## TLS-Konfiguration

Da BOMnipotent dem Secure-by-Default Prinzip folgt, fordert es von Ihnen mindestens eine Aussage zur TLS-Verschlüsselung. Der Abschnitt `tls` Ihrer [Konfigurationsdatei]({{% relref "/server/configuration/010_config-file" %}}) akzeptiert die folgenden Felder:

```toml
[tls]
http_mode = "off" # Optional, Alternativen sind "redirect" und "serve"
hsts_max_age_secs = 300 # Optional, ist standardmäßig nicht gesetzt
certificate_chain_path = "your-chain.crt"
secret_key_path = "your-key.pem"
```

Um verschlüsselte Verbindungen anzubieten, benötigt der Server ein TLS-Zertifikat. Es gibt zwei Wege, eines bereitzustellen:
- Sie kümmern sich selbst um das Zertifikat, und geben die Pfade zu dessen Dateien an. Wenn Sie entweder den [certificate_chain_path](#certificate_chain_path) oder den [secret_key_path](#secret_key_path) festlegen, müssen Sie auch den jeweils anderen Wert festlegen. Darüber hinaus prüft der Server, ob Zertifikat und Schlüssel zusammenpassen.
- Der Server [bezieht und erneuert das Zertifikat automatisch](#automatische-zertifikate).

Einer davon ist *erforderlich*, es sei denn, Sie erlauben ausdrücklich unverschlüsselte Verbindungen, indem Sie [http_mode](#http_mode) auf "serve" setzen (da der Server sonst keine Verbindung anbieten könnte).

### http_mode

Dieses optionale Feld legt fest, wie Ihr BOMnipotent-Server mit unverschlüsselten Verbindungen umgeht. Es ist ab Version 2.4.0 verfügbar, und akzeptiert die folgenden Werte:

| Wert | Bedeutung |
|---|---|
| `"off"` | Der Server nimmt keine unverschlüsselten Verbindungen an. Dies ist der Standard. |
| `"redirect"` | Der Server leitet unverschlüsselte Anfragen auf HTTPS um. |
| `"serve"` | Der Server beantwortet unverschlüsselte Anfragen genau wie verschlüsselte. |

> Der Default Port für HTTP ist 8080, er kann aber [frei konfiguriert]({{% relref "/server/configuration/optional/060_port-binding" %}}) werden.

#### serve

Dies ist sinnvoll, falls Ihr Server hinter einem Reverse-Proxy läuft und nur über das lokale Netzwerk mit ihm kommuniziert. In diesem Setup ist der Server nicht direkt vom Internet aus erreichbar, sodass der Reverse-Proxy die Verschlüsselung für ihn übernehmen kann.

Bitte beachten Sie, dass der [OASIS CSAF-Standard](https://docs.oasis-open.org/csaf/csaf/v2.0/os/csaf-v2.0-os.html#713-requirement-3-tls) erfordert, dass der Zugriff auf Ihre CSAF-Dokumente verschlüsselt ist!

#### redirect

Dies ist nützlich, falls Ihr Server direkt vom Internet aus erreichbar ist, weil Benutzer, die Ihre Domain ohne `https://` eingeben, trotzdem an der richtigen Stelle landen. Der Server leitet sie auf denselben Pfad unter Ihrer konfigurierten [Domain]({{% relref "/server/configuration/required/020_domain" %}}) um, die mit `https://` beginnen muss. Nur die [Health-Endpunkte]({{% relref "/server/configuration/optional/070_monitoring#zustand" %}}) und die Anfragen einer Zertifizierungsstelle werden weiterhin direkt beantwortet.

Dafür muss der HTTP-Port von außen erreichbar sein. Veröffentlichen Sie ihn in Ihrer Compose-Datei zusätzlich zum HTTPS-Port:
```yaml
    ports:
      - target: 8443
        published: 443
      - target: 8080
        published: 80
```

> [!IMPORTANT]
> Verwenden Sie "redirect" nicht hinter einem Reverse-Proxy, der die Verschlüsselung übernimmt. Der Proxy gibt alle Anfragen über HTTP weiter, sodass sie immer wieder auf den Proxy umgeleitet würden. Konfigurieren Sie die Umleitung stattdessen im Proxy.

Die Umleitung ist dauerhaft (Statuscode 308). Browser merken sie sich möglicherweise, und verwenden auch dann weiterhin HTTPS, wenn Sie die Einstellung wieder geändert haben.

### allow_http

Dieses Feld ist seit Version 2.4.0 veraltet. Es funktioniert weiterhin, aber der Server protokolliert eine Warnung. Ersetzen Sie es durch [http_mode](#http_mode):
- Aus `allow_http = true` wird `http_mode = "serve"`.
- Aus `allow_http = false` wird `http_mode = "off"`, oder Sie entfernen es.

Beide Felder zu setzen ist ein Fehler. Serverversionen vor 2.4.0 kennen nur `allow_http`.

### hsts_max_age_secs

Wenn Sie dieses optionale Feld setzen, fügt der Server seinen Antworten über HTTPS den Header [Strict-Transport-Security](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Strict-Transport-Security) (HSTS) hinzu. Er weist Browser an, für Ihre Domain während der angegebenen Anzahl von Sekunden ausschließlich HTTPS zu verwenden. Dies verhindert, dass ein Angreifer Ihre Benutzer auf eine unverschlüsselte Verbindung lockt. Das Feld ist ab Version 2.4.0 verfügbar.

> [!IMPORTANT]
> Bis die Zeit abgelaufen ist, weigern sich Browser, Ihre Domain über HTTP oder mit einem ungültigen Zertifikat zu öffnen, und zwar auf jedem Port. Benutzer können die Warnung nicht überspringen. Beginnen Sie mit einem kleinen Wert wie 300, und erhöhen Sie ihn erst, wenn alles zuverlässig funktioniert.

Das Feld zu entfernen hat keine Auswirkung auf Browser, die den Header bereits erhalten haben. Damit sie ihn vergessen, setzen Sie den Wert auf 0. Dies wirkt mit ihrem nächsten Besuch über HTTPS.

Das Feld setzt voraus, dass der Server selbst HTTPS anbietet. Falls ein Reverse-Proxy die Verschlüsselung übernimmt, muss dieser den Header senden.

### secret_key_path

Der Wert von `secret_key_path` muss auf eine Datei verweisen, die für den BOMnipotent-Server erreichbar ist. Ein gängiger Wert ist:
```toml
secret_key_path = "/etc/ssl/private/<Ihre-Domain>_private_key.key"
```

> Wenn Ihr BOMnipotent-Server in einem Docker Container ausgeführt wird, möchten Sie vermutlich das Containerverzeichnis `/etc/ssl` an das gleichnamige Verzeichnis auf dem Host binden.
>
> Der offizielle Container läuft nicht als root, weshalb Sie ihm zusätzlich [Lesezugriff]({{% relref "/server/setup/starting/010_docker-compose#dateiberechtigungen" %}}) auf Ihren geheimen Schlüssel gewähren müssen.

Die Datei muss ein [ASCII-geschützter](https://openpgp.dev/book/armor.html) geheimer Schlüssel im [PEM-Format](https://de.wikipedia.org/wiki/Privacy_Enhanced_Mail) sein. Glücklicherweise ist dies das Format, in dem TLS Zertifikate üblicherweise ausgestellt werden.

Der Inhalt der Datei könnte beispielsweise so aussehen:
``` {wrap="false" title="geheimer Schlüssel"}
-----BEGIN PRIVATE KEY-----
MC4CAQAwBQYDK2VwBCIEIHru40FLuqgasPSWDuZhc5b2EhCGGcVC+j3DuAqiw0/m
-----END PRIVATE KEY-----
```

> Dies ist der geheime Schlüssel aus einem Zertifikat, das für die BOMnipotent Integrationstests generiert wurde.

### certificate_chain_path

Ebenso muss der `certificate_chain_path` auf eine Datei verweisen, die durch BOMnipotent Server gelesen werden kann. Ein typischer Speicherort ist:
```toml
certificate_chain_path = "/etc/ssl/certs/<Ihre-Domain>-fullchain.crt"
```

Die Kette muss alle Zertifikate in der Vertrauenskette zusammengefügt enthalten, **beginnend** mit dem Zertifikat für **Ihren Server** und **endend** mit der **Stammzertifizierungsstelle**.

Der Inhalt der vollständigen Zertifikatskette für den Integrationstest sieht folgendermaßen aus:
``` {wrap="false" title="Zertifikatskette"}
-----BEGIN CERTIFICATE-----
MIIB8jCCAaSgAwIBAgIBAjAFBgMrZXAwPTELMAkGA1UEBhMCREUxHDAaBgNVBAoT
E0JPTW5pcG90ZW50IFRlc3QgQ0ExEDAOBgNVBAMTB1Rlc3QgQ0EwHhcNMjUwMzA1
MTMxNzEwWhcNMjUwNDI0MTMxNzEwWjBFMQswCQYDVQQGEwJERTEgMB4GA1UEChMX
Qk9Nbmlwb3RlbnQgVGVzdCBTZXJ2ZXIxFDASBgNVBAMTC1Rlc3QgU2VydmVyMCow
BQYDK2VwAyEAMzw8ZVgiuP3bSwh+xcBXu62ORwakr/D+s0XQks1BTFOjgcAwgb0w
DAYDVR0TAQH/BAIwADBIBgNVHREEQTA/gglsb2NhbGhvc3SCCTEyNy4wLjAuMYIT
c3Vic2NyaXB0aW9uX3NlcnZlcoISYm9tbmlwb3RlbnRfc2VydmVyMBMGA1UdJQQM
MAoGCCsGAQUFBwMBMA4GA1UdDwEB/wQEAwIGwDAdBgNVHQ4EFgQUC/RAGubXMfx1
omYTXChtqneWDLcwHwYDVR0jBBgwFoAUStstIFLzDjBSHYSsSr9hSgRVZT4wBQYD
K2VwA0EAXN/6PpJQ0guaJq67kdKvPhgjWVdfxxeCAap8i24R39s7XxNz5x5lPyxA
DQG63NS/OED43+GfpkUguoKxfZLBBA==
-----END CERTIFICATE-----
-----BEGIN CERTIFICATE-----
MIIBazCCAR2gAwIBAgIBATAFBgMrZXAwPTELMAkGA1UEBhMCREUxHDAaBgNVBAoT
E0JPTW5pcG90ZW50IFRlc3QgQ0ExEDAOBgNVBAMTB1Rlc3QgQ0EwHhcNMjUwMzA1
MTMxNzEwWhcNMjUwNjEzMTMxNzEwWjA9MQswCQYDVQQGEwJERTEcMBoGA1UEChMT
Qk9Nbmlwb3RlbnQgVGVzdCBDQTEQMA4GA1UEAxMHVGVzdCBDQTAqMAUGAytlcAMh
AIoFFlU/ADa77huqAb5aBY9stDwzzDd/Tdocb9RZDBG2o0IwQDAPBgNVHRMBAf8E
BTADAQH/MA4GA1UdDwEB/wQEAwIBBjAdBgNVHQ4EFgQUStstIFLzDjBSHYSsSr9h
SgRVZT4wBQYDK2VwA0EARYL+v9oDGjaSW5MhjjpQUFXnAVMFayaKFfsfbbkmTkv4
+4SRWFb4F/UULlbbvlskSgt8jAaaTSk7tu/iX67YDw==
-----END CERTIFICATE-----
```

Das erste Zertifikat (`MIIB8j...`) authentifiziert den Server, das zweite (`MIIBaz...`) ist das der Stammzertifizierungsstelle.

> Eine Zwischenzertifizierungsstelle gibt es hier nicht, da sie für die Tests nicht benötigt wird. In Ihrer Produktivumgebung mit echten Zertifikaten müssen Sie höchstwahrscheinlich ein Zwischenzertifikat in der Mitte einfügen.

### Erneuern der Zertifikatsdateien

Zertifikate laufen ab, und müssen daher regelmäßig ersetzt werden. Ab Version 2.4.0 bemerkt BOMnipotent Server, wenn sich der Inhalt der beiden Dateien ändert, und verwendet das neue Zertifikat nach wenigen Sekunden. Bestehende Verbindungen werden nicht unterbrochen. Ältere Versionen müssen neu gestartet werden.

Falls die neuen Dateien nicht lesbar oder ungültig sind, oder nicht zueinander passen, protokolliert der Server einen Fehler und verwendet weiterhin das bisherige Zertifikat. Um benachrichtigt zu werden, bevor ein Zertifikat abläuft, können Sie die [Metrik]({{% relref "/server/configuration/optional/070_monitoring#metriken" %}}) `tls_certificate_expiry_timestamp_seconds` überwachen.

> Falls Ihr Server in einem Docker-Container läuft, binden Sie die **Verzeichnisse** ein, in denen die Dateien liegen, statt der Dateien selbst. Andernfalls sieht der Container die neuen Dateien möglicherweise nicht.

## Automatische Zertifikate

Ab Version 2.4.0 kann BOMnipotent Server sein TLS-Zertifikat ohne weitere Werkzeuge von einer Zertifizierungsstelle beziehen und rechtzeitig erneuern. Er verwendet dazu das Protokoll [ACME](https://datatracker.ietf.org/doc/html/rfc8555), das von [Let's Encrypt](https://letsencrypt.org/) und einigen anderen Zertifizierungsstellen unterstützt wird.

Ein leerer Abschnitt genügt, um ein Zertifikat von Let's Encrypt für Ihre konfigurierte [Domain]({{% relref "/server/configuration/required/020_domain" %}}) zu erhalten:
```toml
[tls.acme]
```
Dieser Abschnitt ersetzt `certificate_chain_path` und `secret_key_path`. Beides zu kombinieren ist ein Fehler.

> [!IMPORTANT]
> Indem Sie diesen Abschnitt konfigurieren, stimmen Sie den Nutzungsbedingungen der Zertifizierungsstelle zu. Die von Let's Encrypt finden Sie [auf deren Website](https://letsencrypt.org/repository/).

### Voraussetzungen

- Die Zertifizierungsstelle muss Ihren Server vom Internet aus unter seiner Domain erreichen können: standardmäßig auf Port 443, oder auf Port 80 für die [Challenge](#challenge) "http-01".
- Ihr Server muss die Zertifizierungsstelle über HTTPS erreichen können.
- Die Domain muss ein Hostname sein. IP-Adressen und Wildcards werden nicht unterstützt.

Falls ein Reverse-Proxy die Verschlüsselung übernimmt, muss auch dieser das Zertifikat besitzen. Verwenden Sie den Abschnitt in diesem Fall nicht.

### Optionen

Alle Felder sind optional:
```toml
[tls.acme]
contact = "mailto:admin@example.com"
staging = false # Standard ist false
challenge = "tls-alpn-01" # Dies ist der Standard, die Alternative ist "http-01"
additional_domains = ["www.example.com"] # Standard ist eine leere Liste
directory = "https://acme.example.com/directory" # Standard ist Let's Encrypt
external_account = { key_id = "your-key-id", hmac_key = "${ACME_HMAC_KEY}" }
trusted_root = "/etc/bomnipotent_server/configs/ca_root.pem"
```

#### contact

Eine E-Mail-Adresse, unter der die Zertifizierungsstelle Sie erreichen kann, beginnend mit `mailto:`. Manche Zertifizierungsstellen verlangen sie.

Falls Sie auch [SMTP]({{% relref "/server/configuration/required/040_smtp" %}}) konfiguriert haben, sendet BOMnipotent Server eine E-Mail an diese Adresse, wenn er kein Zertifikat erhält. Kurze Störungen, zum Beispiel weil die Zertifizierungsstelle vorübergehend nicht erreichbar ist, werden nicht gemeldet. Solange das Problem besteht, erhalten Sie etwa eine E-Mail pro Tag.

#### staging

Let's Encrypt [begrenzt](https://letsencrypt.org/de/docs/rate-limits/), wie viele Zertifikate Sie erhalten können, und wie viele Versuche fehlschlagen dürfen. Um Ihr Setup auszuprobieren, setzen Sie dieses Feld auf true. Der Server verwendet dann die [Staging-Umgebung](https://letsencrypt.org/de/docs/staging-environment/), die deutlich höhere Limits hat, deren Zertifikaten Browser aber nicht vertrauen. Sobald dies funktioniert, entfernen Sie das Feld und starten den Server neu.

#### challenge

Dies legt fest, wie die Zertifizierungsstelle [prüft](https://letsencrypt.org/de/docs/challenge-types/), dass die Domain zu Ihrem Server gehört:
- "tls-alpn-01": Die Zertifizierungsstelle verbindet sich mit Port 443, der zum HTTPS-Port von BOMnipotent Server führen muss. Kein anderer Dienst darf die TLS-Verbindung auf dem Weg dorthin beenden.
- "http-01": Die Zertifizierungsstelle verbindet sich mit Port 80, der zum HTTP-Port von BOMnipotent Server führen muss. Dies setzt voraus, dass [http_mode](#http_mode) "redirect" oder "serve" ist.

#### additional_domains

Weitere Hostnamen, für die das Zertifikat gültig sein soll. Die Zertifizierungsstelle prüft jeden davon, daher müssen alle zu Ihrem Server führen.

#### directory

Die Adresse des ACME-Verzeichnisses Ihrer Zertifizierungsstelle, falls Sie nicht Let's Encrypt verwenden möchten. Sie muss mit `https://` beginnen, und kann nicht mit `staging` kombiniert werden.

#### external_account

Manche Zertifizierungsstellen verlangen, dass Sie zuerst ein Konto bei ihnen anlegen. Sie erhalten dann eine Schlüssel-ID und einen HMAC-Schlüssel, der als base64url kodiert ist. Letzterer ist ein Geheimnis, daher sollten Sie an dieser Stelle auf eine [Umgebungsvariable]({{% relref "/server/configuration/010_config-file#umgebungsvariablen" %}}) verweisen.

#### trusted_root

Nur für eine interne Zertifizierungsstelle nötig, deren ACME-Server ein Zertifikat verwendet, dem Ihr Betriebssystem nicht vertraut. Das Feld enthält den Pfad zu einer PEM-Datei mit genau einem Stammzertifikat.

### Was Sie erwartet

Der Server bestellt das erste Zertifikat, sobald er gestartet und die Datenbank bereit ist. Dies dauert üblicherweise einige Sekunden, in denen HTTPS-Verbindungen fehlschlagen. Das Protokoll verrät Ihnen, wann es so weit ist:
``` {wrap="false" title="output"}
[INFO] Now using the ACME certificate for bomnipotent.example.com, valid until 2027-04-01T09:30:00Z.
```

Der Server erneuert das Zertifikat, wenn die Zertifizierungsstelle es vorschlägt, oder andernfalls nach zwei Dritteln seiner Laufzeit. Dabei werden keine Verbindungen unterbrochen.

Falls eine Bestellung fehlschlägt, protokolliert der Server den Grund und den Zeitpunkt des nächsten Versuchs. Um die Limits der Zertifizierungsstelle einzuhalten, wartet er nach der ersten fehlgeschlagenen Prüfung Ihrer Domain 20 Minuten, und nach weiteren länger. Ohne gültiges Zertifikat ist es höchstens eine Stunde. Ein Neustart des Servers verkürzt diese Zeit nicht.

> Ein Health-Check über HTTPS ist erst erfolgreich, wenn es ein Zertifikat gibt. Falls [http_mode](#http_mode) "redirect" oder "serve" ist, können Sie stattdessen `http://127.0.0.1:8080/health` prüfen.

Das Zertifikat, sein geheimer Schlüssel und das ACME-Konto werden in der Datenbank gespeichert, und überstehen somit einen Neustart. Verwenden Sie einen [Hauptschlüssel]({{% relref "/server/configuration/optional/080_master-key" %}}), um die Geheimnisse darunter zu verschlüsseln. Der Server protokolliert eine Warnung, falls es keinen gibt.
