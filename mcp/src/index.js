#!/usr/bin/env node

import { McpServer } from '@modelcontextprotocol/sdk/server/mcp.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import { pathToFileURL } from 'node:url';
import { z } from 'zod';
import { buildCatalog, commonInputSchema, resolveCommand } from './catalog.js';
import { runCli } from './runner.js';

const SERVER_VERSION = '1.7.0';
const catalog = buildCatalog(z);

function success(result) {
  return {
    content: [{ type: 'text', text: result.text }],
    isError: result.isError,
  };
}

function failure(error) {
  return {
    content: [{ type: 'text', text: `Erro: ${error.message}` }],
    isError: true,
  };
}

async function execute(options) {
  try {
    return success(await runCli(options));
  } catch (error) {
    return failure(error);
  }
}

export function createServer() {
  const server = new McpServer({
    name: 'bytebabe-mcp',
    version: SERVER_VERSION,
  });

  for (const module of catalog) {
    const examples = module.examples
      .map((example) => `bytebabe ${module.name}${example.length ? ` ${example.join(' ')}` : ''}`)
      .join('\n');
    const cliCommand = module.name === 'version' ? '--version' : module.name;

    server.registerTool(
      module.toolName,
      {
        title: module.title,
        description: `${module.description}\n\nExemplos:\n${examples}`,
        inputSchema: module.inputSchema,
        annotations: {
          readOnlyHint: module.readOnly,
          destructiveHint: !module.readOnly,
          openWorldHint: true,
        },
      },
      ({ args, cwd, stdin, timeoutMs }) =>
        execute({ command: cliCommand, args, cwd, stdin, timeoutMs }),
    );
  }

  server.registerTool(
    'bytebabe_run',
    {
      title: 'ByteBabe run',
      description:
        'Executa qualquer módulo da CLI pelo nome canônico ou alias, com argumentos arbitrários. ' +
        'Prefira as ferramentas bytebabe_<modulo> quando o módulo estiver disponível.',
      inputSchema: {
        command: z
          .string()
          .describe('Nome do módulo ou alias (ex.: docker, pm, ado, flux).'),
        ...commonInputSchema(z),
      },
      annotations: {
        readOnlyHint: false,
        destructiveHint: true,
        openWorldHint: true,
      },
    },
    ({ command, args, cwd, stdin, timeoutMs }) => {
      const resolved = resolveCommand(command);
      if (!resolved) {
        return failure(new Error(`Módulo desconhecido: ${command}`));
      }
      const cliCommand = resolved === 'version' ? '--version' : resolved;
      return execute({ command: cliCommand, args, cwd, stdin, timeoutMs });
    },
  );

  server.registerResource(
    'bytebabe-modules',
    'bytebabe://modules',
    {
      title: 'Módulos do ByteBabe',
      description: 'Catálogo de módulos, aliases e exemplos disponíveis via MCP.',
      mimeType: 'application/json',
    },
    async (uri) => ({
      contents: [
        {
          uri: uri.href,
          mimeType: 'application/json',
          text: JSON.stringify(
            catalog.map(({ toolName, name, aliases, description, examples, readOnly }) => ({
              toolName,
              name,
              aliases,
              description,
              examples,
              readOnly,
            })),
            null,
            2,
          ),
        },
      ],
    }),
  );

  return server;
}

export async function main() {
  const server = createServer();
  await server.connect(new StdioServerTransport());
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  main().catch((error) => {
    process.stderr.write(`Falha ao iniciar bytebabe-mcp: ${error.stack || error.message}\n`);
    process.exitCode = 1;
  });
}
