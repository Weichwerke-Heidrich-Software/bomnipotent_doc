+++
title = "Benutzergültigkeitszeitraum"
slug = "user-expiration-period"
weight = 40
description = "Konfigurieren Sie den Ablaufzeitraum von Benutzerschlüsseln, sowie den Zeitraum, nach dem abgelaufene Nutzer aus der Datenbank gelöscht werden."
+++

Wenn eine Anfrage für ein neues [Benutzerkonto]({{% relref "/client/basics/020_account-creation" %}}) gestellt wird, wird ein öffentlicher Schlüssel in der Datenbank hinterlegt.

Dieser Schlüssel hat ein Ablaufdatum, nach dem er nicht mehr akzeptiert wird. Dieses können Sie sich anzeigen lassen:
{{< example user_list >}}

Standardmäßig ist der Schlüssel nach der Anforderung etwas mehr als ein Jahr lang gültig. Diese Zeit kann mit dem Parameter "expiration_period" konfiguriert werden, welche sich unter "[user]" befindet. Als Werte akzeptiert er einen Zeitraum im menschenlesbaren Format "\<Zahl\> \<Einheit\>", wobei "\<Einheit\>" die englische Zeitangabe "year", "month", "week", "day" oder deren Pluralvarianten sein kann.
{{< tabs >}}
{{% tab title="Default" %}}
```toml
[user]
expiration_period = "366 days"
```
{{% /tab %}}
{{% tab title="mehrere Jahre" %}}
```toml
[user]
expiration_period = "5 years"
```
{{% /tab %}}
{{% tab title="ein Monat" %}}
```toml
[user]
expiration_period = "1 month"
```
{{% /tab %}}
{{% tab title="drei Wochen" %}}
```toml
[user]
expiration_period = "3 weeks"
```
{{% /tab %}}
{{% tab title="fünf Tage" %}}
```toml
[user]
expiration_period = "5 days"
```
{{% /tab %}}
{{< /tabs >}}

> Falls Sie Ihre Benutzer wirklich hassen, können Sie auch "hours", "minutes", seconds", "ms", "us" oder "ns" als Einheit verwenden. BOMnipotent stellt nicht in Frage, wie realistisch Ihre Erwartungen sind.

Das Ändern dieser Konfiguration **hat keine** Auswirkungen auf die Ablaufdaten bestehender Benutzer! Es beeinflusst nur, wie viel Zeit neu angeforderten Benutzern eingeräumt wird.

Nutzer müssen ihre [Schlüssel erneuern]({{% relref "/client/basics/080_account-management#schlüssel-erneuern" %}}), bevor diese ablaufen. Ab Version 2.1.0 kann ein abgelaufener Schlüssel nicht mehr für einen neuen Schlüssel bürgen, sodass ein Nutzer, dessen Schlüssel alle abgelaufen sind, entfernt werden und den Zugang neu beantragen muss.

## Löschzeitraum

Um Ihre Datenbank sauber und Ihr System DSGVO-konform zu halten, werden Nutzer, die für mehr als 30 Tage abgelaufen sind, von der zyklischen Aufgabe ["remove_inactive_users"]({{% relref "/server/periodic-tasks/scheduled/020_remove-inactive-users" %}}) ganz aus der Datenbank entfernt.

Dieser Zeitraum lässt sich über den "removal_period" Parameter anpassen, welcher ebenfalls unter "[user]" zu finden ist:
```toml
[user]
removal_period = "5 days"
```
