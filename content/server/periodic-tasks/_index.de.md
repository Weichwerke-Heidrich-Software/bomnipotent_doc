+++
title = "Zyklische Aufgaben"
weight = 30
description = "Zyklische Aufgaben des BOMnipotent Servers: vorinstallierte, planbare Tasks (Update-Prüfung, Benutzerlöschung) und Konfiguration in Config.toml."
+++

BOMnipotent Server wird mit vordefinierten Aufgaben ausgeliefert, welche er nach einem Zeitplan ausführt. Beispielsweise [prüft]({{% relref "/server/periodic-tasks/scheduled/010_check-for-updates" %}}) er regelmäßig, ob Updates verfügbar sind.

Die Parameter von Aufgaben, inklusive ob und wie oft diese ausgeführt werden, können in der Config.toml Datei [konfiguriert]({{% relref "/server/periodic-tasks/010_configuring-tasks" %}}) werden.
