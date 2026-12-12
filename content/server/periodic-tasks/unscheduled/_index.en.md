+++
title = "Unscheduled by Default"
weight = 30
description = "List of periodic tasks that by default are not scheduled in BOMnipotent; schedule them by adding their names to Config.toml."
+++

This section describes periodic tasks that are not scheduled by default.

You can add [sections]({{% relref "/server/periodic-tasks/010_configuring-tasks" %}}) for them in your Config.toml file to add them to the schedule.

> There is no need to explicitly set the "scheduled" parameter to "true". Specifying the name of a task is enough to schedule it.
