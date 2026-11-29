# Troubleshooting

Start with facts the CLI can actually report.

## General checks

```bash
bytebabe --version      # also: bytebabe -v
bytebabe help
bytebabe help docker
bytebabe hello
```

## Docker problems

```bash
bytebabe docker containers running
bytebabe docker containers ls -a
bytebabe docker containers logs <name>
bytebabe docker compose ps
bytebabe docker stats
bytebabe docker help
```

There is no top-level `docker ps` or `docker status` command; use
`containers running` and `docker stats`.

## Database problems

```bash
bytebabe db status
bytebabe db log
bytebabe dv list
```

Backup/restore is available inside a `datavision connect <name>` session.

## Git and GitHub problems

```bash
bytebabe git status
bytebabe git
bytebabe gh status
bytebabe gh prs
```

## System problems

```bash
bytebabe prime scan system
bytebabe prime scan ports
bytebabe prime log system
bytebabe prime log monitor
bytebabe prime service diagnose <service>
bytebabe prime stats
bytebabe prime sysinfo
```

There is no top-level `doctor`, `status`, `logs` or `firewall` command. Use the
`prime` equivalents above.

## Still stuck?

Open an issue with the output of `bytebabe --version` and the command that
failed: [GitHub Issues](https://github.com/mrpunkdasilva/bytebabe-cli/issues).
