+++
title = "Robot Users"
slug = "robot-users"
weight = 50
description = "Learn how to create and manage robot user accounts in BOMnipotent for secure automation, CI/CD integration, and role-based permissions."
+++

Not all accounts are necessarily associated with human users. BOMnipotent is built with pipeline integration in mind. To create an account to be used in automation, add the 'robot' option to the request:

{{< example "user_request_robot" >}}

This request will mark the account as a robot, and **not** send a verification mail. To approve such an account, you have to provide the 'robot' option.

{{< example user_approve_robot >}}

> [!NOTE]
> Since robot users are not verified, and typically have elevated permissions, you should be absolutely certain that this is the account you want to approve.

In order not to have to fish the generated keys from the somewhat hidden user folder, you can specify a desired path to store them:

{{< example "user_request_store_custom" "1.1.0" >}}

Now the robot requires permissions to upload BOMs, update vulnerabilities and to read but not modify CSAF documents Beginning with version 1.4.0, a convenience role "robot" grants these permissions:

{{< example "add_robot_role" "1.4.0" >}}

Note that this role grants read access to the CSAF documents of *all* products:

{{< example "robot_role_permissions" "1.4.0" >}}

You can of course change these permissions as you please.

Now you can use your robot's credentials in your [CI/CD]({{% relref "/integration/040_ci-cd" %}}) pipeline.

## Renewing Robot Keys

Like any other key, the key of a robot user [expires]({{% relref "/server/configuration/optional/040_user-expiration-period" %}}). It must be renewed **before** it expires, otherwise the pipeline loses access, and the robot can only be removed and requested again, after which its roles have to be granted anew.

To renew, request a new key for the same robot while authenticated with its current, valid key, and with the 'robot' option. Provide a path where no key exists yet, so that a new key pair is generated there:

{{< example "user_request_renew_robot" "2.1.0" >}}

After a user manager has approved the new key with the 'robot' option, replace the secret key in your pipeline. Do **not** revoke the old key afterwards, because that would also revoke the new one. The details are described in the section about [renewing keys]({{% relref "/client/basics/080_account-management#renewing-keys" %}}).
