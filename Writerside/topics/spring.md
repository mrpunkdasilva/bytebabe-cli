# Spring Module

Spring Boot project tooling: creation, configuration, generators, tests,
Docker, monitoring and deployment.

## Project and configuration

```bash
bytebabe spring new -n my-api -p com.example.api       # alias: create
bytebabe spring config init
bytebabe spring config set-base com.example
bytebabe spring config set-default service com.example.service
bytebabe spring config show
bytebabe spring template list
bytebabe spring template add
bytebabe spring dependency list                        # alias: dep
bytebabe spring dependency add
bytebabe spring dependency remove
bytebabe spring profile list|create|set-active
bytebabe spring generator list|add|remove|edit         # alias: gen
```

## Generators and lifecycle

```bash
bytebabe spring g crud -n User -p com.example.api.user
bytebabe spring g controller -n UserController -p com.example.api.controller
bytebabe spring g service -n UserService
bytebabe spring g repository -n UserRepository
bytebabe spring g entity -n User
bytebabe spring g dto -n UserDTO
bytebabe spring g mapper -n UserMapper
bytebabe spring g exception-handler
bytebabe spring g security
bytebabe spring g all User

bytebabe spring run
bytebabe spring build
bytebabe spring test [service|controller|run]
bytebabe spring clean
bytebabe spring docs setup
bytebabe spring help
```

## Docker, security, monitoring and deploy

```bash
bytebabe spring docker setup|build|up|down
bytebabe spring security audit run|fix|report
bytebabe spring security scan deps|code|docker
bytebabe spring security setup oauth|jwt|keycloak
bytebabe spring monitor setup prometheus|grafana|elk
bytebabe spring monitor metrics enable|custom|export
bytebabe spring monitor logs setup|analyze|export
bytebabe spring monitor alerts setup|add|list
bytebabe spring deploy k8s setup|apply|rollback
bytebabe spring deploy cloud aws|gcp|azure
```
