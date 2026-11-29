# Docker Module

Container, image, volume and Compose management.

## Containers

```bash
bytebabe docker containers              # interactive menu
bytebabe docker containers ls -a        # aliases: containers list -a
bytebabe docker containers running      # alias: ps
bytebabe docker containers start <name>
bytebabe docker containers stop <name>
bytebabe docker containers restart <name>
bytebabe docker containers rm <name>    # alias: remove
bytebabe docker containers logs <name>
bytebabe docker containers inspect <name>
bytebabe docker containers shell <name> # alias: exec
bytebabe docker containers stats
bytebabe docker containers create
bytebabe docker containers help

bytebabe docker c ls -a
```

## Images and volumes

```bash
bytebabe docker i --list
bytebabe docker i --prune
bytebabe docker volumes list
bytebabe docker volumes create
bytebabe docker volumes inspect
bytebabe docker volumes rm
bytebabe docker volumes prune
```

## Compose

```bash
bytebabe docker compose up
bytebabe docker compose down
bytebabe docker compose restart
bytebabe docker compose restart-hard
bytebabe docker compose logs
bytebabe docker compose build
bytebabe docker compose ps
bytebabe docker compose exec
bytebabe docker compose status
bytebabe docker compose shell
bytebabe docker compose clean
bytebabe docker compose prune
bytebabe docker compose ip
bytebabe docker compose stats
bytebabe docker compose validate
```

## Utilities

```bash
bytebabe docker clean
bytebabe docker stats
bytebabe docker help
```

> Top-level `docker ps` and `docker network ...` are not commands in this
> release. Use `containers running` and `prime network`.
