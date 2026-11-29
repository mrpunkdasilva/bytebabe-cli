# Support

## Official channels

- [GitHub Issues](https://github.com/mrpunkdasilva/bytebabe-cli/issues) — bugs and feature requests
- [Discussions](https://github.com/mrpunkdasilva/bytebabe-cli/discussions) — questions and ideas

## FAQ

### How do I update ByteBabe?

Re-run the installer:

```bash
curl -fsSL https://raw.githubusercontent.com/mrpunkdasilva/bytebabe-cli/main/install.sh | bash
```

There is no `self-update` command in v1.8.0.

### Where are configs stored?

```bash
~/.config/bytebabe/azure.json
~/.config/bytebabe/sonar.json
```

Both files are written with mode `600`.

### How do I diagnose a problem?

Use real module commands instead of the old draft `doctor` command:

```bash
bytebabe --version
bytebabe help
bytebabe docker containers running
bytebabe db status
bytebabe prime log system
bytebabe prime stats
```

See [Troubleshooting](troubleshooting.md).

## Contributing

See [Contributing](contributing.md).
