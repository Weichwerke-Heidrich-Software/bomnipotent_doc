+++
title = "Nutzerverwaltung"
slug = "user-management"
weight = 30
description = "Erfahren Sie, wie Sie Benutzerkonten in BOMnipotent verwalten: Benutzer auflisten, genehmigen, ablehnen und löschen. Schritt-für-Schritt-Anleitungen inklusive."
+++

Der erste Schritt beim Anlegen eines neuen Benutzers ist die Beantragung eines neuen Kontos. Dieser Schritt wird [an anderer Stelle]({{% relref "/client/basics/020_account-creation" %}}) beschrieben, da er sowohl für Manager als auch für Konsumenten relevant ist.

Aus Sicht von BOMnipotent ist ein Benutzer verknüpft mit einer eindeutigen E-Mail-Adresse als Kennung, und einem öffentlichen Schlüssel zur Authentifizierung. Dies sind alle Daten, die bei der Erstellung eines neuen Benutzerkontos gesendet werden.

Nach der Beantragung eines neuen Kontos obliegt es einem Benutzermanager, die Anfrage zu genehmigen oder abzulehnen.

> Für die meisten Benutzerinteraktionen, einschließlich der Auflistung, benötigen Sie die Berechtigung {{<user-management-de>}}.

## Auflisten

Um alle Benutzer in Ihrer Datenbank aufzulisten, rufen Sie

{{< example user_list >}}

So können Sie die E-Mail-Adressen und die Status der Benutzer einsehen.

> Ein Benutzer ohne den Status "APPROVED" hat keine besonderen Berechtigungen, unabhängig von zugewiesenen Rollen.

Jedem Benutzer ist außerdem ein Ablaufdatum zugeordnet. Ab diesem Zeitpunkt wird der öffentliche Schlüssel ungültig und muss erneuert werden. Die Gültigkeitsdauer eines Schlüssels kann in der Serverkonfiguration [frei konfiguriert]({{% relref "/server/configuration/optional/040_user-expiration-period" %}}) werden.

Die Liste der Nutzer kann nach Nutzername oder Genehmigungsstatus gefiltert werden, oder danach, ob das Nutzerkonto abgelaufen ist:

{{< example user_filtered_list >}}

Das "true" Argument für den "expired" Filter ist optional:

{{< example user_list_expired >}}

## Genehmigen oder Ablehnen

Wenn Sie die Benutzeranfrage erwartet haben, können Sie sie genehmigen:

{{< example user_approve >}}

Falls der Nutzer noch nicht bestätigt hat, Zugriff auf die Email Adresse zu haben, dann lehnt der Server die Genehmigung ab. Falls Sie absolut sicher sind, dass Sie wissen was Sie tun, können Sie dieses Verhalten mit der 'allow-unverified' Option überschreiben (es gibt keine Kurzformen für Befehle die Sicherheitsmaßnahmen überschreiben):

{{< example user_approve_unverified >}}

### Schlüsselerneuerungen genehmigen

Ein Nutzername kann mehrere Schlüssel haben, und jeder genehmigte Schlüssel erhält alle Rollen dieses Nutzernamens. Wenn ein Nutzer [seinen Schlüssel erneuert]({{% relref "/client/basics/080_account-management#schlüssel-erneuern" %}}), erscheint der neue Schlüssel als weiterer ausstehender Schlüssel desselben Nutzernamens, und muss wie jede andere Anfrage genehmigt werden. Hat der Nutzername mehr als einen Schlüssel, können Sie den zu genehmigenden mit der 'key-fingerprint' Option auswählen.

Ab Version 2.1.0 akzeptiert der Server eine solche Anfrage nur, wenn sie mit einem genehmigten und nicht abgelaufenen Schlüssel desselben Nutzers signiert wurde. Dieser Schlüssel bürgt für den neuen. Wenn Sie den neuen Schlüssel genehmigen, prüft der Server erneut, ob der bürgende Schlüssel noch genehmigt, nicht abgelaufen und vom selben Nutzertyp (Mensch oder Roboter) ist. Ist der bürgende Schlüssel inzwischen abgelaufen oder wurde er widerrufen, schlägt die Genehmigung mit "409 Conflict" fehl. In diesem Fall muss der Nutzer den Schritten für [abgelaufene oder verlorene Schlüssel]({{% relref "/client/basics/080_account-management#abgelaufene-oder-verlorene-schlüssel" %}}) folgen.

Analog dazu können Sie diesem Benutzer stattdessen keinen Zugriff gewähren:

{{< example user_deny >}}

Im Gegensatz zum Genehmigen ist es dieser Aktion egal, welchen Status das Konto vor der Ablehnung hatte.

> Es ist möglich, einem bereits genehmigten Benutzer den Zugriff wieder zu verweigern, wodurch das Konto effektiv widerrufen wird.

Ein Nutzer, dessen vorherige Anfrage für einen Nutzeraccount abgelehnt wurde, kann keine weiteren Nutzeraccounts anfragen, es sei denn, die Anfrage ist eine Erneuerung, die mit einem anderen, noch gültigen Schlüssel desselben Nutzers signiert ist.

> Ab Version 2.1.0 widerruft das Setzen eines Schlüssels auf "REVOKED" rekursiv auch alle Schlüssel, für die er gebürgt hat. Siehe [Schlüssel widerrufen]({{% relref "/client/basics/080_account-management#schlüssel-widerrufen" %}}).

## Entfernen

Wenn Sie ein Benutzerkonto vollständig löschen möchten, rufen Sie

{{< example user_remove >}}

Dies löscht zusätzlich alle dem Benutzer zugewiesenen Rollen.

Dies ist auch der Weg für einen Nutzer, der den Zugriff auf all seine Schlüssel verloren hat, oder dessen Schlüssel alle abgelaufen sind: Da abgelaufene und widerrufene Schlüssel nicht für einen neuen Schlüssel bürgen können, kann er sein Konto nicht erneuern. Nachdem Sie den Nutzer entfernt haben, kann er seinen Nutzernamen wie ein neuer Nutzer erneut beantragen, und Sie müssen ihm nach der Genehmigung seine [Rollen]({{% relref "/client/manager/access-management/040_role-assignment" %}}) erneut zuweisen.

## Existenz

{{< exist-subcommand-de >}}

{{< example user_exist >}}
