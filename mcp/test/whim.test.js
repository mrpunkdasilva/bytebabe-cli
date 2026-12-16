import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import {
  parseBoardId,
  parseRow,
  splitBoardText,
  cleanAnnotations,
  cleanSectionTitle,
  parseFields,
  isEventSpec,
  isRedCheck,
  normalizeBoard,
  renderMarkdown,
} from '../src/whim-client.js';

const here = path.dirname(fileURLToPath(import.meta.url));
const fixture = await readFile(path.join(here, 'fixtures', 'whim-board.txt'), 'utf8');

test('parseBoardId accepts ids and Whimsical urls', () => {
  assert.equal(parseBoardId('MseQPFsBQHximsFCUcgXw8'), 'MseQPFsBQHximsFCUcgXw8');
  assert.equal(
    parseBoardId('https://whimsical.com/mutant753/b2x-app-suporte-recarga-5-0-2-nivel-v2-MseQPFsBQHximsFCUcgXw8'),
    'MseQPFsBQHximsFCUcgXw8',
  );
  assert.equal(parseBoardId('https://whimsical.com/boards/AbCdEf123456?x=1'), 'AbCdEf123456');
  assert.throws(() => parseBoardId(''), /Informe/);
});

test('parseRow keeps commas inside the text column', () => {
  const row = parseRow('shape:rect,ID1,SEC1,1,2,3,4,Red,false,event: interaction, screenName: /a,b');
  assert.equal(row.id, 'ID1');
  assert.equal(row.type, 'shape:rect');
  assert.equal(row.x, 1);
  assert.equal(row.text, 'event: interaction, screenName: /a,b');
});

test('splitBoardText reads rows and the next cursor', () => {
  const parsed = splitBoardText(fixture);
  assert.equal(parsed.rows.length, 7);
  assert.equal(parsed.next.cursor, 'abc');
  assert.equal(parsed.next.limit, 8);
  assert.equal(parsed.rows[0].type, 'section');
});

test('annotation and section helpers clean tool output', () => {
  assert.equal(
    cleanAnnotations('Sucesso [frameType: plain] [section: true] [deco: "fill"] [clipContent: false]'),
    'Sucesso',
  );
  assert.equal(cleanSectionTitle('Seção Teste (10 elements) [deco: "fill"]'), 'Seção Teste');
  assert.equal(cleanAnnotations('event: x, y [props: {"deco":"fill"}]'), 'event: x, y');
});

test('parseFields keeps placeholders and ignores example tokens', () => {
  const fields = parseFields(
    'event: interaction screenName: /home origin_nv: [origem] event_plan_type: [pre|pos|fixa] '
    + 'info_detail: valor ex: teste url: https://x.test/a',
  );
  assert.equal(fields.event, 'interaction');
  assert.equal(fields.screenName, '/home');
  assert.equal(fields.origin_nv, '[origem]');
  assert.equal(fields.event_plan_type, '[pre|pos|fixa]');
  assert.equal(fields.info_detail, 'valor ex: teste');
  assert.equal(fields.url, 'https://x.test/a');
  assert.equal(fields.ex, undefined);
});

test('event and red check detection follow the board convention', () => {
  const event = parseRow('shape:rect,E1,SEC1,0,0,10,10,Slate,false,event: interaction screenName: /x');
  const check = parseRow(
    'icon,I1,SEC1,0,0,10,10,Red,false,[props: {"deco":"fill","icon_name":"check-circle-08"}]',
  );
  const green = parseRow(
    'icon,I2,SEC1,0,0,10,10,Green,false,[props: {"deco":"fill","icon_name":"check-circle-08"}]',
  );
  assert.equal(isEventSpec(event), true);
  assert.equal(isRedCheck(check), true);
  assert.equal(isRedCheck(green), false);
});

test('normalizeBoard associates red checks with the nearest event in the section', () => {
  const parsed = splitBoardText(fixture);
  const sectionRows = parsed.rows.filter((row) => row.type === 'section');
  const board = normalizeBoard({
    boardId: 'BOARDID123',
    title: 'Teste',
    url: 'https://whimsical.com/BOARDID123',
    rows: parsed.rows,
    sectionRows,
    meta: { pages: 1 },
  });

  assert.equal(board.events.length, 2);
  assert.equal(board.pending.length, 1);
  assert.equal(board.pending[0].id, 'E1');
  assert.equal(board.checks.length, 1);
  assert.equal(board.unmatched.length, 0);
  assert.equal(board.outsideChecks.length, 1);
  assert.equal(board.outsideEvents.length, 1);
  assert.equal(board.sections[0].title, 'Seção Teste');

  const markdown = renderMarkdown(board);
  assert.match(markdown, /# Taqueamentos · Teste/);
  assert.match(markdown, /## Pendentes \(1\)/);
  assert.match(markdown, /\[PENDENTE\] clique_botao_\[tipo\]/);
  assert.match(markdown, /Fora das seções \(1 eventos, 1 checks\)/);
});
