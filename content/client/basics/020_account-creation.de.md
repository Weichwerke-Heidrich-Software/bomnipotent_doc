+++
title = "Benutzerkonto Erstellen"
slug = "account-creation"
weight = 20
description = "Anleitung zur Erstellung eines neuen Benutzerkontos bei BOMnipotent, einschließlich der Nutzung von Schlüsselpaaren und der Verwaltung gespeicherter Schlüssel."
+++

Die meisten Interaktion mit BOMnipotent benötigen eine Berechtigung. Die einzige Ausnahme ist der Zugriff auf Daten, welche als {{< tlp-white >}} / {{< tlp-clear >}} klassifiziert wurden.

Berechtigungen sind an Benutzerkonten gebunden. Weitere Informationen, wie Berechtigungen vergeben werden, befinden sich im Abschnitt über [Zugriffsverwaltung]({{% relref "/client/manager/access-management" %}}).

## Erstellung eine neuen Benutzerkontos

Ein neues Benutzerkonto erstellen Sie per

{{< example "user_request" >}}

Wenn Sie dies zum ersten Mal rufen, wird es ein neues [Schlüsselpaar](https://de.wikipedia.org/wiki/Asymmetrisches_Kryptosystem) generieren, welches dem [OpenPGP]({{% relref "/integration/060_open-pgp" %}}) Standard folgt. Ein Schlüsselpaar besteht aus einem öffentlichen und einem geheimen Schlüssel. Beide werden lokal in Ihrem Nutzerordner gespeichert.

> Der geheime Schlüssel wird auch häufig "privater Schlüssel" genannt. Der Autor glaubt aber, dass "geheimer Schlüssel" eine treffendere Beschreibung ist, und außerdem, vor allem im Englischen, die Chance auf Verwechslung mit dem öffentlichen Schlüssel verringert.

Der öffentliche Schlüssel kann, im Prinzip, mit jeder beliebigen Person geteilt werden. Der "user request" Befehl schickt ihn an den BOMnipotent server. Der geheime Schlüssel hingegen sollte wie ein Passwort behandelt werden!

Alle nun folgenden Aufrufe vom BOMnipotent Client werden das existierende Schlüsselpaar wiederverwenden.

Die meisten Instanzen von BOMnipotent Server werden fordern, dass Sie bestätigen, dass Sie Zugriff auf die angegebene Email Adresse haben. Dafür senden diese Ihnen einen Verifizierungslink, welcher nach einer Weile abläuft.

Falls Sie das Zeitfenster verpasst haben oder etwas anderes schiefgegangen ist, schicken Sie einfach die gleiche Anfrage noch einmal an den Server. Dieser generiert dann eine neue Verifizierungsmail für Sie:

{{< example "user_request_resend" >}}

Nachdem Ihre Anfrage gestellt und Ihre Email verifiziert ist, müssen Sie darauf warten, dass ein Nutzermanager Sie bestätigt. Sobald das geschehen ist können Sie [authentifizierte Anfragen]({{% relref "/client/basics/030_authenticating" %}}) stellen.

> Falls Sie dieser Nutzermanager sind und herausfinden wollen, wie Sie Nutzer bestätigen können, konsultieren Sie den Abschnitt über [Nutzerverwaltung]({{% relref "/client/manager/access-management/030_user-management" %}}).

Anfragen für einen Nutzernamen, der noch nicht existiert, benötigen keine Signatur. Ab Version 2.1.0 wird eine Anfrage für einen Nutzernamen, der bereits Schlüssel hat, jedoch nur akzeptiert, wenn sie mit einem gültigen Schlüssel desselben Nutzers signiert ist. Auf diese Weise [erneuern Sie Ihren Schlüssel]({{% relref "/client/basics/080_account-management#schlüssel-erneuern" %}}), bevor er abläuft. Falls Sie den Zugriff auf alle Schlüssel Ihres Nutzers verloren haben, lesen Sie den Abschnitt [Abgelaufene oder verlorene Schlüssel]({{% relref "/client/basics/080_account-management#abgelaufene-oder-verlorene-schlüssel" %}}).

## Gespeicherte Schlüssel nutzen

Falls Sie ein Schlüsselpaar im üblichen Nutzerordner (welcher auf Ihre Platform ankommt) gespeichert haben, wird BOMnipotent Client ihn automatisch lesen und nutzen.

Falls Sie stattdessen gerne einen existierenden Schlüssel wiederverwenden wollen, der an einem anderen Ord gespeichert ist, dann können Sie den Pfad als positionales Argument angeben:

{{< example "user_request_stored_key" >}}


> Damit dies funktioniert muss der Schlüssel dem [OpenPGP]({{% relref "/integration/060_open-pgp" %}}) folgen und im [PEM](https://en.wikipedia.org/wiki/Privacy-Enhanced_Mail) Format gespeichert sein.

Falls Sie hier aus Versehen den Pfad zu ihrem *geheimen* Schlüssel angeben wirft BOMnipotent Client eine Fehlermeldung anstatt ihn zum Server zu schicken.

## Schlüssel an beliebiger Stelle speichern

Falls das optionale positionelle Argument stattdessen ein valider aber nicht existierender Pfad für eine Datei ist, werden neu generierte Schlüssel dort gespeichert:

{{< example "user_request_store_custom" "1.1.0" >}}

Dies ist besonders praktisch falls sie einen [Roboternutzer]({{% relref "/client/manager/access-management/050_robot-users" %}}) anlegen, da Sie typischerweise die generierten Schlüssel im Anschluss in eine CI/CD Pipeline exportieren wollen.
