+++
title = "User Expiration"
slug = "user-expiration-period"
weight = 40
description = "Learn how to configure the user expiration period as well as the period until expired users are removed from the database."
+++

When a request for a new [user account]({{% relref "/client/basics/020_account-creation" %}}) is made, it deposits a public key in the database.

This key has an expiration data, after which it is not accepted any more. This can be seen by calling:

{{< example user_list >}}

By default, the key is valid for a little over a year after it was requested. This time can be configured with the "expiration_period" parameter, which is located under "[user]". As values it accepts a time period in the human readable format "\<number\> \<unit\>", where "\<unit\>" can be any of "year", "month", "week", "day", or their plural variants.
{{< tabs >}}
{{% tab title="default time" %}}
```toml
[user]
expiration_period = "366 days"
```
{{% /tab %}}
{{% tab title="several years" %}}
```toml
[user]
expiration_period = "5 years"
```
{{% /tab %}}
{{% tab title="one month" %}}
```toml
[user]
expiration_period = "1 month"
```
{{% /tab %}}
{{% tab title="three weeks" %}}
```toml
[user]
expiration_period = "3 weeks"
```
{{% /tab %}}
{{% tab title="five days" %}}
```toml
[user]
expiration_period = "5 days"
```
{{% /tab %}}
{{< /tabs >}}

> If you really hate your users you could also use "hours", "minutes", seconds", "ms", "us" or "ns" as units. BOMnipotent does not question how realistic your expectations are.

Changing this configuration **does not** affect the expiration dates of existing users! It will only influence how much time is given to newly requested users.

Users need to [renew their keys]({{% relref "/client/basics/080_account-management#renewing-keys" %}}) before they expire. Starting with version 2.1.0, an expired key can no longer vouch for a new key, so a user whose keys have all expired has to be removed and request access anew.

## Removal Period

To keep your database clean and your system GDPR compliant, users that have been expired for more than 30 days are completely removed from the database by the periodic task ["remove_inactive_users"]({{% relref "/server/periodic-tasks/scheduled/020_remove-inactive-users" %}}).

This time period is configurable with the "removal_period" parameter, which is also found under "[user]":
```toml
[user]
removal_period = "5 days"
```
