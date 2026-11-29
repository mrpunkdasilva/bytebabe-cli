# Web Servers

Manage Apache and Nginx server instances through ByteBabe.

## Commands

```bash
bytebabe servers setup                  # alias: init
bytebabe servers up                     # alias: start
bytebabe servers up nginx
bytebabe servers down                   # alias: stop
bytebabe servers down nginx
bytebabe servers status
bytebabe servers status nginx
```

Default ports: Apache `8080`, Nginx `8081`, SSL `4430`.

See [Apache Server](apache-server.md), [Nginx Server](nginx-server.md) and
[Docker Integration](docker-integration.md) for details.
