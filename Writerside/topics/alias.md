# Alias Module

Manage user-defined shell shortcuts stored by ByteBabe.

> `e` means **export**, not edit.

## Commands

```bash
bytebabe alias list                       # alias: ls
bytebabe alias add gp 'git push'          # alias: a
bytebabe alias remove gp                  # alias: rm
bytebabe alias search git                 # alias: s
bytebabe alias export my_aliases.json     # alias: e
bytebabe alias import my_aliases.json     # alias: i
bytebabe alias category dev               # alias: c
bytebabe alias template list              # alias: t ls
bytebabe alias template apply git
bytebabe alias template show git
bytebabe alias backup create              # alias: b create
bytebabe alias backup list
bytebabe alias backup restore aliases.bak
bytebabe alias analyze
bytebabe alias analyze --detailed
bytebabe alias analyze --export relatorio.txt
bytebabe alias help
```

## Typical workflow

1. `bytebabe alias list` — inspect existing shortcuts.
2. `bytebabe alias add <name> '<command>'` — create one.
3. `bytebabe alias backup create` — save a snapshot before bulk edits.
4. `bytebabe alias analyze --detailed` — find unused or conflicting entries.
