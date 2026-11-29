# Git Module

ByteBabe exposes a direct `git status` form and an interactive Git Nexus Pro
menu for every other git workflow.

## Direct form

```bash
bytebabe git status
```

## Interactive menu

```bash
bytebabe git
```

Menu options:

1. profile
2. smart staging
3. commit wizard
4. branch navigator
5. push controller
6. time machine
7. repository settings
0. exit

Quick keys inside the menu: `s` status, `c` commit, `b` branches, `p` push.

## Notes

- Bare `bytebabe git` and any unrecognized argument both open the menu.
- The old draft commands such as `bytebabe git hooks add ...` and
  `bytebabe git flow init` are not top-level commands in this release; use the
  interactive menu instead.
