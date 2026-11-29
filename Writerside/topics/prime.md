# Prime Module

System management under `bytebabe prime` (alias: `pm`).

## Packages

```bash
bytebabe prime install package-name
bytebabe prime upgrade
bytebabe prime remove package-name
bytebabe prime remove --purge package-name
bytebabe prime remove --complete package-name
bytebabe prime list --packages --all
bytebabe prime list --services
bytebabe prime info <package>
bytebabe prime info files <package>
bytebabe prime info deps <package>
```

## Auditing, firewall and quarantine

```bash
bytebabe prime scan [system|security|ports|malware|updates|network|firewall|services]
bytebabe prime firewall [status|enable|disable|list|install|add|remove|reset|setup]
bytebabe prime quarantine list
bytebabe prime quarantine isolate <file> [--force]
bytebabe prime quarantine restore <hash>
bytebabe prime quarantine remove <hash>
bytebabe prime quarantine analyze <hash>
```

## Cleanup, backup and logs

```bash
bytebabe prime clean basic
bytebabe prime clean deep
bytebabe prime backup create <source> <destination>
bytebabe prime backup restore <backup_file> <target>
bytebabe prime backup list [dir]
bytebabe prime log system
bytebabe prime log monitor
bytebabe prime log service <name> [lines]
bytebabe prime log clear
```

## Services, network and stats

```bash
bytebabe prime service scan
bytebabe prime service activate <service>
bytebabe prime service terminate <service>
bytebabe prime service reboot <service>
bytebabe prime service diagnose <service>
bytebabe prime network
bytebabe prime stats
bytebabe prime stats interactive
bytebabe prime sysinfo
bytebabe prime neo
bytebabe prime help
```

`bytebabe prime sysinfo` prints OS, hardware, disk, environment and network data.
