+++
title = "Periodic Tasks"
weight = 30
description = "BOMnipotent Server periodic tasks: built-in scheduled jobs like update checks, configurable schedules and parameters via Config.toml."
+++

BOMnipotent Server comes with some pre-defined tasks that it runs according to a schedule. For example, it regularly [checks]({{% relref "/server/periodic-tasks/scheduled/010_check-for-updates" %}}) if updates are available.

The parameters of tasks, including if and how often they are run, can be [configured]({{% relref "/server/periodic-tasks/010_configuring-tasks" %}}) in the Config.toml file.
