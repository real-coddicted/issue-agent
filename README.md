# issue-agent

A [Claude Code](https://claude.com/claude-code) slash command that works through Gitea issues
with a human in the loop:

1. It reads an issue and posts a **change plan** as a comment.
2. A member of an approver team approves it (label **and** comment).
3. It implements the change on a branch, runs your checks and opens a pull request
   (a draft if a check failed).

Nothing is pushed and no PR is opened without an approved plan.

## Requirements

- Claude Code
- A Gitea instance (API v1), `curl`, `jq` and `git`
- The Gitea MCP server (`mcp__gitea__pull_request_write` is used to open PRs)
- A Gitea access token in `GITEA_TOKEN` with `write:issue` and `write:repository`.
  `read:user` is optional; without it set `ISSUE_AGENT_ASSIGNEE`.
- These labels, at repository or organisation level: `ai/automate`, `ai/plan-posted`,
  `ai/approved`, `ai/in-progress`, `ai/pr-raised`, `ai/implementation-failed`
  (names can be changed in the config)
- An organisation team whose members may approve plans (default name `owners`)

## Install

```bash
git clone <this repository>
cd issue-agent
./install.sh            # links commands/issue-agent.md into ~/.claude/commands
```

`git pull` updates it everywhere. `./install.sh --uninstall` removes the link.
An existing `issue-agent.md` is kept as `issue-agent.md.bak`.

## Use it in a repository

```text
/issue-agent init                    # once: writes .claude/issue-agent.json and local settings
/issue-agent 12 #15                  # plan or implement specific issues
/issue-agent https://<host>/<org>/<repo>/issues/12
/issue-agent                         # every open issue labelled ai/automate
```

Per issue, the command decides what to do from its labels and comments:

| State | What happens |
|---|---|
| No plan yet | Explores the code, posts a plan |
| Plan posted, not approved | Waits |
| Comment `/reanalyse` after the plan | Posts a new plan |
| Label `ai/approved` and comment `/approved` by an approver | Implements and opens a PR |
| `ai/in-progress`, `ai/implementation-failed`, `ai/pr-raised` | Skipped; a human clears these |

## Configuration

Commit `.claude/issue-agent.json` in each repository (see [`examples/`](examples) and
[`schema/issue-agent.schema.json`](schema/issue-agent.schema.json)). Only `version` and
`checks` are required. Host, organisation and repository come from `git remote`.

Keep personal settings out of that file. Put them in `.claude/settings.local.json`
(ignored by git; `init` creates it):

```json
{ "env": { "ISSUE_AGENT_ASSIGNEE": "your-login", "ISSUE_AGENT_BRANCH_USER": "your-prefix" } }
```

The command also follows the repository's `AGENTS.md` or `CLAUDE.md` when it plans and
implements.

## Safety

- Approval needs both a label and a comment from a member of the approver team.
- Comments carry a hidden `<!-- ai-automation type="..." -->` marker so runs can be audited.
- It never commits to the base branch and never goes beyond the approved plan.
- Review the command like any code that can push: it runs shell commands and your checks.
- Never put tokens in the config. `GITEA_TOKEN` comes from the environment.

## Versioning

Tags follow the config `version`. A breaking change to the config bumps the major
version and is described in [CHANGELOG.md](CHANGELOG.md). The command stops with a clear
message when it meets a config version it does not know.

## License

MIT, see [LICENSE](LICENSE).
