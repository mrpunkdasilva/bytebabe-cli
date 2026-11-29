# Flux Module

A terminal API studio: HTTP requests plus a local JSON test server.

## Test server

```bash
bytebabe flux server          # default port 3000
bytebabe flux server 8080
```

## Requests

URLs must include `http://` or `https://`.

```bash
bytebabe flux get https://api.github.com/zen
bytebabe flux get https://api.example.com/users -q 'limit=10' -o users.json
bytebabe flux post https://api.example.com/users -d '{"name":"John"}' --json
bytebabe flux put https://api.example.com/users/1 -d '{"name":"Jane"}'
bytebabe flux delete https://api.example.com/users/1 --force
bytebabe flux get https://api.example.com/users -H 'Authorization: Bearer <token>' -i -v
bytebabe flux get https://api.example.com/users --loading dots
```

## History and help

```bash
bytebabe flux history
bytebabe flux help
bytebabe flux get --help
```

> The `flux quick` shortcut and bare-workspace flow from early drafts are not
> part of v1.7.0.
