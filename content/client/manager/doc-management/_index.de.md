+++
title = "Dokumentenverwaltung"
weight = 20
description = "Verwalten Sie Lieferkettensicherheitsdokumente wie BOMs und CSAF-Dokumente effizient mit BOMnipotent. Automatisierte Schwachstellenprüfung inklusive."
+++

BOMnipotent unterstützt zwei Arten von Lieferkettensicherheitsdokumenten: Stücklisten (BOMs) und Common Security Advisory Framework (CSAF)-Dokumente. Darüber hinaus kann es Informationen zu Schwachstellen in Zusammenhang mit einer BOM bereitstellen.

Eine typische Herangehensweise an das Dokumentenmanagement sieht folgendermaßen aus:
1. Eine neue Produktversion wird zusammen mit der zugehörigen BOM veröffentlicht. Die BOM kann beispielsweise mit [syft]({{% relref "/integration/020_syft" %}}) erstellt werden. Dieses Dokument wird auf den Server [hochgeladen]({{% relref "/client/manager/doc-management/010_boms" %}}) hochgeladen. Im Gegensatz zu anderen Dokumenten sollten BOMs als statische Daten behandelt werden. Das Ändern oder Löschen von Stücklisten ist möglich, aber selten.
1. Ein automatisiertes Tool oder Skript lädt die BOMs regelmäßig herunter und prüft sie auf Schwachstellen. Dies kann beispielsweise mit [grype]({{% relref "/integration/030_grype" %}}) erfolgen. Die Ergebnisse werden auf dem Server [aktualisiert]({{% relref "/client/manager/doc-management/020_vulnerabilities" %}}).
1. Ein weiteres Tool oder Skript [prüft]({{% relref "/client/manager/doc-management/020_vulnerabilities" %}}) den BOMnipotent-Server regelmäßig auf neue Schwachstellen und schlägt Alarm, falls eine gefunden wird. Menschliches Denken ist gefragt!
1. Der Mitarbeitende analysiert die Schwachstelle gründlich und ermittelt, ob und wie Ihre Kunden reagieren müssen. Er erstellt ein CSAF-Dokument, beispielsweise mithilfe von [secvisogram](https://github.com/secvisogram/secvisogram). Das CSAF-Dokument wird auf den BOMnipotent-Server [hochgeladen]({{% relref "/client/manager/doc-management/030_csaf-docs" %}}).
1. Ihre Nutzer finden jetzt das neue CSAF-Dokument, wenn sie bei Ihrer Instanz des BOMnipotent-Servers [anfragen]({{% relref "/client/consumer/010_boms" %}}).

Hier sind ein paar beispielhafte Interaktionen zu sehen:
<script src="https://asciinema.org/a/733705.js" id="asciicast-733705" async="true"></script>
