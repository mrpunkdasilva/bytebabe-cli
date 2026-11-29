# Database Module

Database environment setup and lifecycle. Saved connections are handled by
[DataVision](datavision.md).

## Commands

```bash
bytebabe db setup
bytebabe db install postgres
bytebabe db start postgres             # alias: up
bytebabe db stop postgres              # alias: down
bytebabe db status
bytebabe db log
```

## DataVision shortcuts

```bash
bytebabe datavision connect my_database
bytebabe datavision list
bytebabe dv list
```

## Removed draft commands

Older drafts mentioned `db backup`, `db restore`, `db migrate` and
`db monitor`. Those commands are **not**
available in this release. Backup/restore happens inside a DataVision
interactive session, and monitoring uses `bytebabe prime log monitor` plus
`bytebabe prime stats`.
