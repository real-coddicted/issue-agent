# Changelog

## 2.0.0

- First public version. Generic `/issue-agent` command driven by a per-repository
  `.claude/issue-agent.json` (config version 2).
- Reads host, organisation and repository from `git remote`.
- Configurable branch pattern, base branch, commit template, attribution and checks.
- Preflight that fails early on a missing token or config.
- `/issue-agent init` scaffolds the config and local settings.
