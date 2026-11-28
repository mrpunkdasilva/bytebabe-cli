import { spawn } from 'node:child_process';
import { stat } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const ANSI_PATTERN = /\u001B(?:\[[0-?]*[ -/]*[@-~]|\][^\u0007]*(?:\u0007|\u001B\\))/g;
const MAX_OUTPUT_BYTES = 512 * 1024;
const KILL_GRACE_MS = 2000;

export function resolveBytebabeBin() {
  if (process.env.BYTEBABE_BIN) {
    return path.resolve(process.env.BYTEBABE_BIN);
  }
  const srcDir = path.dirname(fileURLToPath(import.meta.url));
  return path.resolve(srcDir, '..', '..', 'bin', 'bytebabe');
}

function validateArg(value, label) {
  if (typeof value !== 'string') {
    throw new Error(`${label} deve ser uma string.`);
  }
  if (value.includes('\0')) {
    throw new Error(`${label} não pode conter caracteres NUL.`);
  }
}

export async function resolveCwd(cwd) {
  if (cwd === undefined || cwd === null || cwd === '') {
    return process.cwd();
  }
  validateArg(cwd, 'cwd');
  const resolved = path.resolve(cwd);
  try {
    const info = await stat(resolved);
    if (!info.isDirectory()) {
      throw new Error(`cwd não é um diretório: ${resolved}`);
    }
  } catch (error) {
    if (error.code === 'ENOENT') {
      throw new Error(`Diretório inexistente: ${resolved}`);
    }
    throw error;
  }
  return resolved;
}

async function collect(stream, target, signal) {
  for await (const chunk of stream) {
    if (signal.truncated) continue;
    if (target.length + chunk.length > MAX_OUTPUT_BYTES) {
      target.push(chunk.subarray(0, Math.max(0, MAX_OUTPUT_BYTES - target.length)));
      signal.truncated = true;
    } else {
      target.push(chunk);
    }
  }
}

function stripAnsi(value) {
  return value.replace(ANSI_PATTERN, '');
}

function formatResult({ exitCode, signal, stdout, stderr, truncated, timedOut }) {
  const sections = [];
  const status = timedOut ? 'tempo limite excedido' : signal ? `sinal ${signal}` : `código ${exitCode}`;
  sections.push(`ByteBabe finalizou com ${status}.`);

  if (stdout.trim()) {
    sections.push(`--- stdout ---\n${stdout.trimEnd()}`);
  }
  if (stderr.trim()) {
    sections.push(`--- stderr ---\n${stderr.trimEnd()}`);
  }
  if (!stdout.trim() && !stderr.trim()) {
    sections.push('(sem saída)');
  }
  if (truncated) {
    sections.push(`Saída truncada em ${MAX_OUTPUT_BYTES} bytes.`);
  }
  if (timedOut) {
    sections.push('Dica: aumente timeoutMs ou use um comando não interativo.');
  }

  return sections.join('\n\n');
}

export async function runCli({ command, args = [], cwd, stdin = '', timeoutMs = 30000 }) {
  validateArg(command, 'command');
  if (!Array.isArray(args)) {
    throw new Error('args deve ser um array de strings.');
  }
  args.forEach((arg, index) => validateArg(arg, `args[${index}]`));

  const bin = resolveBytebabeBin();
  const child = spawn(bin, [command, ...args], {
    cwd: await resolveCwd(cwd),
    shell: false,
    stdio: ['pipe', 'pipe', 'pipe'],
    env: process.env,
  });

  const stdoutChunks = [];
  const stderrChunks = [];
  const limit = { truncated: false };
  let timedOut = false;

  const stdoutPromise = collect(child.stdout, stdoutChunks, limit);
  const stderrPromise = collect(child.stderr, stderrChunks, limit);

  const timer = setTimeout(() => {
    timedOut = true;
    child.kill('SIGTERM');
    setTimeout(() => child.kill('SIGKILL'), KILL_GRACE_MS).unref();
  }, timeoutMs);

  if (stdin) {
    child.stdin.on('error', () => {});
    child.stdin.end(stdin);
  } else {
    child.stdin.end();
  }

  const outcome = await new Promise((resolve) => {
    child.on('error', (error) => resolve({ error }));
    child.on('close', (exitCode, signal) => resolve({ exitCode, signal }));
  });

  clearTimeout(timer);
  await Promise.all([stdoutPromise, stderrPromise]);

  if (outcome.error) {
    throw new Error(`Falha ao executar ${bin}: ${outcome.error.message}`);
  }

  const text = formatResult({
    exitCode: outcome.exitCode,
    signal: outcome.signal,
    stdout: stripAnsi(Buffer.concat(stdoutChunks).toString('utf8')),
    stderr: stripAnsi(Buffer.concat(stderrChunks).toString('utf8')),
    truncated: limit.truncated,
    timedOut,
  });

  return {
    text,
    exitCode: outcome.exitCode,
    timedOut,
    isError: timedOut || outcome.exitCode !== 0,
  };
}
