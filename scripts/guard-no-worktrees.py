#!/usr/bin/env python3
""" Code PreToolUse hook: stops agents from making git worktrees, scratch branches and isolated clones.

The project rule is: work on the main line (master / main / feat/cloudgpu-host), commit there, no worktrees, no feature
branches. Worktrees stranded unmerged work before. Reads the hook JSON on stdin; exit 2 blocks the call and tells the
agent why. To allow one deliberate branch, put HOLA_ALLOW_BRANCH=1 in front of the command.
"""
import json
import re
import sys

MSG = ("blocked by the repo rule: no git worktrees, feature branches or scratch clones. Work directly on the main line "
       "(master / main / feat/cloudgpu-host) and commit there. If the owner asked for a branch, retry with "
       "HOLA_ALLOW_BRANCH=1 in front of the command.")
BRANCHY = re.compile(
    r"(^|[;&|(\s])git\s+(?:-C\s+\S+\s+)?(?:"
    r"worktree\s+add"
    r"|(?:switch)\s+(?:-c|-C|--create|--force-create)\b"
    r"|checkout\s+(?:-b|-B)\b"
    r"|branch\s+(?:-c\s+|-m\s+)?(?!-)[A-Za-z0-9_./-]+\s*$"
    r"|clone\b[^;&|]*\s--(?:shared|local|reference)\b"
    r")")
LIST_ONLY = re.compile(r"git\s+(?:-C\s+\S+\s+)?branch\s+(?:-a|-r|-v|-vv|--list|--show-current|--merged|--no-merged|--contains|-d|-D|-l)\b")


def main():
    try:
        ev = json.load(sys.stdin)
    except ValueError:
        return 0
    tool = ev.get("tool_name", "")
    inp = ev.get("tool_input") or {}
    if tool == "EnterWorktree":
        sys.stderr.write("EnterWorktree " + MSG + "\n")
        return 2
    if tool in ("Agent", "Task") and str(inp.get("isolation", "")).lower() == "worktree":
        sys.stderr.write("isolation=worktree " + MSG + "\n")
        return 2
    if tool == "Bash":
        cmd = str(inp.get("command", ""))
        if "HOLA_ALLOW_BRANCH=1" in cmd:
            return 0
        for part in re.split(r"\n|&&|\|\||;", cmd):
            if LIST_ONLY.search(part):
                continue
            if BRANCHY.search(part):
                sys.stderr.write(MSG + "\n")
                return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
