# MCP Server

The [Model Context Protocol](https://modelcontextprotocol.io/) server lets AI
assistants call ByteBabe directly over stdio. It exposes one tool per command
and the `bytebabe://modules` resource with the command catalog.

## Setup

Requires Node.js 18+.

```bash
cd mcp && npm install && npm test
bytebabe mcp status
bytebabe mcp help
```

## Client configuration

For opencode (v2):

```jsonc title="opencode.json"
{
  "$schema": "opencode.ai/config.json",
  "mcp": {
    "servers": {
      "bytebabe": {
        "type": "local",
        "command": ["node", "/path/to/bytebabe/mcp/src/index.js"],
        "cwd": "."
      }
    }
  }
}
```

For Claude Desktop:

```json
{
  "mcpServers": {
    "bytebabe": {
      "command": "node",
      "args": ["/path/to/bytebabe/mcp/src/index.js"]
    }
  }
}
```

Set `BYTEBABE_BIN` to override the CLI path discovered by the server.

## Tools

```text
bytebabe_hello       bytebabe_init        bytebabe_alias       bytebabe_frontend
bytebabe_backend     bytebabe_spring      bytebabe_servers     bytebabe_db
bytebabe_datavision  bytebabe_edit        bytebabe_ide         bytebabe_devtools
bytebabe_docker      bytebabe_prime       bytebabe_gh          bytebabe_azure
bytebabe_sonar       bytebabe_agent       bytebabe_flux        bytebabe_help
bytebabe_version     bytebabe_run
```

Every tool accepts `args` (string array), plus optional `cwd`, `stdin` and
`timeoutMs` (1000–120000 ms).

```json
{
  "name": "bytebabe_flux",
  "arguments": {
    "args": ["get", "https://api.github.com/zen"],
    "timeoutMs": 20000
  }
}
```

## Safety

- Commands are allowlisted.
- `spawn(..., { shell: false })` is used; no shell interpolation.
- `stdin` is closed by default, so interactive confirmations cancel safely.
- Output is capped at 512 KiB with ANSI codes stripped.
- Destructive commands still require the usual confirmation inside the CLI.
