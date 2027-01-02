#!/usr/bin/env bash
# Frees disk, nightly (modules/user-services.nix) or by hand: first the caches that rebuild
# themselves, then Claude removes worktrees whose PR is merged. What it did is in
# `journalctl --user -u disk-cleanup`.
set -uo pipefail

free() { df -h --output=avail / | tail -1 | tr -d ' '; }
before=$(free)

# Go trims its build cache only by age (5 days); it has reached 107 GB. Match process names, not
# command lines: an idle Claude session's prompt can contain "go test".
if ps -eo comm= | grep -qE '^(go|golangci-lint|.*\.test)$'; then
  echo "Go is running: its cache and /dev/shm are left alone"
else
  gocache=$(du -sk "$(go env GOCACHE)" | cut -f1)
  ((gocache > 20 * 1024 * 1024)) && go clean -cache
  find /dev/shm -maxdepth 1 -user "$USER" -type d \( -name 'go-build*' -o -name 'Test*' \) -mmin +60 -exec rm -rf {} +
fi
pnpm store prune
docker image prune -f # untagged images only: never volumes or containers

# Claude Code's scratch folders with nothing in them touched for a week.
for dir in "/tmp/claude-$UID"/s/*/; do
  [[ -d $dir && -z $(find "$dir" -mtime -7 -print -quit) ]] && rm -rf "$dir"
done

cd ~/dev && timeout 30m claude -p --model sonnet --permission-mode auto --strict-mcp-config --tools Bash,Read,Skill -- \
  "Scheduled cleanup; nobody is watching, so never wait for an answer. For each git repo in ~/dev and ~/dev/work,
follow the tidy-repo skill's rules for LOCAL worktrees and LOCAL branches only. Skip its confirmation, and its steps for
remote branches, the default branch and /dev/shm: no push, no change to a remote or to a checked-out branch.
Remove a worktree only if all of these hold:
- its PR is merged, by the skill's evidence;
- git status shows nothing, and nothing unpushed or unmerged would be lost;
- it is not locked, and no process has its working directory inside it (look at /proc/*/cwd);
- its ignored files (git status --ignored) are all build output or dependencies. git worktree remove deletes those
  without asking, so if there are notes, .env files, databases or anything you are unsure of, keep the worktree.
Never use --force, and never delete a stash or a symbolic ref (default_branch). ${DISK_CLEANUP_DRY:+DRY RUN: change nothing, only say what you would remove.}
Finish with one line per thing removed, and one per worktree kept with the reason."

echo "Free: $before -> $(free)"
