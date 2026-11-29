# Quick Start

This tour uses only commands that exist in v1.7.0.

## 1. Environment check

```bash
bytebabe --version
bytebabe init
bytebabe hello
```

## 2. Git workflow

```bash
bytebabe git status
bytebabe git                 # interactive Git Nexus Pro
bytebabe gh prs              # GitHub pull requests
```

## 3. Containers and databases

```bash
bytebabe docker containers running
bytebabe docker c ls -a
bytebabe db status
bytebabe datavision list
```

## 4. Backend and frontend

```bash
bytebabe backend list
bytebabe spring new -n my-api -p com.example.api
bytebabe frontend new react my-app
```

## 5. APIs and IDEs

```bash
bytebabe flux server 8080
bytebabe flux get https://api.github.com/zen
bytebabe ide vscode
```

## 6. System tools

```bash
bytebabe prime sysinfo
bytebabe prime scan system
bytebabe prime log monitor
alias gp='git push'
bytebabe alias add gp 'git push'
```

## 7. AI integration

```bash
bytebabe agent init
bytebabe mcp status
```

For the full list, see [Command Reference](command-reference.md).
