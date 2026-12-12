+++
title = "Sicherheitslücken"
slug = "vulnerabilities"
weight = 30
description = "Anleitung zur Anzeige bekannter Sicherheitslücken eines Produkts mit Beispielausgabe und Erklärung der enthaltenen Informationen wie CVSS-Wert und TLP-Klassifizierung."
+++

## Auflisten

Um eine Liste bekannter, Ihnen zugänglicher Sicherheitslücken anzuzeigen, rufen Sie:

{{< example vuln_list >}}

Um mehr Details zu sehen, fügen Sie die "--full" Flag hinzu:

{{< example "vuln_list_full" "1.5.0" >}}

Die Ausgabe enthält eine ID für die Sicherheitslücke, eine Beschreibung sowie, und, falls verfügbar, einen  [CVSS Wert](https://www.first.org/cvss/) und/oder eine Schweregrad-Einstufung. Zudem enthält sie eine [TLP Klassifizierung](https://www.first.org/tlp/), welche sich von der des betroffenen Produkts ableitet, und idealerweise eine [CSAF Bewertung](https://www.csaf.io/) durch den Anbieter.

## Triage

Die Liste kann nach Name und/oder Version des betroffenen Produkts gefiltert werden:

{{< example vuln_filtered_list >}}

Auch ist es möglich, nur Sicherheitslücken anzuzeigen, welche mindestens einen gewissen Schweregrad haben:

{{< example "min_rating" "1.7.0" >}}

Statt einem Severity Rating kann hierbei auch ein CVSS Score angegeben werden:

{{< example "min_score" "1.7.0" >}}

> Falls für die Lücke sowohl Severity Rating als auch Score angegeben sind, entscheidet der Eingabetyp (Rating oder Score), welcher Wert für den Vergleich herangezogen wird. Falls nur eins von beidem vorliegt und es sich von dem Eingabetypen unterscheidet, wird vor dem Vergleich nach der [CVSS v4.0 Ratings Tabelle](https://nvd.nist.gov/vuln-metrics/cvss) ineinander umgerechnet.

Um nur diejenigen Sicherheitslücken anzuzeigen, welche noch nicht durch ein CSAF Advisory abgedeckt sind, rufen Sie:

{{< example vuln_list_unassessed >}}

Das Verhalten ist hier besonders: Falls es unbehandelte Sicherheitslücken gibt, gibt der Client einen Fehlercode zurück. Das dient dazu, die Integration mit Skripten zu erleichtern, welche regelmäßig auf neue Sicherheitslücken prüfen, wie es zum Beispiel im [Abschnitt über CI/CD]({{% relref "/integration/040_ci-cd" %}}) beschrieben ist.

Es ist auch möglich, lediglich die Sicherheitslücken aufzulisten, welche bereits mit einem Advisory verknüpft sind, allerdings legt der Client hier kein besonderes Verhalten an den Tag:

{{< example vuln_list_unassessed_false >}}

Das CSAF-Dokument ist ein entscheidender Bestandteil, da es Ihnen als Nutzer des Produkts mitteilt, wie Sie auf diese Sicherheitslücke in der Lieferkette reagieren sollten. Lesen Sie den [nächsten Abschnitt]({{% relref "/client/consumer/040_csaf-docs" %}}), um herauszufinden, wie Sie darauf zugreifen können.

## Existenz

{{< exist-subcommand-de >}}

{{< example vuln_exist >}}

## Analysieren

Das Ausführen des Befehls "vulnerability analyze" mit einem oder mehreren Dateipfaden zu gültigen CycloneDX Dateien stellt die (kombinierten) Sicherheitslücken dieser BOMs tabellarisch dar:

{{< example "vuln_analyze" "1.2.0" >}}
