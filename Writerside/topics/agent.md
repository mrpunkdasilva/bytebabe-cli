# Agent Module

Installs an AI knowledge pack into the current project so assistants can use
ByteBabe commands correctly.

## Commands

```bash
bytebabe agent init       # creates .bytebabe/SKILL.md and README.md
bytebabe agent update     # regenerate after the CLI evolves
bytebabe agent status     # check whether the pack exists
bytebabe agent remove     # asks for confirmation
bytebabe agent help
```

## Typical workflow

1. Run `bytebabe agent init` in the project root.
2. Commit the generated `.bytebabe/` directory.
3. Run `bytebabe agent update` after upgrading ByteBabe.
4. Use `bytebabe agent status` in CI to verify the pack is present.
