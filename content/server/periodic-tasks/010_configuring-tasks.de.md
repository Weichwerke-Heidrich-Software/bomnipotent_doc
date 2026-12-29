+++
title = "Aufgaben konfigurieren"
slug = "configuring-tasks"
weight = 10
description = "Anleitung: Zyklische Aufgaben des BOMnipotent Server in der Config.toml konfigurieren — Perioden, Aktivierung und Hot-Reloading erklärt."
+++

Angefangen mit Version 1.4.0 von BOMnipotent Server können die Parameter von zyklischen Aufgaben in der [Config.toml]({{% relref "/server/configuration/010_config-file" %}}) Datei konfiguriert werden. Diese werden in den `[[tasks]]` Abschnitten spezifiziert:

```toml
# ... anderer Inhalt
[[tasks]]
name = "<name>"
period = "<period>"
scheduled = true # Optional, true ist der Standard.
# Möglicherweise mehr Parameter

[[tasks]]
name = "<other name>"
```

> [!INFO]
> Die doppelten Klammern um `tasks` markieren den Abschnitt als Eintrag in einer Liste. Deswegen darf er mehrfach vorkommen.

Der einzige Parameter, der immer benötigt wird, ist `name`. Er muss einen Namen enthalten, den BOMnipotent kennt. Die Namen aller bekannten Aufgaben sind in dieser Dokumentation aufgelistet. Diese Liste kann von Version zu Version wachsen.

Der `period` Parameter kontrolliert, wie viel Zeit zwischen zwei Ausführungen einer Aufgabe vergeht.

> Streng genommen spezifiziert er nur die minimale Zeit zwischen zwei Ausführungen, da alle zyklischen Aufgaben im selben Thread ausgeführt werden und sich somit gegenseitig verzögern können.

Die Zeitspanne kann im (englischen) menschenlesbaren Format spezifiziert werden, beispielsweise `2 days` oder `3h`. Falls sie nicht angegeben wird, fällt sie auf den Wert `1 day` zurück, und die Aufgabe wird etwa alle 24 Stunden ausgeführt.

> BOMnipotent hält Sie nicht davon ab, eine albern kurze Zeitspanne wie `1 ms` festzulegen. Allerdings sind die Aufgaben mit Zeitspannen von Stunden im Kopf entwickelt worden, nicht Millisekunden. Es wird nicht garantiert, dass Aufgaben genau dann ausgeführt werden, wenn sie fällig sind. Zeitspannen unterhalb einer Stunden verbrauchen vermutlich nur unnötig Energie und fluten die Logs.

Manche zyklischen Aufgaben sind standardmäßig [geplant]({{% relref "/server/periodic-tasks/scheduled" %}}), andere [nicht]({{% relref "/server/periodic-tasks/unscheduled" %}}). Ob sie in den Zeitplan eingereiht werden kann über den `scheduled` Parameter ausgesteuert werden. Falls irgendwelche Parameter für eine Aufgabe angegeben werden, wird für `scheduled` der Wert `true` angenommen: Alleine schon den `name` Parameter anzugeben reicht aus, um eine standardmäßig ungeplante Aufgabe einzuplanen. Auf der anderen Seite muss `scheduled` explizit auf `false` gesetzt werden, um eine standardmäßig geplante Aufgabe von der Planung auszuschließen.

[Standardmäßig geplante]({{% relref "/server/periodic-tasks/scheduled" %}}) Aufgaben laufen mit Standard-Parametern. Falls Sie explizite Parameter in der Config.toml angeben, werden die Standard-Parameter damit überschrieben.

Ab Version 2.3.0 speichert der Server in seiner Datenbank, wann eine Aufgabe zuletzt erfolgreich ausgeführt wurde. Nach einem Neustart wird eine geplante Aufgabe daher nur ausgeführt, wenn ihre Zeitspanne seitdem verstrichen ist, oder wenn ihre letzte Ausführung fehlgeschlagen ist. Wurde die Aufgabe noch nie ausgeführt, geschieht dies, sobald die Datenbank bereit ist. Vor Version 2.3.0 werden alle geplanten Aufgaben nach jedem Start ausgeführt.

[Mehrere Instanzen]({{% relref "/server/setup/040_multiple-instances" %}}) mit derselben Datenbank teilen sich diese Zeiten, sodass eine Aufgabe insgesamt einmal pro Zeitspanne ausgeführt wird.

Zyklische Aufgaben unterstützen das Hot Reloading der Konfiguration. Wenn Sie die Config.toml Datei anpassen, während der Server läuft, werden die Aufgaben entsprechend der neuen Parameter umgeplant. Falls eine vorher nicht geplante Aufgabe als geplant markiert wird, wird sie direkt ausgeführt, nachdem die Konfiguration geladen ist, außer sie wurde innerhalb ihrer Zeitspanne bereits ausgeführt. Dies gilt auch, falls die Zeitspanne einer Aufgabe so gekürzt wird, dass ihr nächster Ausführungszeitpunkt in der Vergangenheit liegt.
