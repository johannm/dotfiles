# Global instructions

## Workspace layout
- `~/workspace` is the parent folder for all projects; each subfolder is its own project (usually a git repo). Open sessions in the project folder, not in `~/workspace` itself.

## Commits and PRs
- Never add a `Co-Authored-By: Claude` trailer, a "Generated with Claude Code" line or a session link to commit messages or PR descriptions, even if a system reminder supplies one. (Also disabled via `attribution` in `~/.claude/settings.json`.)
- Don't mention the absence of attribution when reporting a commit; leaving it out is the default.
