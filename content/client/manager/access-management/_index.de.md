+++
title = "Zugriffsverwaltung"
weight = 30
description = "Erfahren Sie, wie Sie in BOMnipotent die Zugriffsverwaltung mit rollenbasierter Zugriffskontrolle (RBAC) einrichten und Nutzerrollen zuweisen."
+++

Dokumente zur Lieferkettensicherheit sind das Was von BOMnipotent, Nutzer das Wer. Sofern Sie nicht ausdrücklich etwas anderes angeben, sind die gehosteten Dokumente nur für die Nutzerkonten sichtbar, welch von Ihnen Zugriff erhalten haben.

BOMnipotent verwendet rollenbasierte Zugriffskontrolle (RBAC): Nutzer haben Rollen, und Rollen haben [Berechtigungen]({{% relref "/client/manager/access-management/010_permissions" %}}). Nach der Einrichtung enthält BOMnipotent einige Standardrollen. Diese reichen für die Serververwaltung aus. Um jedoch Nutzeranfragen annehmen zu können, sollten Sie mindestens eine neue Rolle [erstellen]({{% relref "/client/manager/access-management/020_role-management" %}}).

Sobald dies erledigt ist, sieht ein typischer Workflow zur Einführung eines neuen Nutzers in Ihr BOMnipotent-System wie folgt aus:
1. Ein neuer Nutzer [erfragt Zugriff]({{% relref "/client/basics/020_account-creation" %}}) zu Ihrem Server. Dabei sendet der BOMnipotent-Client einen mit dem Konto verknüpften öffentlichen Schlüssel an Ihren Server, wo er gespeichert und als "REQUESTED" gekennzeichnet wird.
1. Sie [genehmigen]({{% relref "/client/manager/access-management/030_user-management" %}}) die Anfrage. Das neue Benutzerkonto wird nun als gültig akzeptiert, verfügt aber noch über keine Berechtigungen.
1. Sie [weisen]({{% relref "/client/manager/access-management/040_role-assignment" %}}) dem neuen Benutzerkonto eine oder mehrere Rollen zu.

Hier sind ein paar beispielhafte Interaktionen zu sehen:
<script src="https://asciinema.org/a/733706.js" id="asciicast-733706" async="true"></script>
