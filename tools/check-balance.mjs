// 数值配置与命令形态审查（core/config 是记分板数值的唯一来源）
// 契约见 doc/architecture.md §七。六条规则：
//   B1 逻辑层引用的 `#名字 ht.cfg` 必须在 core/config 里有定义
//   B2 core/config 里定义的每个名字都必须被引用（防死配置）
//   B3 除 core/config 外，任何函数不得对 ht.cfg 赋值（唯一写入口）
//   B4 宏参数里传的 holder（amt:"#g.*"）也必须已定义
//   B5 不得把比较运算写进 matches（`matches >=` 是非法语法，真踩过）
//   B6 `scoreboard players operation` 后必须紧跟目标（@ 或 #），且一行不得出现两条 scoreboard 命令
//   B7 同一个分数不得写「unless >= 下界 unless <= 上界」：那是「同时小于下界且大于上界」= 永远为假
//      （止血钳的移动解除就栽在这里，写错后整条判定静默失效）
//   B8 `if score X obj < 数值>` 是非法语法（比较必须两边都是分数），要用 `matches ..-1` / `matches 1..`
//      写错同样会让「整个函数加载失败」
//   B9 松动/扯松的播报必须由「本次真的掷中」触发：
//      `if score #roll <= 阈值 unless entity @s[tag=ht.splint.*]` 在没有绑夹板时也成立（#roll 停在 0），
//      于是空手挨打也会报「夹板被震松」。改用临时标记 ht.loosen 传递这一掷的结果。
//   B10 调度器（core/tick、core/second）里 `execute as @a … run function` 若漏了 `at @s`，
//      被调函数里的 `~ ~ ~` 会落在「调用者的位置」（服务器坐标 / 世界原点），
//      于是 playsound、particle 都在原点播放 —— 玩家自己的心跳自然听不见。
//      （批量改写时真踩过：整行被拼成 `operation scoreboard players remove @s …`，服务端加载直接失败）
//
// 用法：
//   node tools/check-balance.mjs            检查
//   node tools/check-balance.mjs --selftest 先跑内置正反样例，再检查
// 退出码 0 = 通过，1 = 有违规（或自测失败）。

import { readdirSync, readFileSync, statSync, existsSync } from 'node:fs';
import { join, relative, sep, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
const ROOT = join(HERE, '..');
const FN_DIR = join(ROOT, 'data', 'hardtrauma', 'function');
const CONFIG = join(FN_DIR, 'core', 'config.mcfunction');

const REF = /#([A-Za-z0-9_.]+) ht\.cfg/g;
const DEF = /^scoreboard players set #([A-Za-z0-9_.]+) ht\.cfg -?\d+$/;
const WRITE = /scoreboard players (set|add|remove|operation) #([A-Za-z0-9_.]+) ht\.cfg/;
const MACRO_ARG = /amt:"#([A-Za-z0-9_.]+)"/g;
const BAD_MATCHES = /\bmatches\s*(>=|<=|>|<)/;
// operation 的目标必须立刻出现（@ 选择器或 # 假玩家），否则就是把命令拼坏了
const BAD_LITERAL_COMPARE = /execute (?:if|unless) score \S+ \S+ (?:<|>|<=|>=) -?\d+/;
// B14 台词库里的文本会被宏拼进命令 JSON：不许出现 ASCII 双引号与反斜杠
const VOICE_LIB = join(ROOT, 'data', 'hardtrauma', 'function', 'core', 'voice', 'library.mcfunction');

const BAD_LOOSEN = /if score #roll ht\.const <= #p\.loosen ht\.cfg unless entity @s\[tag=ht\.(?:stop|splint)\./;

const BAD_INVERTED = /unless score (\S+) (\S+) >= \S+ \S+ unless score \1 \2 <= \S+/;

const BAD_OPERATION = /scoreboard players operation (?!@|#)/;
// 一行里出现两次 scoreboard players：几乎总是拼接事故
const DOUBLE_SCOREBOARD = /scoreboard players/gi;

export function audit(defs, refs, writers, macroArgs, badLines = [], syntaxLines = []) {
  const problems = [];
  for (const [holder, where] of refs) {
    if (!defs.has(holder)) problems.push(`[B1 未定义] #${holder} 被 ${where} 引用，但 core/config 没有定义`);
  }
  const used = new Set([...refs.map(([h]) => h), ...macroArgs.map(([h]) => h)]);
  for (const holder of defs) {
    if (!used.has(holder)) problems.push(`[B2 死配置] core/config 定义了 #${holder}，但没有任何逻辑引用它`);
  }
  for (const [holder, where] of writers) {
    problems.push(`[B3 多处写配置] ${where} 改写了 #${holder}（只有 core/config 可以写 ht.cfg）`);
  }
  for (const [holder, where] of macroArgs) {
    if (!defs.has(holder)) problems.push(`[B4 宏参数未定义] ${where} 传入 #${holder}，但 core/config 没有定义`);
  }
  for (const [line, where] of badLines) {
    if (BAD_MATCHES.test(line)) problems.push(`[B5 matches 语法] ${where}: ${line}`);
  }
  for (const [line, where] of syntaxLines) {
    if (BAD_INVERTED.test(line)) problems.push(`[B7 区间判断反了] ${where}: ${line}（应拆成 if < 下界 / if > 上界 两条）`);
    if (BAD_LITERAL_COMPARE.test(line)) problems.push(`[B8 分数比较跟了字面量] ${where}: ${line}（改用 matches ..-1 / matches 1..）`);
    if (BAD_LOOSEN.test(line)) problems.push(`[B9 松动提示缺少前置] ${where}: ${line}（没绑着也会播报；改用 ht.loosen 临时标记）`);
    if (BAD_OPERATION.test(line)) problems.push(`[B6 operation 目标] ${where}: ${line}`);
    else if ((line.match(DOUBLE_SCOREBOARD) ?? []).length > 1) problems.push(`[B6 重复命令] ${where}: ${line}`);
  }
  return problems;
}

function walk(dir, out = []) {
  for (const name of readdirSync(dir)) {
    const p = join(dir, name);
    if (statSync(p).isDirectory()) walk(p, out);
    else if (p.endsWith('.mcfunction')) out.push(p);
  }
  return out;
}

function collect() {
  const defs = new Set();
  for (const line of readFileSync(CONFIG, 'utf8').split('\n')) {
    const m = line.trim().match(DEF);
    if (m) defs.add(m[1]);
  }
  const refs = [];
  const writers = [];
  const macroArgs = [];
  const badLines = [];
  const syntaxLines = [];
  for (const file of walk(FN_DIR)) {
    if (file === CONFIG) continue;
    const rel = relative(FN_DIR, file).split(sep).join('/');
    for (const line of readFileSync(file, 'utf8').split('\n')) {
      const t = line.trim();
      if (!t || t.startsWith('#')) continue;
      for (const m of t.matchAll(REF)) refs.push([m[1], rel]);
      const w = t.match(WRITE);
      if (w) writers.push([w[2], rel]);
      for (const m of t.matchAll(MACRO_ARG)) macroArgs.push([m[1], rel]);
      if (BAD_MATCHES.test(t)) badLines.push([t, rel]);
      if (BAD_OPERATION.test(t) || BAD_INVERTED.test(t) || BAD_LITERAL_COMPARE.test(t) || BAD_LOOSEN.test(t) || (t.match(DOUBLE_SCOREBOARD) ?? []).length > 1) {
        syntaxLines.push([t, rel]);
      }
    }
  }
  return { defs, refs, writers, macroArgs, badLines, syntaxLines };
}

function selftest() {
  const base = new Set(['a']);
  const cases = [
    { defs: base, refs: [['a', 'x']], expect: 0 },
    { defs: base, refs: [['missing', 'x'], ['a', 'x']], expect: 1, want: 'B1' },
    { defs: base, refs: [['a', 'x']], writers: [['a', 'y']], expect: 1, want: 'B3' },
    { defs: new Set(['a', 'unused']), refs: [['a', 'x']], expect: 1, want: 'B2' },
    { defs: base, refs: [['a', 'x']], macroArgs: [['nope', 'z']], expect: 1, want: 'B4' },
    { defs: base, refs: [['a', 'x']], macroArgs: [['a', 'z']], expect: 0 },
    { defs: base, refs: [['a', 'x']], badLines: [['execute if score @s x matches >= #y ht.cfg', 'f']], expect: 1, want: 'B5' },
    { defs: base, refs: [['a', 'x']], badLines: [['execute if score @s x matches 1..3 run say ok', 'f']], expect: 0 },
    // B7 正反例：这是唯一能匹配到的形态，正常的单边判断不该命中
    { defs: base, refs: [['a', 'x']], syntaxLines: [['execute unless score #d ht.const >= #lo ht.cfg unless score #d ht.const <= #hi ht.cfg run function f', 'f']], expect: 1, want: 'B7' },
    { defs: base, refs: [['a', 'x']], syntaxLines: [['execute if score #d ht.const < #lo ht.cfg run function f', 'f']], expect: 0 },

    // B8 正反例：字面量比较必须报，matches 区间与分数对分数不报
    { defs: base, refs: [['a', 'x']], syntaxLines: [['execute if score @s ht.pain < 0 run scoreboard players set @s ht.pain 0', 'f']], expect: 1, want: 'B8' },
    { defs: base, refs: [['a', 'x']], syntaxLines: [['execute if score @s ht.pain matches ..-1 run function f', 'f']], expect: 0 },
    { defs: base, refs: [['a', 'x']], syntaxLines: [['execute if score @s ht.pain >= #cap ht.cfg run function f', 'f']], expect: 0 },

    // B9 正反例：掷点 + unless 标签 的旧写法必须报，临时标记写法不报
    { defs: base, refs: [['a', 'x']], syntaxLines: [['execute if score #roll ht.const <= #p.loosen ht.cfg unless entity @s[tag=ht.splint.al] run tellraw @s [{"text":"x"}]', 'f']], expect: 1, want: 'B9' },
    { defs: base, refs: [['a', 'x']], syntaxLines: [['execute if entity @s[tag=ht.loosen] run tellraw @s [{"text":"x"}]', 'f']], expect: 0 },

    // B6 正反例
    { defs: base, refs: [['a', 'x']], syntaxLines: [['scoreboard players operation @s ht.x -= #a ht.cfg', 'f']], expect: 0 },
    { defs: base, refs: [['a', 'x']], syntaxLines: [['scoreboard players operation #tmp ht.const -= #a ht.cfg', 'f']], expect: 0 },
    { defs: base, refs: [['a', 'x']], syntaxLines: [['scoreboard players operation ht.x -= #a ht.cfg', 'f']], expect: 1, want: 'B6' },
    { defs: base, refs: [['a', 'x']], syntaxLines: [['scoreboard players operation scoreboard players remove @s ht.x -= #a ht.cfg', 'f']], expect: 1, want: 'B6' },
  ];
  let failed = 0;
  for (const c of cases) {
    const got = audit(c.defs, c.refs, c.writers ?? [], c.macroArgs ?? [], c.badLines ?? [], c.syntaxLines ?? []);
    if (got.length !== c.expect) {
      failed++;
      console.log(`  ✗ 自测: 期望 ${c.expect} 条，得到 ${JSON.stringify(got)}`);
    } else if (c.want && !got.some((p) => p.includes('[' + c.want))) {
      failed++;
      console.log(`  ✗ 自测: 期望命中 ${c.want}，实际 ${JSON.stringify(got)}`);
    }
  }
  console.log(failed === 0 ? `自测通过（${cases.length} 条样例）` : `自测失败 ${failed} 条`);
  return failed === 0;
}

// B10：调度器里 as 但没 at 的调用，且被调函数用 ~ 定位
function checkVoiceText() {
  const problems = [];
  if (!existsSync(VOICE_LIB)) return problems;
  const src = readFileSync(VOICE_LIB, 'utf8');
  for (const line of src.split('\n')) {
    if (line.trimStart().startsWith('##') || !line.includes('set value')) continue;
    if (/\\/.test(line)) problems.push('[B14 台词含反斜杠] ' + line.trim().slice(0, 90));
    // 字符串里出现转义的双引号（\\"）就说明正文带了 ASCII 引号
    if (/\\"/.test(line)) problems.push('[B14 台词含双引号] ' + line.trim().slice(0, 90));
  }
  return problems;
}

function checkSchedulerPos() {
  const problems = [];
  for (const id of ['core/tick', 'core/second']) {
    const file = join(ROOT, "data", "hardtrauma", "function", id + ".mcfunction");
    if (!existsSync(file)) continue;
    for (const line of readFileSync(file, 'utf8').split('\n')) {
      const code = line.split('##')[0].trim();
      if (!code.startsWith('execute as')) continue;
      if (code.includes(' at @s')) continue;
      const m = code.match(/run function (hardtrauma:\S+)/);
      if (!m) continue;
      const callee = join(ROOT, "data", "hardtrauma", "function", m[1].replace('hardtrauma:', '') + ".mcfunction");
      if (!existsSync(callee)) continue;
      const body = readFileSync(callee, 'utf8');
      if (/(playsound|particle)\b/.test(body) && /~ ~ ~/.test(body)) {
        problems.push(`[B10 位置未传递] ${id}: ${code}（被调函数用 ~ 定位，缺 at @s → 声音/粒子落在调用者坐标）`);
      }
    }
  }
  return problems;
}

if (process.argv.includes('--selftest') && !selftest()) process.exit(1);

const { defs, refs, writers, macroArgs, badLines, syntaxLines } = collect();
const problems = [...audit(defs, refs, writers, macroArgs, badLines, syntaxLines), ...checkSchedulerPos(), ...checkVoiceText()];
console.log(
  `配置项 ${defs.size} 个，引用 ${refs.length} 处，宏传参 ${macroArgs.length} 处，`
  + `非法 matches ${badLines.length} 处，命令形态可疑 ${syntaxLines.length} 处`,
);
if (problems.length === 0) {
  console.log('OK - 数值配置引用与命令形态均正常');
  process.exit(0);
}
for (const p of problems) console.log('  ' + p);
console.log(`问题 ${problems.length} 项`);
process.exit(1);
