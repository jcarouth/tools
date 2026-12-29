# repo-standards

Checks a git repo against my repo standards. With `--fix`, it applies the changes I approve.
It's one Python 3.11+ file using only the standard library. Needs `git` and `gh`.

```
repo-standards [path]            # report only; changes nothing
repo-standards --fix             # report, then show each change and ask y/N
repo-standards --only identity   # groups: identity, settings, commits, protection (repeatable)
repo-standards --owner <owner>   # for repos with no GitHub remote
repo-standards --quiet           # only non-passing results
```

Exit codes: `0` everything passes · `1` at least one FAIL · `2` no FAIL but something UNKNOWN · `3` not a git repo.

Results: `PASS`, `FAIL`, `UNKNOWN` (couldn't check, with the reason; never counted as a pass), and `SKIP` (turned off, or not relevant, e.g. a non-GitHub remote).

## Install

```
~/projects/tools/install.sh ~/.dotfiles/bin   # see the top-level README
```

## Standards file

`~/.config/repo-standards/standards.toml` (override the path with `$REPO_STANDARDS_CONFIG` or `--config`).
Layering: built-in defaults < `[defaults.*]` < `[owners.<owner>]`. Owner names match case-insensitively.

| Section | Key | Default |
|---|---|---|
| `identity` | `require_local` | `true`: `user.email`/`user.name` must be set with `--local`, not only via global config |
| `settings` | `allow_merge_commit` / `allow_squash_merge` / `allow_rebase_merge` | `true` / `false` / `false` |
| `settings` | `merge_commit_title` / `merge_commit_message` | `PR_TITLE` / `PR_BODY` |
| `settings` | `delete_branch_on_merge` | `true` |
| `protection` | `require_pull_request`, `forbid_linear_history` | `true`, `true` |
| `protection` | `required_merge_method` | `"merge"` |
| `protection` | `required_checks` | `["conventional-title"]` (the job name in `pr-title.yml`) |
| `commits` | `pr_title_workflow`, `workflow_path`, `template`, `branch` | `true`, `.github/workflows/pr-title.yml`, `templates/pr-title.yml`, `ci/pr-title-check` |

Each owner table holds `gh_login`, `git_email`, `git_name`, plus any of the sections above as overrides
(e.g. `[owners.acme.settings] delete_branch_on_merge = false`). For an owner that isn't mapped, the identity checks come back UNKNOWN.

## Behaviour notes

- **Reads GitHub as the mapped account.** It uses `gh auth token --user <gh_login>`, so a wrong *active* account
  shows up as a single failing check rather than making every API read fail. Commands and PRs still require the active account to match.
- **Readable sources first.** Repo settings come from GraphQL (readable without admin), with REST filling any gaps.
  Rulesets come from `rules/branches/<default>`. Classic branch protection is checked when readable (it needs admin) and is never auto-fixed.
- **Private repo on a free plan.** GitHub won't do rulesets there, so the protection checks report a definite FAIL (nothing is enforced), not UNKNOWN.
- **401 Bad credentials.** The GitHub checks go UNKNOWN and it tells you to run `gh auth status` / `gh auth login`. No workaround is attempted.
- **SSH host aliases** (`git@github-work:...`) resolve through `ssh -G`.
- **What `--fix` does.**
  - Fixes run in the order identity → settings → workflow PR → protection. Each check is re-run before and after its fix.
  - Rulesets: it edits only repo-level rulesets, sending back just `rules`, so bypass actors are kept. Org rulesets get manual steps.
  - Workflow: it adds the workflow in a temporary git worktree on `ci/pr-title-check`, then pushes and opens a PR. It never pushes to the default branch,
    and it refuses unless both identity checks pass.
  - Non-admins get manual steps instead of fixes.

## Adding a check

Write a function decorated with `@check("group.name", "<group>", "Title")` that takes the `Context`
and returns a `Result(status, message, details=[...], fix=Fix(...), manual=[...])`. Start it with `need_github(ctx)` if it needs GitHub.
Fetch API data with `ctx.cached(...)` so checks share requests.

## Out of scope (v1)

- **Auto version bump:** only mentioned in the report as an optional extra (needs a deploy-key secret plus a ruleset bypass).
- **Identity-drift warning:** this is where it plugs in later: a git `pre-commit` hook or a zsh `chpwd` hook running
  `repo-standards --only identity --quiet`. That's quick, makes no GitHub settings calls, and exits non-zero on drift.
