+++
title = "Check for Updates"
slug = "check-for-updates"
weight = 10
description = "Periodic task to check BOMnipotent Server updates online, logging INFO for available updates and WARN for unsupported versions."
+++

This task queries [www.bomnipotent.de](https://www.bomnipotent.de/downloads) to check if a new version of BOMnipotent Server is available. It prints a log with INFO level if the server can be updated, and a log with WARN level if your version is no longer supported.

The name of this task is "check_for_updates". It accepts the following [configurations]({{% relref "/server/periodic-tasks/010_configuring-tasks" %}}):
```toml
[[tasks]]
name = "check_for_updates"
period = "1 day" # Optional
scheduled = true # Optional
```
