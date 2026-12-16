import { after, before, test } from 'node:test';
import assert from 'node:assert/strict';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { Client } from '@modelcontextprotocol/sdk/client/index.js';
import { StdioClientTransport } from '@modelcontextprotocol/sdk/client/stdio.js';

const serverPath = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', 'src', 'index.js');
let client;

before(async () => {
  const transport = new StdioClientTransport({
    command: process.execPath,
    args: [serverPath],
  });
  client = new Client({ name: 'bytebabe-mcp-test', version: '1.0.0' });
  await client.connect(transport);
});

after(async () => {
  await client?.close();
});

test('expõe uma ferramenta para cada módulo da CLI', async () => {
  const { tools } = await client.listTools();
  const names = tools.map((tool) => tool.name);

  for (const name of [
    'bytebabe_hello',
    'bytebabe_init',
    'bytebabe_alias',
    'bytebabe_frontend',
    'bytebabe_backend',
    'bytebabe_spring',
    'bytebabe_servers',
    'bytebabe_db',
    'bytebabe_datavision',
    'bytebabe_edit',
    'bytebabe_ide',
    'bytebabe_devtools',
    'bytebabe_docker',
    'bytebabe_prime',
    'bytebabe_gh',
    'bytebabe_azure',
    'bytebabe_sonar',
    'bytebabe_agent',
    'bytebabe_flux',
    'bytebabe_whim',
    'bytebabe_help',
    'bytebabe_version',
    'bytebabe_run',
  ]) {
    assert.ok(names.includes(name), `tool ausente: ${name}`);
  }
});

test('bytebabe_version executa a CLI e remove ANSI', async () => {
  const result = await client.callTool({ name: 'bytebabe_version', arguments: {} });
  assert.equal(result.isError, false);
  const text = result.content[0].text;
  assert.match(text, /BYTEBABE CLI v\d+\.\d+\.\d+/);
  assert.doesNotMatch(text, /\u001B\[/);
});

test('bytebabe_hello executa com código zero', async () => {
  const result = await client.callTool({ name: 'bytebabe_hello', arguments: {} });
  assert.equal(result.isError, false);
  assert.match(result.content[0].text, /código 0/);
});

test('bytebabe_whim status executa sem rede', async () => {
  const result = await client.callTool({
    name: 'bytebabe_whim',
    arguments: { args: ['status'], timeoutMs: 15000 },
  });
  assert.equal(result.isError, false);
  assert.match(result.content[0].text, /Dependências/);
  assert.doesNotMatch(result.content[0].text, /\u001B\[/);
});

test('bytebabe_run aceita aliases e rejeita nomes arbitrários', async () => {
  const ok = await client.callTool({
    name: 'bytebabe_run',
    arguments: { command: 'pm', args: ['sysinfo'], timeoutMs: 15000 },
  });
  assert.equal(ok.isError, false);

  const bad = await client.callTool({
    name: 'bytebabe_run',
    arguments: { command: 'hello; echo pwned', args: [] },
  });
  assert.equal(bad.isError, true);
  assert.match(bad.content[0].text, /Módulo desconhecido/);
});

test('expõe o catálogo como recurso MCP', async () => {
  const { resources } = await client.listResources();
  assert.ok(resources.some((resource) => resource.uri === 'bytebabe://modules'));

  const response = await client.readResource({ uri: 'bytebabe://modules' });
  const catalog = JSON.parse(response.contents[0].text);
  assert.ok(catalog.some((module) => module.aliases.includes('pm')));
  assert.ok(catalog.some((module) => module.aliases.includes('ado')));
});
