# Sonar Module

SonarQube/SonarCloud quality checks. Aliases: `sq`, `sonarqube`.

## Setup

```bash
bytebabe sonar login
```

The token is validated and saved with mode `600` in
`~/.config/bytebabe/sonar.json`. Credentials are required for every query.

Running `bytebabe sonar` with no arguments shows the styled module help;
`bytebabe sonar --version` prints the module version.

## Daily use

```bash
bytebabe sonar issues
bytebabe sonar issues 42           # scope to a pull request
bytebabe sonar issues --somente-resumo
bytebabe sonar issues --no-color
bytebabe sonar overview            # aliases: resumo, painel, ov
bytebabe sonar metrics
bytebabe sonar gate
bytebabe sonar hotspots
```

## Multi-project workflows

The project key is auto-detected from `sonar-project.properties` or
`.sonarcloud.properties`, walking up parent directories. Override with
`-p/--projeto <key>` or positional args.

```bash
bytebabe sonar project
bytebabe sonar project current
bytebabe sonar project add proj_front
bytebabe sonar project next
bytebabe sonar project prev
bytebabe sonar project search proj
bytebabe sonar project use proj_back
bytebabe sonar project set
bytebabe sonar project remove proj_front
bytebabe sonar project validate proj_front
```

## Pull requests, issues and rules

```bash
bytebabe sonar pr
bytebabe sonar pr list
bytebabe sonar pr add 42
bytebabe sonar pr remove 42
bytebabe sonar pr use 42
bytebabe sonar pr search

bytebabe sonar show <issue-key>    # alias: issue
bytebabe sonar rule <rule-key>
bytebabe sonar rules security

bytebabe sq issues
```
