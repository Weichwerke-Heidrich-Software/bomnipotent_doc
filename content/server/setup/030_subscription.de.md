+++
title = "Aktivieren Ihres Abonnements"
slug = "subscription"
weight = 30
description = "Erfahren Sie, wie Sie Ihren Abonnementschlüssel erhalten, aktivieren und den Status überprüfen."
+++

Die meisten Aktionen, die Daten zu Ihrer BOMnipotent-Datenbank hinzufügen, erfordern ein aktives Abonnement, während das Lesen und Entfernen von Daten dies nicht erfordert. Diese Richtlinie stellt sicher, dass Ihre Benutzer den Zugriff auf die vorhandenen Daten nicht verlieren, falls Sie eines Tages die Zahlung für das Produkt einstellen sollten.

Gewerbliche Einrichtungen wie Unternehmen können ein Abonnement auf [bomnipotent.de](https://www.bomnipotent.de/de/pricing) erwerben. Wenn Sie eine nicht-gewerbliche Einrichtung sind, können Sie BOMnipotent kostenlos nutzen. Sie können den Zugriff anfordern, indem Sie eine E-Mail an [info@wwh-soft.com](mailto:info@wwh-soft.com) senden.

Kurz nachdem Sie ein Abonnement erworben haben, erhalten Sie eine E-Mail mit Ihrem Abonnementschlüssel.

Abonnements können nur von einem Benutzer mit der Rolle `admin` verwaltet werden. [Erstellen Sie eines]({{% relref "/server/setup/020_admin" %}}), falls Sie dies noch nicht getan haben.

Als dieser Benutzer angemeldet, rufen Sie:

{{< example subscription_activate >}}

Der Server speichert den Schlüssel in seiner Datenbank, sodass er auch nach Neustarts und Updates aktiviert bleibt. Bei einem Update von einer Version vor 2.3.0 müssen Sie den Schlüssel einmalig erneut aktivieren. Um ihn in der Datenbank zu verschlüsseln, setzen Sie einen [Hauptschlüssel]({{% relref "/server/configuration/optional/080_master-key" %}}).

Um den aktuellen Status Ihres Abonnements zu überprüfen, führen Sie Folgendes aus:

{{< example subscription_status >}}
