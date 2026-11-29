# DataVision Module

Saved database connections with an interactive browser. Alias: `dv`.

## Commands

```bash
bytebabe datavision connect my_database
bytebabe datavision add
bytebabe datavision list
bytebabe datavision edit          # dispatched; editor helper not wired up yet
bytebabe datavision remove my_database
bytebabe datavision import connections.json
bytebabe datavision export connections.json
bytebabe datavision show
bytebabe datavision search
bytebabe datavision help

bytebabe dv list
```

## Interactive session

`bytebabe datavision connect <name>` opens a session with:

- query execution
- table view and schema inspection
- statistics
- export/import
- backup/restore
- command history

## Related database commands

```bash
bytebabe db setup
bytebabe db install postgres
bytebabe db start postgres
bytebabe db stop postgres
bytebabe db status
bytebabe db log
```
