+++
title = "Benutzerkonto Verwaltung"
description = "Anleitung zum Erneuern von Nutzer-Schlüsseln vor ihrem Ablauf, zum Vorgehen bei abgelaufenen oder verlorenen Schlüsseln und zum Widerruf kompromittierter Schlüssel."
slug = "account-management"
weight = 80
+++

Ein Benutzerkonto in BOMnipotent besteht aus einem Nutzernamen und einem oder mehreren [OpenPGP]({{% relref "/integration/060_open-pgp" %}}) Schlüsseln. [Rollen]({{% relref "/client/manager/access-management/040_role-assignment" %}}) gehören zum Nutzernamen, und jeder genehmigte Schlüssel dieses Nutzernamens erhält alle seine Rollen.

Jeder Schlüssel [läuft]({{% relref "/server/configuration/optional/040_user-expiration-period" %}}) nach einer gewissen Zeit ab, standardmäßig nach etwas mehr als einem Jahr. Um Ihren Zugriff zu behalten, müssen Sie Ihrem Konto einen neuen Schlüssel hinzufügen, **bevor** der alte abläuft.

## Schlüssel erneuern

Ab Version 2.1.0 akzeptiert BOMnipotent Server eine Anfrage für einen Nutzernamen, der bereits Schlüssel hat, nur dann, wenn sie mit einem Schlüssel desselben Nutzernamens signiert ist. Dieser Schlüssel muss genehmigt und darf nicht abgelaufen sein. Er "bürgt" für den neuen Schlüssel. So wird sichergestellt, dass niemand anderes seinen Schlüssel zu Ihrem Konto hinzufügen und damit Ihre Rollen erhalten kann.

BOMnipotent Client signiert automatisch jede Anfrage, sofern Nutzername und geheimer Schlüssel bekannt sind, entweder über eine [Nutzersession]({{% relref "/client/basics/040_user-session" %}}) oder über die globalen Optionen "user" und "secret-key". Das Erneuern eines Schlüssels funktioniert daher so:

1. Während Sie noch mit Ihrem alten, gültigen Schlüssel eingeloggt sind, beantragen Sie einen neuen Schlüssel für **denselben** Nutzernamen. Geben Sie als positionelles Argument einen Pfad an, an dem noch kein Schlüssel existiert. BOMnipotent Client generiert dann ein neues Schlüsselpaar und [speichert es dort]({{% relref "/client/basics/020_account-creation#schlüssel-an-beliebiger-stelle-speichern" %}}):

{{< example "user_request_renew" "2.1.0" >}}

> [!WARNING]
> Geben Sie beim Erneuern immer das positionelle Argument an. Ohne dieses liest BOMnipotent Client den öffentlichen Schlüssel vom Standardort, und das ist höchstwahrscheinlich Ihr *alter* Schlüssel. Alternativ können Sie den Pfad zu einem neuen öffentlichen Schlüssel angeben, den Sie [anderweitig erzeugt]({{% relref "/integration/060_open-pgp" %}}) haben.

2. Wie bei jeder Nutzeranfrage erhalten Sie eine Verifizierungsmail (außer Sie sind ein [Roboternutzer]({{% relref "/client/manager/access-management/050_robot-users" %}})). Klicken Sie auf den darin enthaltenen Link.

3. Ein Nutzermanager muss den neuen Schlüssel [genehmigen]({{% relref "/client/manager/access-management/030_user-management#genehmigen-oder-ablehnen" %}}). In diesem Moment prüft der Server erneut, ob Ihr alter Schlüssel noch genehmigt und nicht abgelaufen ist. Erneuern Sie daher rechtzeitig, und lassen Sie den alten Schlüssel nicht ablaufen, bevor der neue genehmigt ist.

4. Sobald der neue Schlüssel genehmigt ist, stellen Sie Ihre Session auf den neuen geheimen Schlüssel um:

{{< example "session_login_new_key" "2.1.0" >}}

5. Lassen Sie den alten Schlüssel in Ruhe. Er läuft von selbst ab.

> [!WARNING] Widerrufen Sie nach dem Erneuern nicht Ihren alten Schlüssel!
> Das Widerrufen eines Schlüssels widerruft auch alle Schlüssel, für die er gebürgt hat (siehe [unten](#schlüssel-widerrufen)). Wenn Sie Ihren alten Schlüssel nach einer erfolgreichen Erneuerung widerrufen, wird auch Ihr neuer Schlüssel widerrufen. Widerrufen Sie einen Schlüssel nur, wenn er tatsächlich kompromittiert ist.

Pro Nutzername kann immer nur ein Schlüssel gleichzeitig ausstehend (beantragt oder verifiziert) sein.

Der neue Schlüssel muss denselben Nutzertyp haben wie der Schlüssel, der für ihn bürgt: Ein menschlicher Nutzer kann nicht zu einem Roboternutzer erneuern, und umgekehrt. Der Server beantwortet eine solche Anfrage mit "422 Unprocessable Entity".

## Abgelaufene oder verlorene Schlüssel

Wenn Sie eine Anfrage für einen existierenden Nutzernamen ohne Signatur schicken, oder signiert mit einem Schlüssel, der abgelaufen, widerrufen, nicht genehmigt ist oder einem anderen Nutzer gehört, lehnt der Server sie mit "409 Conflict" ab:

```
The username 'user@example.com' is already taken. To add a key to this user, sign the request with a valid key of this user. Whoever has lost access to all keys of this user must ask a user manager to remove the user, and then request it again.
```

Abgelaufene und widerrufene Schlüssel können niemals für einen neuen Schlüssel bürgen. Wenn alle Ihre Schlüssel abgelaufen sind, oder Sie den Zugriff auf alle verloren haben, können Sie Ihr Konto daher nicht erneuern. Stattdessen:

1. Bitten Sie einen Nutzermanager, [Ihren Nutzer zu entfernen]({{% relref "/client/manager/access-management/030_user-management#entfernen" %}}). Dies löscht auch alle Ihre Rollen.
2. [Beantragen Sie Ihren Nutzernamen erneut]({{% relref "/client/basics/020_account-creation" %}}), genau wie ein neuer Nutzer.
3. Nachdem Ihr neues Konto genehmigt wurde, muss ein Nutzermanager Ihnen Ihre [Rollen]({{% relref "/client/manager/access-management/040_role-assignment" %}}) erneut zuweisen.

## Schlüssel widerrufen

In einer idealen Welt würde ein Schlüssel, der mit einem Nutzerkonto verknüpft ist, genutzt werden, bis er abläuft. Es kann jedoch durch ein Missgeschick passieren, dass der Schlüssel kompromittiert wird. In diesem Fall muss er widerrufen werden.

Um einen Schlüssel zu widerrufen, benutzen Sie den "user revoke key" Befehl:

{{< example "user_revoke_key" "1.3.0" >}}

Dies setzt den Status des aktuell genutzten Schlüssels auf "REVOKED". Er kann nicht weiter genutzt werden.

{{< example "whoami_revoked_key" "1.3.0" >}}

Ab Version 2.1.0 widerruft das Widerrufen eines Schlüssels auch rekursiv alle Schlüssel, für die er [gebürgt](#schlüssel-erneuern) hat. Das gilt sowohl, wenn Sie Ihren eigenen Schlüssel widerrufen, als auch, wenn ein Nutzermanager seinen Status auf "REVOKED" setzt. Die Antwort listet dann die zusätzlich widerrufenen Fingerabdrücke auf ("Also revoked the keys it had vouched for: ..."). Ein widerrufener Schlüssel gilt als kompromittiert. Dies verhindert also, dass ein Dieb auf seinen eigenen Schlüssel erneuert, um den Widerruf zu überstehen.

> [!WARNING]
> Widerrufen Sie folglich nicht Ihren alten Schlüssel, nachdem Sie ihn erneuert haben, denn dies widerruft auch Ihren neuen Schlüssel. Lassen Sie den alten Schlüssel stattdessen ablaufen.

Der widerrufene Schlüssel wird in der Datenbank behalten. Das stellt sicher, dass er nicht noch einmal in einer späteren Nutzeranfrage verwendet wird:

{{< example "user_request_revoked_key" "1.3.0" >}}

Nachdem Sie einen Schlüssel widerrufen haben, sollten Sie ihn von Ihrem Dateisystem löschen. Sie finden seinen Speicherort in den Session Daten:

{{< example "session_status_revoked_key" >}}
