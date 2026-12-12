+++
title = "Access Management"
weight = 30
description = "Learn about BOMnipotent's Access Management, including role-based access control (RBAC), user roles, permissions, and the workflow for new user access."
+++

Supply chain security documents are the what of BOMnipotent, users are the who. Unless you explicitly state otherwise, the hosted documents are only visible to those user accounts you grant access to.

BOMnipotent uses role-based access control (RBAC): Users have roles, and roles have [permissions]({{% relref "/client/manager/access-management/010_permissions" %}}). After setup, BOMnipotent contains a few default roles. These are sufficient for managing the server, but to start accepting user request, you will probably want to [create]({{% relref "/client/manager/access-management/020_role-management" %}}) at least one new role.

Once that is done, a typical workflow for introducing a new user to your BOMnipotent system is as follows:
1. A new user [requests access]({{% relref "/client/basics/020_account-creation" %}}) to your server. During this step, BOMnipotent Client sends a public key associated with the account to your server, where it is stored and marked as "requested".
1. You [approve]({{% relref "/client/manager/access-management/030_user-management" %}}) the request. The new user account is now accepted as valid, but it does not have any permissions yet.
1. You [assign]({{% relref "/client/manager/access-management/040_role-assignment" %}}) one or more roles to the new user account.

Here you can see some exemplary interactions:
<script src="https://asciinema.org/a/733706.js" id="asciicast-733706" async="true"></script>
