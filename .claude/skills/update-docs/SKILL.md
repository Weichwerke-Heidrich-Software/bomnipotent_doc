---
name: update-docs
description: Bring the BOMnipotent documentation up to date with recent code changes in ~/git/bomnipotent and its in-house libraries db_server_base, product_utils and wwh_core_utils, covering only what matters to end users. Use when asked to update, adjust or sync the docs or the changelog with the code, or to document recent changes or a new release.
argument-hint: "[base tag or commit of bomnipotent, default the newest documented release]"
allowed-tools: Read, Grep, Glob, Edit, Write, Bash(.claude/skills/update-docs/scripts/change_ranges.sh:*), Bash(.claude/skills/update-docs/scripts/check_docs.sh:*), Bash(git status:*), Bash(git log:*), Bash(git diff:*), Bash(git show:*)
---

# Update docs

Find out what changed for the users of BOMnipotent since the last documented release, and adjust the pages and
the changelog in this repository, in English and German.

The four source repositories are read-only here: do not edit them, switch their branches or pull. Do not commit
anything in this repository either, unless asked.

## 1. Determine the changes

Run `.claude/skills/update-docs/scripts/change_ranges.sh $ARGUMENTS` from the root of this repository. It prints
the commit range of each repository. The libraries are pinned by tag in `bomnipotent/Cargo.toml`, so their ranges
go from the old pin to the current one. Newer library commits do not reach the user yet: ignore them.

If the range of `bomnipotent` is empty, the newest release is already tagged. Rerun with the tag before it, to
check that this release is documented completely.

Read the actual diffs, since commit messages here are short and often name only a part of the change:

- `git -C ~/git/<repo> diff --stat <from> <to> -- . ':!*.lock' ':!.sqlx'` for the overview, then the diffs of the
  relevant files.
- Most user-facing behaviour is in these places:
  - `bomnipotent`: `client/src/args.rs` and `client/src/commands/` (command line, output), `server/src/api/`,
    `server/src/types/config/`, `server/src/periodic_tasks/`, `Dockerfile`, `compose.yaml`
  - `db_server_base`: `src/config/`, `src/flags.rs`, `src/env.rs`, `src/health*.rs`, `src/metrics.rs`,
    `src/task/`, `src/database/backup*.rs`
  - `product_utils`: `src/subscription*`, `src/version_check.rs`
  - `wwh_core_utils`: `src/logging/`, `src/crypto/`, `src/http/`
- Integration tests in `server/tests/` and `client/tests/` often show the intended behaviour and error cases.
- A library change only counts if BOMnipotent uses it. Check that with a search in `~/git/bomnipotent`.

Never read `.env` files or other secrets.

## 2. Keep only what is relevant for the user

Users install, configure and operate BOMnipotent Server, or use BOMnipotent Client. For each change ask: would one
of them do, see or expect something different because of it?

**Relevant:** commands, options, output and exit codes; config keys, defaults and environment variables; HTTP
endpoints; roles and permissions; the container image, file permissions, ports and volumes; periodic tasks; logs
and error messages users act on; required steps for an update; noticeable fixes; closed security vulnerabilities.

**Not relevant:** refactoring, lints, tests, CI, development scripts, plans, internal types and database tables,
and dependency updates without a noticeable effect. Do not document something only because the diff is large.

This repository is public, the source code is not. Do not mention the internal libraries, file or function names,
internal design, or code excerpts. Describe security fixes by their effect and what users have to do, without
instructions for exploiting them. If a vulnerability looks unfixed or unreleased, do not write about it: tell the
user instead.

## 3. Compare with the documentation

Part of the changes may be documented already, also in uncommitted edits (`git status`, `git diff`). For each
relevant change, search `content/` and `data/` for the affected command, option, key or topic, and check whether

- the text is missing, incomplete, or now **wrong**, including on other pages that mention the same thing,
- examples, sample configs in `data/files/` and tables still match,
- the changelog has an entry.

Verify existing statements about the changed feature against the code: names, defaults, units, status codes.
Leave pages alone that are correct. If nothing is missing, say so and stop.

## 4. Write

**Pages**
- Extend the page that already covers the topic. Create a new page only if none fits, named
  `<weight>_<slug>.<lang>.md` with three digits, and `title`, `slug`, `weight` and `description` (100 to 145
  characters) in the front matter. Look at a neighbouring page for the format.
- Always change the `.en.md` and the `.de.md` file together, with the same content. German uses the formal "Sie"
  and the terms that the surrounding pages use. Translate naturally instead of word by word.
- Match the style of the page: factual, addressing the reader, short sentences, British English. Explain what
  something is for and how to use it, not how it is implemented.
- Where behaviour depends on the version, say so: "Starting with version X.Y.Z, ...".
- Link with `{{% relref "/path/to/010_page#anchor" %}}`. Anchors come from the headings, so they are German in
  German pages. When you change a heading, search for links to its old anchor.

**Command examples**
- `{{< example name "X.Y.Z" >}}` shows `data/snippets/X.Y.Z/name.in` and `name.out`. The version is the first one
  that supports the command.
- Write `.in` and, if there is output, `.out`. Do not write `.short` files: `scripts/generate_short_commands.sh`
  generates them. If a new long option has a short form, add it to the `OPTION_MAP` in that script first.
- Do not invent output. Take it from a real run or derive it from the code that prints it, and list derived output
  in the report, so that the user can replace it.

**Changelog**
- Pages are `content/changelog/<weight>_v<X-Y-Z>.<lang>.md`. If the newest page belongs to a version without a tag
  in `~/git/bomnipotent`, extend it. Otherwise create a new page, with a weight one lower than the newest one.
- The version in `bomnipotent/Cargo.toml` may lag behind. Derive the next one from the changes: fixes only raise the
  patch version, new features the minor version. Name the version and the release date you assumed in the report.
- Sections, only as needed: `BREAKING`, `Added`, `Changed`, `Fixed`; in German `BREAKING`, `Hinzugefügt`, `Geändert`,
  `Behoben`. One bullet per change, from the user's point of view, with a link to the page that explains it.
- `BREAKING` is for everything that requires users to act. Say what to do. State what happens if they do not.
- Do not change the pages of released versions, except to correct errors.

## 5. Check

1. If you added or changed snippets, run `scripts/generate_short_commands.sh`.
2. If you added pages, run `scripts/make_consistent.sh`.
3. Run `.claude/skills/update-docs/scripts/check_docs.sh`. It checks spelling, translations, descriptions and
   internal links in parallel, in less than a minute. Fix what your changes caused. Correct words that the
   dictionary does not know go into `.spelling/words.<lang>.txt`, or `.spelling/words.txt` for both languages.
   Findings that were there before are only reported.
4. Check that each new external link works.
5. Read `git diff` once more: do both languages say the same, and is every statement backed by the code?

Do not run `scripts_hugo/build.sh`, `scripts_hugo/ensure_clean_git.sh` or `scripts/pre_build.sh`: the first two
commit and push, the last one updates the theme.

## 6. Report

Briefly list
- the documented changes, with the pages,
- changes that you left out although their relevance is debatable, one line each with the reason,
- assumptions the user should confirm (version, release date, derived output),
- check findings that remain.
