+++
title = "User Management"
slug = "user-management"
weight = 30
description = "Learn how to manage users in BOMnipotent, including creating, listing, approving, denying, and deleting user accounts."
+++

The first step when creating a new user is to request a new account. This step is described [elsewhere]({{% relref "/client/basics/020_account-creation" %}}), because it is relevant for managers and consumers alike.

From BOMnipotent's point of view, a user is associated with a unique email address or username, which is used as an identifier, and a public key, which is used for authentication. This is all the data sent during the creation of a new user account.

After a new account has been requested, it is up to a user manager to approve or deny the request.

> For most user interactions, including listing, you need the {{<user-management-en>}} permission.

## List

To list all users in your database, call

{{< example user_list >}}

You can see the email addresses or usernames of the users and their statuses. 

A user can hold several keys, each of which is listed in a row of its own. Starting with version 2.2.0, the last column shows the fingerprint of each key. You can pass it to the 'key-fingerprint' option of [approving, denying](#approve-or-deny) and [removing](#remove) to target a single key.

> A user that does not have the status APPROVED has no special permissions, no matter which roles they have.

An expiration date is also associated with each user, which is the point in time at which the public key is considered invalid and has to be renewed. The period for which a key is considered valid can [be freely configured]({{% relref "/server/configuration/optional/040_user-expiration-period" %}}) in the server config.

The list of users can be filtered by username, approval status, and whether or not they are expired:

{{< example user_filtered_list >}}

The `true` argument for the expired filter is optional:

{{< example user_list_expired >}}

## Approve or Deny

If you were expecting the user request, you can approve it via

{{< example user_approve >}}

If the user has not yet verified their email address, the server denies the approval. If you are absolutely sure that you know what you are doing, you can overwrite this behaviour with the 'allow-unverified' option (there's no short version for options that bypass security measures):

{{< example user_approve_unverified >}}

Starting with version 2.2.0, the same applies to re-approving a key that was denied before: Denying overwrites the verified status of a key, so the server can no longer rely on it. To approve such a key again, you need the 'allow-unverified' option, or the ['robot' option]({{% relref "/client/manager/access-management/050_robot-users" %}}) for robot users.

### Approving Key Renewals

A username can hold several keys, and every approved key gets all roles of that username. When a user [renews their key]({{% relref "/client/basics/080_account-management#renewing-keys" %}}), the new key appears as another pending key of the same username, and needs to be approved like any other request. If the username has more than one key, you can select the one to approve with the 'key-fingerprint' option.

Starting with version 2.1.0, such a request is only accepted by the server if it was signed by a key of the same user that is approved and not expired. This key vouches for the new one. When you approve the new key, the server checks again that the vouching key is still approved, not expired, and of the same user type (human or robot). If the vouching key has expired or was revoked in the meantime, the approval fails with `409 Conflict`. In that case, the user needs to follow the steps for [expired or lost keys]({{% relref "/client/basics/080_account-management#expired-or-lost-keys" %}}).

Analogously, you can decide against allowing this user any special access:

{{< example user_deny >}}

Without further options, this denies the most recently updated key of the user that is not yet denied. Starting with version 2.2.0, you can select the key to deny with the 'key-fingerprint' option:

{{< example user_deny_key 2.2.0 >}}

Contrary to approval, this action does not care which status the user had before the denial.

> It is possible to deny a user that has already been approved, effectively revoking the account.

A user whose previous request for an account was denied cannot request new user accounts, unless the request is a renewal signed by another, still valid key of the same user.

> Starting with version 2.1.0, setting a key to `REVOKED` also revokes every key it has vouched for, recursively. See [Revoking Keys]({{% relref "/client/basics/080_account-management#revoking-keys" %}}).

## Remove

If you want to get rid of a user account altogether, call:

{{< example user_remove >}}

This also removes all roles associated with the user.

This is also the way forward for a user who has lost access to all of their keys, or whose keys have all expired: Since expired and revoked keys cannot vouch for a new key, they cannot renew their account. After you have removed the user, they can request their username again like a new user, and you need to [grant their roles]({{% relref "/client/manager/access-management/040_role-assignment" %}}) again after approving them.

### Removing a Single Key

Starting with version 2.2.0, you can remove a single key of a user instead of the whole user, by passing its fingerprint as shown by [listing users](#list):

{{< example user_remove_key 2.2.0 >}}

The roles of the user are kept. All keys that the removed key has [vouched for]({{% relref "/client/basics/080_account-management#renewing-keys" %}}) are removed with it, recursively. The response then lists their fingerprints (`Also removed the keys it had vouched for: ...`).

The last key of a user that is approved or revoked cannot be removed this way, and the server responds with `409 Conflict`. Remove the whole user instead.

{{< example user_remove_last_key 2.2.0 >}}

> Removing a single key requires the server to run version 2.2.0 or later. Older servers reject the request instead of removing the whole user.

## Existence

{{< exist-subcommand-en >}}

{{< example user_exist >}}
