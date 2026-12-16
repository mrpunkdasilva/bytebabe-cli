# Whim Module

Reads a Whimsical tracking board through the remote MCP server and turns red
tracking checks into an actionable list. It answers two questions without
opening the canvas: which events still lack tracking, and what are their exact
fields and screen names.

## Setup

Requires Node.js 18+, `jq`, the MCP SDK in `mcp/node_modules`, and Whimsical MCP
authentication. For opencode:

```bash
opencode mcp auth whimsical
bytebabe whim status
```

Or export a token for the current shell:

```bash
export WHIM_ACCESS_TOKEN="<token>"
```

`WHIM_AUTH_FILE` can point to another auth JSON. Otherwise the client reads
`~/.local/share/opencode/mcp-auth.json`.

## Selecting a board

```bash
bytebabe whim use "https://whimsical.com/mutant753/my-board-MseQPFsBQHximsFCUcgXw8"
bytebabe whim use MseQPFsBQHximsFCUcgXw8
```

`use` fetches the board, saves it as active in
`~/.config/bytebabe/whim.json` (mode `600`) and writes a cache entry under
`~/.cache/bytebabe/whim/` (mode `600`).

## Listing and inspecting

```bash
bytebabe whim list
bytebabe whim list --section Sucesso
bytebabe whim list --all
bytebabe whim list --refresh
bytebabe whim show 1
bytebabe whim show <event-id>
bytebabe whim show 1 --refresh
```

`list` numbers pending events globally; `--section` only filters the view, so
the number shown by `list --section` can still be passed to `show`. `--all`
includes events with a green check or no check, marked `-`.

## Pending rule

A pending event is a `shape:*` event whose nearest red `check-circle-08` sits in
the same section. The nearest check is chosen by the distance between element
centers. Events and checks outside any section, such as legend samples, are kept
in `outsideEvents` / `outsideChecks` and never counted as pending. Red checks
inside a section with no event are preserved in `unmatched`.

## Generating the prompt

```bash
bytebabe whim prompt
bytebabe whim prompt --out .bytebabe/whim/taqueamentos.md --refresh
```

`prompt` writes one Markdown file (default
`.bytebabe/whim/taqueamentos.md`, mode `600`) with the section summary, pending
checklist and full event details. It copies the content to the clipboard using
`wl-copy`, `xclip`, `xsel`, `pbcopy` or `clip.exe`, and falls back to printing
the file path.

## Notes

- `status` works offline and only reads config/cache.
- Data is fetched from `https://mcp.whimsical.com/mcp` over HTTPS.
- The command never writes back to the board; fix checks manually in Whimsical.
- Only red `check-circle-08` icons are recognized as gaps.
- Section discovery reads the first page of `select_kinds:["section"]`; very
  large boards may need a dedicated pagination pass.
