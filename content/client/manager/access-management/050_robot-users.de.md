+++
title = "Roboternutzer"
slug = "robot-users"
weight = 50
description = "Erfahren Sie, wie Sie in BOMnipotent Roboternutzer für sichere Automatisierung, CI/CD-Integration und rollenbasierte Rechte erstellen und verwalten."
+++

Nicht alle Konten sind notwendigerweise mit einem menschlichen Nutzer assoziiert. BOMnipotent ist gebaut, um in Pipelines integriert zu werden. Um ein Konto zu erstellen, welches in Automatisierung genutzt werden soll, fügen Sie der Anfrage die 'robot' Option hinzu:

{{< example "user_request_robot" >}}

Dies markiert das Konto als Roboter, und verschickt **keine** Verifizierungsmail. Um ein solches Konto zu genehmigen, müssen Sie die 'robot' Option nutzen:

{{< example user_approve_robot >}}

> [!NOTE]
> Da Roboternutzer nicht verifiziert werden, und üblicherweise erhöhte Rechte haben, sollten Sie absolut sicher sein, dass dies das Konto ist, welches Sie genehmigen wollen.

Um die generierten Schlüssel nicht aus dem etwas versteckten Nutzerordner heraussuchen zu müssen, können Sie bei der Generierung einen Wunsch-Ablageort angeben:

{{< example "user_request_store_custom" "1.1.0" >}}

Nun benötigt der Roboter die Berechtigungen um BOMs hochzuladen, Sicherheitslücken zu aktualisieren, und CSAF Dokumente zu lesen aber nicht zu modifizieren. Beginnend mit Version 1.4.0 gibt es hierfür die praktische Rolle "robot", welche genau diese Berechtigungen enthält:

{{< example "add_robot_role" "1.4.0" >}}

Beachten Sie, dass diese Rolle Lesezugriff auf die CSAF Dokumente *aller* Produkte enthält:

{{< example "robot_role_permissions" "1.4.0" >}}

Sie können die Berechtigungen natürlich nach Belieben anpassen.

Nun können Sie die Zugangsdaten Ihres Roboters in Ihrer [CI/CD]({{% relref "/integration/040_ci-cd" %}}) Pipeline verwenden.

## Schlüssel von Roboternutzern erneuern

Wie jeder andere Schlüssel [läuft]({{% relref "/server/configuration/optional/040_user-expiration-period" %}}) auch der Schlüssel eines Roboternutzers ab. Er muss erneuert werden, **bevor** er abläuft. Andernfalls verliert die Pipeline ihren Zugriff, und der Roboter kann nur noch entfernt und neu beantragt werden, woraufhin ihm seine Rollen erneut zugewiesen werden müssen.

Zum Erneuern beantragen Sie einen neuen Schlüssel für denselben Roboter, während Sie mit dessen aktuellem, gültigen Schlüssel authentifiziert sind, und mit der 'robot' Option. Geben Sie einen Pfad an, an dem noch kein Schlüssel existiert, damit dort ein neues Schlüsselpaar generiert wird:

{{< example "user_request_renew_robot" "2.1.0" >}}

Nachdem ein Nutzermanager den neuen Schlüssel mit der 'robot' Option genehmigt hat, ersetzen Sie den geheimen Schlüssel in Ihrer Pipeline. Widerrufen Sie den alten Schlüssel danach **nicht**, denn das würde auch den neuen widerrufen. Die Details sind im Abschnitt über das [Erneuern von Schlüsseln]({{% relref "/client/basics/080_account-management#schlüssel-erneuern" %}}) beschrieben.
