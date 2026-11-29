# Frontend Module

Creates and manages frontend projects.

## Project creation

```bash
bytebabe frontend setup
bytebabe frontend new react my-app      # alias: create
bytebabe frontend new vue my-app
bytebabe frontend new angular my-app
bytebabe frontend new next my-app
bytebabe frontend new svelte my-app
```

## Features and generators

```bash
bytebabe frontend add tailwind
bytebabe frontend add redux
bytebabe frontend add router
bytebabe frontend add i18n

bytebabe frontend g component UserProfile
bytebabe frontend g service Auth
bytebabe frontend g store Auth
bytebabe frontend g hook useAuth
bytebabe frontend g guard AuthGuard
```

## Lifecycle

```bash
bytebabe frontend install                # alias: i; defaults to deps
bytebabe frontend install deps
bytebabe frontend install dev <packages...>
bytebabe frontend test                   # alias: t
bytebabe frontend test watch
bytebabe frontend test coverage
bytebabe frontend build                  # alias: b
bytebabe frontend build prod
bytebabe frontend serve                  # alias: s
bytebabe frontend serve prod
bytebabe frontend help
```
