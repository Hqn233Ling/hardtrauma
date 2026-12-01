// 分层契约审查（数据 / 逻辑拆分后的机器护栏）
// 契约说明见 doc/architecture.md；本脚本把其中「可机械判定」的 7 条规则固化。
//
// 用法：
//   node tools/check-layers.mjs            检查整套包
//   node tools/check-layers.mjs --selftest 先跑内置样例（正反例），再跑整套包
// 退出码 0 = 全部通过，1 = 有违规（或自测失败）。
//
// ⚠️ 本脚本的自测不是可选项：分层规则最容易写成「恒真」——比如路径匹配写错，
//    于是每个文件都归到未知层、所有规则都不触发，脚本照样打印 OK。
//    自测里既有必须报错的样例，也有必须放行的样例（正反都验）。

import { readdirSync, readFileSync, statSync } from 'node:fs';
import { join, relative, sep, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
const ROOT = join(HERE, '..');
const FN_DIR = join(ROOT, 'data', 'hardtrauma', 'function');
const ADV_DIR = join(ROOT, 'data', 'hardtrauma', 'advancement');

const LAYERS = ['core', 'event', 'state', 'action', 'view'];

// ── 规则定义（纯函数：输入一条记录，输出违规说明或 null）────────────────

// 写状态类命令白名单的反面：view 层只许出现读与显示
const WRITE_CMD = new RegExp(
  [
    'scoreboard players (set|add|remove|operation|reset|enable|get)',
    'attribute \\S+ modifier (add|remove)',
    '\\btag \\S+ (add|remove)',
    '\\bitem (modify|replace|give)',
    '\\bdata (modify|merge|remove)',
    '\\beffect (give|clear)',
    '\\bloot (give|spawn|insert|replace)',
    '\\badvancement (grant|revoke)',
    '\\b(summon|setblock|fill|kill|damage|ride|tp|teleport) ',
    '\\breturn run ',
  ].join('|'),
);
WRITE_CMD.lastIndex = 0;

const WRITE_CMD_ANY = new RegExp(WRITE_CMD.source);

// 物品增减：只允许 action 层（与首入发书那一个白名单文件）
const ITEM_CMD = /\bitem (modify|replace)|\bloot (give|spawn|insert|replace)/;
const ITEM_ALLOW = new Set(['core/player/first_join']);

// 记分项创建 / 删除：只允许 core 层（load / unload 登记）
const OBJ_CMD = /scoreboard objectives (add|remove)/;

export function checkRecords(records, advancements) {
  const problems = [];

  for (const r of records) {
    const { id, layer } = r;
    const cmds = r.commands;

    // L1 view 只读
    if (layer === 'view') {
      for (const c of cmds) {
        if (WRITE_CMD_ANY.test(c)) problems.push(`[L1 view 只读] ${id}: ${c}`);
      }
    }

    // L2 state / event 不得调用 action（状态与事件都不许反向驱动道具结算）
    if (layer === 'state' || layer === 'event') {
      for (const c of cmds) {
        const m = c.match(/\bfunction\s+hardtrauma:(action\/\S+)/);
        if (m) problems.push(`[L2 依赖方向] ${id} → ${m[1]}（${layer} 不得调用 action）`);
      }
    }

    // L3 core 除调度器（tick / second）外不得调用 event
    if (layer === 'core' && id !== 'core/tick' && id !== 'core/second') {
      for (const c of cmds) {
        const m = c.match(/\bfunction\s+hardtrauma:(event\/\S+)/);
        if (m) problems.push(`[L3 引擎边界] ${id} → ${m[1]}（event 只能由进度触发）`);
      }
    }

    // L4 物品增减只允许 action 层
    if (layer !== 'action' && !ITEM_ALLOW.has(id)) {
      for (const c of cmds) {
        if (ITEM_CMD.test(c) && !/^dialog clear/.test(c)) {
          problems.push(`[L4 物品层] ${id}: ${c}`);
        }
      }
    }

    // L8 效果层无播报：state/<域>/effect* 是「可换人的纯效果」，不许出现文字与音效
    //   效果与表现分离后，才能把 @s 换成目标（互相救治的前提）
    if (/^state\/[^/]+\/effect(\.|_|$)/.test(id)) {
      for (const c of cmds) {
        if (/^\s*(tellraw|playsound)\b/.test(c) || /\btellraw\b|\bplaysound\b|\btitle @\S* actionbar\b/.test(c)) {
          problems.push(`[L8 效果层播报] ${id}: ${c}`);
        }
      }
    }

    // L5 记分项增删只允许 core 层
    if (layer !== 'core') {
      for (const c of cmds) {
        if (OBJ_CMD.test(c)) problems.push(`[L5 记分项登记] ${id}: ${c}`);
      }
    }
  }

  // L6 进度奖励函数只能落在 event / action / core/player
  for (const [file, fn] of advancements) {
    const ok =
      fn.startsWith('event/') || fn.startsWith('action/') || fn.startsWith('core/player/');
    if (!ok) problems.push(`[L6 进度目标层] ${file}: rewards.function = ${fn}`);
  }

  return problems;
}

// ── 真包扫描 ────────────────────────────────────────────────────────────

function walk(dir, out = []) {
  for (const name of readdirSync(dir)) {
    const p = join(dir, name);
    if (statSync(p).isDirectory()) walk(p, out);
    else if (p.endsWith('.mcfunction')) out.push(p);
  }
  return out;
}

function commands(file) {
  return readFileSync(file, 'utf8')
    .split('\n')
    .map((l) => l.trim())
    .filter((l) => l && !l.startsWith('#'))
    .map((l) => l.replace(/^\$/, ''));
}

function collect() {
  const records = [];
  const strayTop = [];
  for (const name of readdirSync(FN_DIR)) {
    const p = join(FN_DIR, name);
    if (!statSync(p).isDirectory()) {
      if (name.endsWith('.mcfunction')) strayTop.push(name);
      continue;
    }
    if (!LAYERS.includes(name)) strayTop.push(name + '/');
  }
  for (const file of walk(FN_DIR)) {
    const id = relative(FN_DIR, file).split(sep).join('/').replace(/\.mcfunction$/, '');
    const layer = id.split('/')[0];
    records.push({ id, layer, commands: commands(file) });
  }
  const advancements = [];
  for (const file of walkJson(ADV_DIR)) {
    const rel = relative(ADV_DIR, file).split(sep).join('/');
    let json;
    try {
      json = JSON.parse(readFileSync(file, 'utf8'));
    } catch {
      continue; // JSON 语法由 JSON.parse 全树检查负责
    }
    const fn = json?.rewards?.function;
    if (typeof fn === 'string' && fn.startsWith('hardtrauma:')) {
      advancements.push([rel, fn.slice('hardtrauma:'.length)]);
    }
  }
  return { records, advancements, strayTop };
}

function walkJson(dir, out = []) {
  for (const name of readdirSync(dir)) {
    const p = join(dir, name);
    if (statSync(p).isDirectory()) walkJson(p, out);
    else if (p.endsWith('.json')) out.push(p);
  }
  return out;
}

// ── 自测 ────────────────────────────────────────────────────────────────

function selftest() {
  const R = (id, commands) => ({ id, layer: id.split('/')[0], commands });
  const cases = [
    // 必须报错
    [R('view/x', ['scoreboard players set @s ht.pain 10']), 'L1', true],
    [R('view/x', ['tag @s remove ht.hemo']), 'L1', true],
    [R('state/x', ['function hardtrauma:action/item/bandage/apply']), 'L2', true],
    [R('event/x', ['function hardtrauma:action/item/use_bandage']), 'L2', true],
    [R('core/recalc/x', ['function hardtrauma:event/hurt/lac/upper/light']), 'L3', true],
    [R('state/x', ['loot give @s loot hardtrauma:items/bandage']), 'L4', true],
    [R('state/x', ['item modify entity @s weapon.mainhand {function:"set_count",count:-1,add:true}']), 'L4', true],
    [R('state/x', ['scoreboard objectives add ht.foo dummy']), 'L5', true],
    // 必须放行
    [R('view/x', ['tellraw @s [{"text":"ok"}]']), 'L1', false],
    [R('view/x', ['execute if score @s ht.pain matches 1.. run tellraw @s {"text":"x"}']), 'L1', false],
    [R('core/tick', ['function hardtrauma:event/hurt/lac/upper/light']), 'L3', false],
    [R('core/second', ['function hardtrauma:state/bleed/derive']), 'L3', false],
    [R('core/recalc/x', ['function hardtrauma:state/pain/recalc']), 'L3', false],
    [R('action/item/use_x', ['loot give @s loot hardtrauma:items/bandage']), 'L4', false],
    [R('core/player/first_join', ['loot give @s loot hardtrauma:items/intro_book']), 'L4', false],
    [R('core/load', ['scoreboard objectives add ht.pain dummy']), 'L5', false],
    [R('state/x', ['function hardtrauma:state/bleed/derive']), 'L2', false],
    // L8 效果层：必须报错 / 必须放行
    [R('state/bandage/effect', ['tellraw @s {"text":"x"}']), 'L8', true],
    [R('state/bandage/effect', ['playsound minecraft:block.wool.place player @s ~ ~ ~ 1 1']), 'L8', true],
    [R('state/bandage/effect', ['execute as @a run title @s actionbar {"text":"x"}']), 'L8', true],
    [R('state/bandage/effect', ['scoreboard players set @s ht.pain 0']), 'L8', false],
    [R('state/bandage/effect', ['function hardtrauma:state/bleed/derive']), 'L8', false],
    [R('state/tq/apply', ['tellraw @s {"text":"x"}']), 'L8', false],
  ];
  const advs = [
    ['ok.json', 'event/hurt/lac/upper/light'],
    ['ok2.json', 'action/item/use_bandage'],
    ['ok3.json', 'core/player/first_join'],
    ['bad.json', 'state/hurt/ts/lac/heavy'],
  ];
  let failed = 0;
  for (const [rec, rule, shouldFail] of cases) {
    const problems = checkRecords([rec], []);
    const hit = problems.some((p) => p.startsWith('[' + rule));
    if (hit !== shouldFail) {
      failed++;
      console.log(`  ✗ 自测失败 ${rec.id} [${rule}] 期望${shouldFail ? '报错' : '放行'}，实际${hit ? '报错' : '放行'}`);
    }
  }
  const l6 = checkRecords([], advs).filter((p) => p.startsWith('[L6'));
  if (l6.length !== 1 || !l6[0].includes('bad.json')) {
    failed++;
    console.log('  ✗ 自测失败 L6：应只报 bad.json 一条，实际 ' + JSON.stringify(l6));
  }
  console.log(failed === 0 ? '自测通过（' + cases.length + ' + 1 条样例）' : `自测失败 ${failed} 条`);
  return failed === 0;
}

// ── 主流程 ──────────────────────────────────────────────────────────────

if (process.argv.includes('--selftest')) {
  if (!selftest()) process.exit(1);
}

const { records, advancements, strayTop } = collect();
const problems = checkRecords(records, advancements);

for (const s of strayTop) problems.push(`[L7 分层完整性] function/ 下出现未分层的条目: ${s}`);

console.log(`扫描函数 ${records.length} 个，进度奖励 ${advancements.length} 个`);
if (problems.length === 0) {
  console.log('OK - 分层规则全部通过');
  process.exit(0);
}
for (const p of problems) console.log('  ' + p);
console.log(`问题 ${problems.length} 项`);
process.exit(1);
