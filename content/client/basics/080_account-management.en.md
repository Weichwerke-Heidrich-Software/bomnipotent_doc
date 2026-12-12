+++
title = "Account Management"
description = "Guide to renewing user keys before they expire, recovering from expired or lost keys, and revoking compromised keys with 'user revoke key'."
slug = "account-management"
weight = 80
+++

A user account in BOMnipotent consists of a username, and one or more [OpenPGP]({{% relref "/integration/060_open-pgp" %}}) keys. [Roles]({{% relref "/client/manager/access-management/040_role-assignment" %}}) belong to the username, and every approved key of that username gets all of its roles.

Each key [expires]({{% relref "/server/configuration/optional/040_user-expiration-period" %}}) after some time, by default after a little more than a year. To keep your access, you need to add a new key to your account **before** the old one expires.

## Renewing Keys

Starting with version 2.1.0, BOMnipotent Server only accepts a request for a username that already has keys if the request is signed by a key of that same username. That key has to be approved and not yet expired. It "vouches" for the new key. This makes sure that nobody else can add their key to your account and thus obtain your roles.

BOMnipotent Client automatically signs every request if a username and secret key are known, either via a [user session]({{% relref "/client/basics/040_user-session" %}}) or via the global "user" and "secret-key" options. Renewing a key thus works like this:

1. While still logged in with your old, valid key, request a new key for the **same** username. As positional argument, provide a path where no key exists yet. BOMnipotent Client then generates a new key pair and [stores it there]({{% relref "/client/basics/020_account-creation#storing-keys-at-custom-location" %}}):

{{< example "user_request_renew" "2.1.0" >}}

> [!WARNING]
> Always provide the positional argument when renewing. Without it, BOMnipotent Client reads the public key from the default location, which is most likely your *old* key. Alternatively, you can provide the path to a new public key that you [generated otherwise]({{% relref "/integration/060_open-pgp" %}}).

2. As with any user request, you will receive a verification email (unless you are a [robot user]({{% relref "/client/manager/access-management/050_robot-users" %}})). Click the link in it.

3. A user manager needs to [approve]({{% relref "/client/manager/access-management/030_user-management#approve-or-deny" %}}) the new key. At that moment the server checks again that your old key is still approved and not expired. So renew in good time, and do not let the old key expire before the new one is approved.

4. Once the new key is approved, switch your session to the new secret key:

{{< example "session_login_new_key" "2.1.0" >}}

5. Leave the old key alone. It simply expires on its own.

> [!WARNING] Do not revoke your old key after renewing!
> Revoking a key also revokes all keys it has vouched for (see [below](#revoking-keys)). If you revoke your old key after a successful renewal, your new key is revoked as well. Only revoke a key if it is actually compromised.

Only one key per username can be pending (requested or verified) at a time.

The new key must have the same user type as the key vouching for it: A human user cannot renew into a robot user or vice versa. The server answers such a request with "422 Unprocessable Entity".

## Expired or lost Keys

If you send a request for an existing username without a signature, or signed with a key that is expired, revoked, not approved, or belongs to a different user, the server rejects it with "409 Conflict":

```
The username 'user@example.com' is already taken. To add a key to this user, sign the request with a valid key of this user. Whoever has lost access to all keys of this user must ask a user manager to remove the user, and then request it again.
```

Expired and revoked keys can never vouch for a new key. If all your keys have expired, or you have lost access to all of them, you therefore cannot renew your account. Instead:

1. Ask a user manager to [remove your user]({{% relref "/client/manager/access-management/030_user-management#remove" %}}). This also deletes all your roles.
2. [Request your username again]({{% relref "/client/basics/020_account-creation" %}}), exactly like a new user.
3. After your new account has been approved, a user manager needs to [grant your roles]({{% relref "/client/manager/access-management/040_role-assignment" %}}) again.

## Revoking Keys

In an ideal world, the key associated with a user account is used until it expires. However, by some mishap, the secret key might get compromised. It then needs to be revoked.

To revoke a key, call the "user revoke key" command:

{{< example "user_revoke_key" "1.3.0" >}}

This sets the status of the key currently to "REVOKED". It can no longer be used.

{{< example "whoami_revoked_key" "1.3.0" >}}

Starting with version 2.1.0, revoking a key also revokes every key it has [vouched for](#renewing-keys), recursively. This applies both when you revoke your own key, and when a user manager sets its status to "REVOKED". The response then lists the additionally revoked fingerprints ("Also revoked the keys it had vouched for: ..."). A revoked key is considered compromised, so this prevents a thief from renewing to their own key in order to survive the revocation.

> [!WARNING]
> Consequently, do not revoke your old key after having renewed it, because this also revokes your new key. Let the old key expire instead.

The revoked key is kept in the database. This makes sure that it can not be used in a subsequent user request:

{{< example "user_request_revoked_key" "1.3.0" >}}

After having revoked a key, you should delete it from your file system. You can find its location in the session data:

{{< example "session_status_revoked_key" >}}
