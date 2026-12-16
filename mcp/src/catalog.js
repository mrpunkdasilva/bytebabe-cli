export const commonInputSchema = (z) => ({
  args: z
    .array(z.string())
    .default([])
    .describe('Argumentos posicionais e flags do módulo, na ordem esperada pela CLI.'),
  cwd: z
    .string()
    .optional()
    .describe('Diretório de execução. Padrão: diretório atual do servidor MCP.'),
  stdin: z
    .string()
    .optional()
    .describe('Conteúdo enviado via stdin, necessário apenas para comandos que leem entrada.'),
  timeoutMs: z
    .number()
    .int()
    .min(1000)
    .max(120000)
    .default(30000)
    .describe('Tempo limite em milissegundos (1000 a 120000).'),
});

export const modules = [
  {
    name: 'hello',
    aliases: [],
    title: 'ByteBabe hello',
    description: 'Recebe uma mensagem cyberpunk aleatória. Sem argumentos.',
    examples: [[]],
  },
  {
    name: 'init',
    aliases: [],
    title: 'ByteBabe init',
    description: 'Inicializa o ambiente de desenvolvimento e instala dependências. Pode ser interativo.',
    examples: [[]],
  },
  {
    name: 'alias',
    aliases: [],
    title: 'ByteBabe alias',
    description: 'Gerencia aliases: add, remove, list, template, backup e analyze.',
    examples: [['list'], ['add', 'bb', 'bytebabe'], ['analyze', '--detailed']],
  },
  {
    name: 'frontend',
    aliases: [],
    title: 'ByteBabe frontend',
    description: 'Ferramentas de frontend: setup, new, add, generate, install, test, build e serve.',
    examples: [['setup'], ['new', 'my-app'], ['generate', 'component', 'Button']],
  },
  {
    name: 'backend',
    aliases: [],
    title: 'ByteBabe backend',
    description: 'Ferramentas de backend: setup, install e list.',
    examples: [['list'], ['install', 'node']],
  },
  {
    name: 'spring',
    aliases: [],
    title: 'ByteBabe spring',
    description: 'Spring Boot: new, generate, template, dependency, profile, config, run, build, docs, docker, security, monitor e deploy.',
    examples: [['generate', 'crud', 'User'], ['run']],
  },
  {
    name: 'servers',
    aliases: [],
    title: 'ByteBabe servers',
    description: 'Servidores web: up, down, status e setup (Docker Compose para httpd/nginx).',
    examples: [['status'], ['up', 'nginx']],
  },
  {
    name: 'db',
    aliases: [],
    title: 'ByteBabe database',
    description: 'Bancos de dados: setup, install, start/up, stop/down, status, log e backup.',
    examples: [['status'], ['start', 'postgres']],
  },
  {
    name: 'datavision',
    aliases: ['dv'],
    title: 'ByteBabe datavision',
    description: 'Gerenciador de bancos: connect, add, list, edit, remove, import e export.',
    examples: [['list'], ['connect', 'local-pg']],
  },
  {
    name: 'edit',
    aliases: ['byteedit'],
    title: 'ByteBabe byteedit',
    description: 'Abre o editor interativo de arquivos de configuração. Requer terminal.',
    examples: [[]],
  },
  {
    name: 'ide',
    aliases: [],
    title: 'ByteBabe IDE',
    description: 'IDEs: install, vscode, intellij, run, status e list.',
    examples: [['status'], ['install', 'vscode']],
  },
  {
    name: 'devtools',
    aliases: ['dev'],
    title: 'ByteBabe devtools',
    description: 'Ferramentas de desenvolvimento: terminal, database, browser, api e docker.',
    examples: [['api'], ['terminal', 'atuin']],
  },
  {
    name: 'docker',
    aliases: [],
    title: 'ByteBabe docker',
    description: 'Docker: containers, images, volumes, networks, compose, clean e stats.',
    examples: [['stats'], ['containers'], ['clean']],
  },
  {
    name: 'prime',
    aliases: ['pm'],
    title: 'ByteBabe prime',
    description: 'Gestão do sistema: install, upgrade, remove, scan, firewall, clean, backup, network, stats e sysinfo.',
    examples: [['sysinfo'], ['scan']],
  },
  {
    name: 'gh',
    aliases: ['github'],
    title: 'ByteBabe GitHub',
    description: 'GitHub: clone, create, commit, push, pull, branch, checkout, pr, prs, merge, issues, release e status.',
    examples: [['status'], ['prs']],
  },
  {
    name: 'azure',
    aliases: ['ado', 'az', 'azdo', 'azuredevops'],
    title: 'ByteBabe Azure DevOps',
    description: 'Azure DevOps: setup, install, pr, prs, merge, branches, tags, projects e project.',
    examples: [['prs'], ['branches', 'my-repo']],
  },
  {
    name: 'sonar',
    aliases: ['sq', 'sonarqube'],
    title: 'ByteBabe SonarQube',
    description: 'SonarQube: login, overview, issues, show, rule, rules, metrics, gate e hotspots. overview abre uma TUI.',
    examples: [['issues'], ['metrics']],
  },
  {
    name: 'agent',
    aliases: [],
    title: 'ByteBabe agent',
    description: 'Knowledge pack de IA (.bytebabe/): init, update, status, remove e help.',
    examples: [['status'], ['init']],
  },
  {
    name: 'flux',
    aliases: [],
    title: 'ByteBabe flux',
    description: 'Cliente HTTP: get, post, put, delete e server. Use stdin ou argumentos para o corpo da requisição.',
    examples: [['get', 'https://api.github.com/zen'], ['post', 'http://localhost:8000/items', '{"name":"x"}', '--header', 'Content-Type: application/json']],
  },
  {
    name: 'whim',
    aliases: [],
    title: 'ByteBabe whim',
    description: 'Mapa de taqueamento do Whimsical: status, use, list, show, prompt e help. Requer autenticação MCP.',
    examples: [['status'], ['list'], ['prompt', '--out', '.bytebabe/whim/taqueamentos.md']],
  },
  {
    name: 'ship',
    aliases: [],
    title: 'ByteBabe ship',
    description: 'Prepara a entrega: detecta stack, varre segredos, roda checks, gera draft de PR e opcionalmente faz commit/push/PR.',
    examples: [['--dry-run'], ['--check', 'smoke:npm run smoke'], ['--commit', '--push', '--pr', '--yes']],
  },
  {
    name: 'doctor',
    aliases: [],
    title: 'ByteBabe doctor',
    description: 'Diagnostica ambiente, Git, projeto, Docker, auth, portas e MCP; --fix corrige apenas permissões seguras.',
    examples: [['--help'], ['--only', 'sistema'], ['--fix', '--only', 'cli'], ['--json']],
  },
];

export const specialTools = [
  {
    name: 'help',
    title: 'ByteBabe help',
    description: 'Lista todos os comandos e aliases disponíveis na CLI.',
    examples: [[]],
    readOnly: true,
  },
  {
    name: 'version',
    title: 'ByteBabe version',
    description: 'Mostra a versão da CLI, sistema operacional, shell e uptime.',
    examples: [[]],
    readOnly: true,
  },
];

export function buildCatalog(z) {
  const all = [
    ...modules.map((module) => ({
      ...module,
      readOnly: ['hello', 'version', 'help'].includes(module.name),
    })),
    ...specialTools,
  ];

  return all.map((module) => ({
    ...module,
    toolName: `bytebabe_${module.name}`,
    inputSchema: commonInputSchema(z),
  }));
}

export function resolveCommand(name) {
  const requested = String(name || '').trim();
  for (const module of modules) {
    if (requested === module.name || module.aliases.includes(requested)) {
      return module.name;
    }
  }
  if (requested === 'help' || requested === 'version') {
    return requested;
  }
  return null;
}
