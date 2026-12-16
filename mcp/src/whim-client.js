import { readFile, writeFile, mkdir } from 'node:fs/promises';
import { homedir } from 'node:os';
import path from 'node:path';
import { pathToFileURL } from 'node:url';
import { Client } from '@modelcontextprotocol/sdk/client/index.js';
import { StreamableHTTPClientTransport } from '@modelcontextprotocol/sdk/client/streamableHttp.js';

const DEFAULT_MCP_URL = 'https://mcp.whimsical.com/mcp';
const DEFAULT_AUTH_FILE = path.join(homedir(), '.local', 'share', 'opencode', 'mcp-auth.json');
const DEFAULT_LIMIT = 200;
const MAX_PAGES = 200;
const ROW_HEADER = 'type,id,parentId,x,y,width,height,color,locked,text';
const IGNORED_KEYS = new Set(['ex', 'exemplo', 'obs', 'nota', 'e']);
const FIELD_PATTERN = /(^|\s)([A-Za-z_][A-Za-z0-9_]*)\s*:\s*(?!\/\/)/g;
const ANNOTATION_SUFFIX = /\s*\[(?:deco|props|frameType|section|clipContent|label|locked|group)[^\]]*\]\s*$/;

function authFilePath() {
  return process.env.WHIM_AUTH_FILE || DEFAULT_AUTH_FILE;
}

function mcpUrl() {
  return process.env.WHIM_MCP_URL || DEFAULT_MCP_URL;
}

async function readAccessToken() {
  const fromEnv = (process.env.WHIM_ACCESS_TOKEN || '').trim();
  if (fromEnv) {
    return fromEnv;
  }
  const file = authFilePath();
  let raw;
  try {
    raw = await readFile(file, 'utf8');
  } catch {
    throw new Error(`Token do Whimsical não encontrado. Defina WHIM_ACCESS_TOKEN ou conecte o MCP "whimsical" (${file}).`);
  }
  let data;
  try {
    data = JSON.parse(raw);
  } catch {
    throw new Error(`Arquivo de autenticação inválido: ${file}`);
  }
  const entry = data?.whimsical;
  const token = entry?.tokens?.accessToken;
  if (typeof token !== 'string' || token.trim() === '') {
    throw new Error(`Token do Whimsical ausente em ${file}. Reconecte o MCP "whimsical" ou defina WHIM_ACCESS_TOKEN.`);
  }
  return token.trim();
}

export function parseBoardId(input) {
  const value = String(input || '').trim();
  if (!value) {
    throw new Error('Informe a URL ou o ID do board do Whimsical.');
  }
  if (/^https?:\/\//i.test(value)) {
    const clean = value.split(/[?#]/)[0].replace(/\/+$/, '');
    const segment = clean.split('/').pop() || '';
    const parts = segment.split('-');
    const candidate = parts.length > 1 ? parts[parts.length - 1] : segment;
    if (/^[A-Za-z0-9_-]{6,}$/.test(candidate)) {
      return candidate;
    }
    if (/^[A-Za-z0-9_-]{6,}$/.test(segment)) {
      return segment;
    }
    throw new Error(`Não foi possível extrair o ID do board de: ${input}`);
  }
  if (!/^[A-Za-z0-9_-]{6,}$/.test(value)) {
    throw new Error(`ID de board inválido: ${input}`);
  }
  return value;
}

function createClient(token) {
  const transport = new StreamableHTTPClientTransport(new URL(mcpUrl()), {
    requestInit: {
      headers: {
        Authorization: `Bearer ${token}`,
      },
    },
  });
  const client = new Client(
    { name: 'bytebabe-whim', version: '1.0.0' },
    { capabilities: {} },
  );
  return { client, transport };
}

async function callFetch(client, args) {
  let result;
  try {
    result = await client.callTool({ name: 'fetch', arguments: args });
  } catch (error) {
    const code = error?.code ?? error?.status ?? error?.cause?.code;
    if (code === 401 || code === 403) {
      throw new Error(`Acesso negado pelo Whimsical (HTTP ${code}). Reconecte o MCP "whimsical" ou defina WHIM_ACCESS_TOKEN.`);
    }
    throw error;
  }
  const part = Array.isArray(result?.content)
    ? result.content.find((item) => item && item.type === 'text')
    : null;
  const raw = part?.text ?? '';
  if (result?.isError) {
    throw new Error(raw.trim() || 'A ferramenta fetch retornou erro.');
  }
  try {
    const parsed = JSON.parse(raw);
    if (parsed && typeof parsed.text === 'string') {
      return parsed;
    }
  } catch {
  }
  return { text: raw };
}

function findNextPage(rawText) {
  const match = rawText.match(/^Next page: fetch (.+)$/m);
  if (!match) {
    return null;
  }
  try {
    return JSON.parse(match[1]);
  } catch {
    return null;
  }
}

export function splitBoardText(rawText) {
  const text = String(rawText || '');
  const lines = text.split(/\r?\n/);
  const info = { rows: [], header: '', next: null, boardLine: '' };
  let inRows = false;
  for (const line of lines) {
    if (line.startsWith('Board:')) {
      info.boardLine = line;
      continue;
    }
    const next = findNextPage(line);
    if (next) {
      info.next = next;
      continue;
    }
    if (line.startsWith('type,id,parentId')) {
      info.header = line;
      inRows = true;
      continue;
    }
    if (inRows) {
      if (line.trim() === '') {
        inRows = false;
        continue;
      }
      const row = parseRow(line);
      if (row) {
        info.rows.push(row);
      }
    }
  }
  return info;
}

export function parseRow(line) {
  const parts = [];
  let start = 0;
  for (let i = 0; i < 9; i += 1) {
    const comma = line.indexOf(',', start);
    if (comma === -1) {
      return null;
    }
    parts.push(line.slice(start, comma));
    start = comma + 1;
  }
  parts.push(line.slice(start));
  const [type, id, parentId, x, y, width, height, color, locked, rawText] = parts;
  if (!type || !id) {
    return null;
  }
  return {
    type,
    id,
    parentId: parentId || null,
    x: Number(x),
    y: Number(y),
    width: Number(width),
    height: Number(height),
    color: color || '',
    locked: locked === 'true',
    rawText,
    text: cleanAnnotations(rawText),
  };
}

export function cleanAnnotations(value) {
  let text = String(value || '').trim();
  while (ANNOTATION_SUFFIX.test(text)) {
    text = text.replace(ANNOTATION_SUFFIX, '').trim();
  }
  return text;
}

export function cleanSectionTitle(value) {
  return cleanAnnotations(value).replace(/\s*\(\d+ elements\)\s*$/, '').trim();
}

export function parseFields(value) {
  const text = String(value || '');
  const marks = [];
  FIELD_PATTERN.lastIndex = 0;
  let match;
  while ((match = FIELD_PATTERN.exec(text)) !== null) {
    const key = match[2];
    if (IGNORED_KEYS.has(key.toLowerCase())) {
      continue;
    }
    marks.push({
      key,
      start: match.index + match[1].length,
      valueStart: FIELD_PATTERN.lastIndex,
    });
  }
  const fields = {};
  for (let i = 0; i < marks.length; i += 1) {
    const current = marks[i];
    const end = i + 1 < marks.length ? marks[i + 1].start : text.length;
    const value = text.slice(current.valueStart, end).trim();
    if (!value) {
      continue;
    }
    if (Object.prototype.hasOwnProperty.call(fields, current.key)) {
      fields[current.key] = `${fields[current.key]} ${value}`.trim();
    } else {
      fields[current.key] = value;
    }
  }
  return fields;
}

export function isEventSpec(row, fields = parseFields(row.text)) {
  if (!/^shape/.test(row.type)) {
    return false;
  }
  return Boolean(fields.event || fields.event_detail || fields.screenName);
}

export function isRedCheck(row) {
  if (row.type !== 'icon') {
    return false;
  }
  if (!/check[-_ ]?circle/i.test(row.rawText || '')) {
    return false;
  }
  return String(row.color || '').trim().toLowerCase() === 'red';
}

function center(row) {
  return {
    x: row.x + row.width / 2,
    y: row.y + row.height / 2,
  };
}

function distance(a, b) {
  const ca = center(a);
  const cb = center(b);
  return Math.hypot(ca.x - cb.x, ca.y - cb.y);
}

function resolveSection(row, sections, sectionIds) {
  if (row.parentId && sectionIds.has(row.parentId)) {
    return row.parentId;
  }
  const point = center(row);
  let best = null;
  let bestArea = Number.POSITIVE_INFINITY;
  for (const section of sections) {
    if (
      point.x >= section.x
      && point.x <= section.x + section.width
      && point.y >= section.y
      && point.y <= section.y + section.height
    ) {
      const area = section.width * section.height;
      if (area < bestArea) {
        best = section;
        bestArea = area;
      }
    }
  }
  return best ? best.id : row.parentId;
}

export function normalizeBoard({ boardId, title, url, rows, sectionRows = [], meta = {} }) {
  const sections = sectionRows
    .filter((row) => row.type === 'section' || !row.parentId)
    .map((row) => ({
      id: row.id,
      title: cleanSectionTitle(row.text) || `Sem título (${row.id.slice(0, 6)})`,
      x: row.x,
      y: row.y,
      width: row.width,
      height: row.height,
    }));
  const sectionIds = new Set(sections.map((section) => section.id));
  const sectionMap = new Map(sections.map((section) => [section.id, section.title]));

  const events = [];
  const outsideEvents = [];
  for (let index = 0; index < rows.length; index += 1) {
    const row = rows[index];
    if (!isEventSpec(row)) {
      continue;
    }
    const fields = parseFields(row.text);
    const sectionId = resolveSection(row, sections, sectionIds);
    const entry = {
      id: row.id,
      index,
      sectionId,
      section: sectionMap.get(sectionId) || sectionId || 'Sem seção',
      fields,
      name: fields.event_detail || fields.component_copy || fields.event || fields.screenName || row.id,
      x: row.x,
      y: row.y,
      width: row.width,
      height: row.height,
    };
    if (!sectionId || !sectionIds.has(sectionId)) {
      outsideEvents.push(entry);
      continue;
    }
    events.push(entry);
  }

  const checks = [];
  const unmatched = [];
  const outsideChecks = [];
  for (const row of rows) {
    if (!isRedCheck(row)) {
      continue;
    }
    const sectionId = resolveSection(row, sections, sectionIds);
    if (!sectionId || !sectionIds.has(sectionId)) {
      outsideChecks.push({
        iconId: row.id,
        x: row.x,
        y: row.y,
        parentId: row.parentId,
      });
      continue;
    }
    const pool = events.filter((event) => event.sectionId === sectionId);
    let best = null;
    let bestDistance = Number.POSITIVE_INFINITY;
    for (const event of pool) {
      const current = distance(row, event);
      if (current < bestDistance) {
        best = event;
        bestDistance = current;
      }
    }
    if (best) {
      checks.push({ iconId: row.id, eventId: best.id, distance: Math.round(bestDistance) });
    } else {
      unmatched.push({
        iconId: row.id,
        sectionId,
        section: sectionMap.get(sectionId) || sectionId || 'Sem seção',
        x: row.x,
        y: row.y,
      });
    }
  }

  const checkMap = new Map();
  for (const check of checks) {
    if (!checkMap.has(check.eventId)) {
      checkMap.set(check.eventId, []);
    }
    checkMap.get(check.eventId).push(check);
  }
  for (const event of events) {
    const found = checkMap.get(event.id) || [];
    event.pending = found.length > 0;
    event.checkDistance = found.length ? Math.min(...found.map((item) => item.distance)) : null;
    event.checkIds = found.map((item) => item.iconId);
  }

  const sortedSections = [...sections].sort((a, b) => a.title.localeCompare(b.title, 'pt-BR'));
  const counts = new Map();
  for (const event of events) {
    const key = event.sectionId || '';
    if (!counts.has(key)) {
      counts.set(key, { total: 0, pending: 0 });
    }
    const entry = counts.get(key);
    entry.total += 1;
    if (event.pending) {
      entry.pending += 1;
    }
  }

  return {
    id: boardId,
    title: title || boardId,
    url: url || `https://whimsical.com/${boardId}`,
    fetchedAt: new Date().toISOString(),
    partial: Boolean(meta.partial),
    pages: meta.pages || 1,
    rowCount: rows.length,
    sections: sortedSections.map((section) => ({
      ...section,
      total: counts.get(section.id)?.total || 0,
      pending: counts.get(section.id)?.pending || 0,
    })),
    events,
    pending: events.filter((event) => event.pending),
    checks,
    unmatched,
    outsideEvents,
    outsideChecks,
  };
}

export async function fetchBoard({ input, limit = DEFAULT_LIMIT, maxPages = MAX_PAGES }) {
  const boardId = parseBoardId(input);
  const token = await readAccessToken();
  const { client, transport } = createClient(token);
  const rows = [];
  const seen = new Set();
  let args = {
    id: boardId,
    detail: 'detailed',
    expand_groups: true,
    spatial: false,
    limit,
  };
  let title = '';
  let url = '';
  let pages = 0;
  let partial = false;

  try {
    await client.connect(transport);
    while (args) {
      if (pages >= maxPages) {
        partial = true;
        break;
      }
      const page = await callFetch(client, args);
      pages += 1;
      title = page.title || title;
      url = page.url || url;
      const parsed = splitBoardText(page.text);
      for (const row of parsed.rows) {
        if (!row.id || seen.has(row.id)) {
          continue;
        }
        seen.add(row.id);
        rows.push(row);
      }
      if (!parsed.next) {
        break;
      }
      args = { ...parsed.next, spatial: false };
    }

    let sectionRows = [];
    try {
      const sectionPage = await callFetch(client, {
        id: boardId,
        detail: 'detailed',
        spatial: false,
        limit: 200,
        select_kinds: ['section'],
      });
      sectionRows = splitBoardText(sectionPage.text).rows;
    } catch {
      sectionRows = [];
    }

    return normalizeBoard({ boardId, title, url, rows, sectionRows, meta: { pages, partial } });
  } finally {
    await client.close().catch(() => {});
  }
}

function escapeCell(value) {
  return String(value ?? '').replace(/\|/g, '\\|').replace(/\r?\n/g, ' ');
}

function escapeInline(value) {
  return String(value ?? '').replace(/`/g, "'").replace(/\r?\n/g, ' ').trim();
}

export function renderMarkdown(board) {
  const lines = [];
  lines.push(`# Taqueamentos · ${escapeInline(board.title)}`);
  lines.push('');
  lines.push(`- Board: ${board.url}`);
  lines.push(`- ID: ${board.id}`);
  lines.push(`- Gerado: ${board.fetchedAt}`);
  lines.push(`- Seções: ${board.sections.length} · Eventos: ${board.events.length} · Pendentes: ${board.pending.length}`);
  if (board.partial) {
    lines.push('- Aviso: leitura parcial (limite de páginas atingido).');
  }
  lines.push('');
  lines.push('## Resumo');
  lines.push('');
  lines.push('| Seção | Eventos | Pendentes |');
  lines.push('|---|---:|---:|');
  for (const section of board.sections) {
    lines.push(`| ${escapeCell(section.title)} | ${section.total} | ${section.pending} |`);
  }
  lines.push('');

  lines.push(`## Pendentes (${board.pending.length})`);
  lines.push('');
  if (board.pending.length === 0) {
    lines.push('Nenhum check vermelho encontrado.');
  } else {
    for (const event of board.pending) {
      lines.push(`- [ ] ${escapeInline(event.section)} · ${escapeInline(event.name)} (\`${event.id}\`)`);
    }
  }
  lines.push('');

  if (board.unmatched.length > 0) {
    lines.push(`## Checks vermelhos sem evento identificado (${board.unmatched.length})`);
    lines.push('');
    for (const item of board.unmatched) {
      lines.push(`- \`${item.iconId}\` · ${escapeInline(item.section)} · posição (${item.x}, ${item.y})`);
    }
    lines.push('');
  }

  const outsideEvents = board.outsideEvents || [];
  const outsideChecks = board.outsideChecks || [];
  if (outsideEvents.length > 0 || outsideChecks.length > 0) {
    lines.push(`## Fora das seções (${outsideEvents.length} eventos, ${outsideChecks.length} checks)`);
    lines.push('');
    lines.push('Itens fora de qualquer seção não entram na contagem de pendentes.');
    lines.push('');
    for (const event of outsideEvents) {
      lines.push(`- Evento: ${escapeInline(event.name)} (\`${event.id}\`)`);
    }
    for (const item of outsideChecks) {
      lines.push(`- Check: \`${item.iconId}\` · posição (${item.x}, ${item.y})`);
    }
    lines.push('');
  }

  lines.push('## Eventos');
  lines.push('');
  const bySection = new Map();
  for (const event of board.events) {
    if (!bySection.has(event.section)) {
      bySection.set(event.section, []);
    }
    bySection.get(event.section).push(event);
  }
  for (const section of board.sections) {
    const events = bySection.get(section.title);
    if (!events || events.length === 0) {
      continue;
    }
    lines.push(`### ${escapeInline(section.title)} (${section.pending}/${section.total} pendentes)`);
    lines.push('');
    for (const event of events) {
      const status = event.pending ? 'PENDENTE' : 'ok';
      lines.push(`#### [${status}] ${escapeInline(event.name)}`);
      lines.push('');
      const fields = { ...event.fields };
      for (const [key, value] of Object.entries(fields)) {
        lines.push(`- **${key}:** \`${escapeInline(value)}\``);
      }
      lines.push(`- **id:** \`${event.id}\``);
      if (event.pending) {
        lines.push(`- **check:** \`${event.checkIds.join('`, `')}\` (distância ${event.checkDistance}px)`);
      }
      lines.push('');
    }
  }

  return `${lines.join('\n').trimEnd()}\n`;
}

async function writeOut(file, content) {
  await mkdir(path.dirname(file), { recursive: true });
  await writeFile(file, content, 'utf8');
}

function parseArgs(argv) {
  const options = { _: [] };
  for (let i = 0; i < argv.length; i += 1) {
    const token = argv[i];
    if (token.startsWith('--')) {
      const [key, inline] = token.slice(2).split('=', 2);
      if (inline !== undefined) {
        options[key] = inline;
      } else if (i + 1 < argv.length && !argv[i + 1].startsWith('--')) {
        options[key] = argv[i + 1];
        i += 1;
      } else {
        options[key] = true;
      }
    } else {
      options._.push(token);
    }
  }
  return options;
}

async function runStatus(options) {
  const board = await fetchBoard({ input: options.url || options.id, limit: 1, maxPages: 1 });
  process.stdout.write(`${JSON.stringify({ id: board.id, title: board.title, url: board.url })}\n`);
}

async function runFetch(options) {
  const board = await fetchBoard({
    input: options.url || options.id,
    limit: Number(options.limit) || DEFAULT_LIMIT,
  });
  if (options.out) {
    const content = options.format === 'md' ? renderMarkdown(board) : `${JSON.stringify(board, null, 2)}\n`;
    await writeOut(options.out, content);
  }
  if (options.format === 'md') {
    process.stdout.write(renderMarkdown(board));
  } else {
    process.stdout.write(`${JSON.stringify(board, null, 2)}\n`);
  }
}

async function runRender(options) {
  if (!options.input) {
    throw new Error('Informe --input com o JSON normalizado.');
  }
  const raw = await readFile(options.input, 'utf8');
  const board = JSON.parse(raw);
  const content = renderMarkdown(board);
  if (options.out) {
    await writeOut(options.out, content);
  }
  process.stdout.write(content);
}

async function main(argv = process.argv.slice(2)) {
  const options = parseArgs(argv);
  const command = options._[0];
  switch (command) {
    case 'id':
      process.stdout.write(`${parseBoardId(options.url || options.id)}\n`);
      break;
    case 'status':
      await runStatus(options);
      break;
    case 'fetch':
      await runFetch(options);
      break;
    case 'render':
      await runRender(options);
      break;
    case 'help':
    case undefined:
      process.stdout.write('Uso: whim-client.js <id|status|fetch|render> [opções]\n');
      break;
    default:
      throw new Error(`Comando desconhecido: ${command}`);
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  main().catch((error) => {
    process.stderr.write(`whim: ${error.message}\n`);
    process.exitCode = 1;
  });
}
