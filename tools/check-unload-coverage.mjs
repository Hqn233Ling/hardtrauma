// unload 覆盖审查
// 约定见 doc/conventions.md 第 2 条：新增任何 objective / tag / storage / team / bossbar，
// 必须同步登记到 data/hardtrauma/function/unload.mcfunction。
//
// 用法：
//   node tools/check-unload-coverage.mjs
// 退出码 0 = 全部已登记，1 = 有遗漏。

import { readdirSync, readFileSync, statSync } from 'node:fs';
import { join, dirname, relative } from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
const ROOT = join(HERE, '..');
const FN_DIR = join(ROOT, 'data', 'hardtrauma', 'function');
const UNLOAD = join(FN_DIR, 'core', 'unload.mcfunction');

function walk(dir) {
  const out = [];
  for (const name of readdirSync(dir)) {
    const p = join(dir, name);
    if (statSync(p).isDirectory()) out.push(...walk(p));
    else if (p.endsWith('.mcfunction')) out.push(p);
  }
  return out;
}

// 逐行抽出命令（去掉 # 注释）
function commands(file) {
  return readFileSync(file, 'utf8')
    .split('\n')
    .map((l) => l.trim())
    .filter((l) => l && !l.startsWith('#'))
    .map((l) => l.replace(/^\$/, ''));
}

const rules = [
  {
    kind: 'objective',
    create: /scoreboard objectives add (\S+)/,
    remove: /scoreboard objectives remove (\S+)/,
    key: (m) => m[1],
  },
  {
    kind: 'tag',
    // 只认「添加」标签；remove 行不算创建
    create: /\btag \S+ add (\S+)/,
    remove: /\btag \S+ remove (\S+)/,
    key: (m) => m[1],
  },
  {
    kind: 'storage',
    create: /(?:execute store (?:result|success) storage|data (?:merge|modify) storage) (\S+)(?: (\S+))?/,
    remove: /data remove storage (\S+)(?: (\S*))?/,
    key: (m) => ({ id: m[1], path: (m[2] ?? '').replace(/[{}[\]]/g, '') }),
  },
  { kind: 'team', create: /\bteam add (\S+)/, remove: /\bteam remove (\S+)/, key: (m) => m[1] },
  { kind: 'bossbar', create: /\bbossbar add (\S+)/, remove: /\bbossbar remove (\S+)/, key: (m) => m[1] },
];

const created = new Map(); // kind -> Map(keyStr -> Set(sourceFiles))
const removed = new Map(); // kind -> Set(keyStr)

const files = walk(FN_DIR);
for (const f of files) {
  const isUnload = f === UNLOAD;
  for (const cmd of commands(f)) {
    for (const r of rules) {
      const m = cmd.match(r.create);
      if (m) {
        const k = r.key(m);
        const ks = typeof k === 'string' ? k : JSON.stringify(k);
        // 宏里拼出来的名字（如 ht.tq.$(part)）无法静态展开：
        // 展开后的逐个名字由 unload 里手写清理，这里跳过，避免永远 MISMATCH
        if (ks.includes('$(')) continue;
        if (!created.has(r.kind)) created.set(r.kind, new Map());
        const bucket = created.get(r.kind);
        if (!bucket.has(ks)) bucket.set(ks, new Set());
        bucket.get(ks).add(relative(ROOT, f).replace(/\\/g, '/'));
      }
      if (isUnload) {
        const rm = cmd.match(r.remove);
        if (rm) {
          const k = r.key(rm);
          const ks = typeof k === 'string' ? k : JSON.stringify(k);
          if (!removed.has(r.kind)) removed.set(r.kind, new Set());
          removed.get(r.kind).add(ks);
        }
      }
    }
  }
}

// storage 路径按前缀覆盖判断：删 args 覆盖 args.hp
function covered(kind, ks) {
  const set = removed.get(kind);
  if (!set) return false;
  if (kind !== 'storage') return set.has(ks);
  const want = JSON.parse(ks);
  for (const rks of set) {
    const got = JSON.parse(rks);
    if (got.id !== want.id) continue;
    if (got.path === '' || got.path === want.path) return true;
    if (want.path.startsWith(got.path + '.')) return true;
  }
  return false;
}

const missing = [];
const extra = [];

for (const [kind, bucket] of created) {
  for (const [ks, srcs] of bucket) {
    if (!covered(kind, ks)) missing.push({ kind, ks, srcs: [...srcs] });
  }
}
// 反向：unload 删了但包里从未创建（多为外部授予的标签，仅提示）
for (const [kind, set] of removed) {
  const bucket = created.get(kind) ?? new Map();
  for (const ks of set) {
    let hit = false;
    if (kind === 'storage') {
      const got = JSON.parse(ks);
      for (const cks of bucket.keys()) {
        const want = JSON.parse(cks);
        if (want.id === got.id && (got.path === '' || want.path === got.path || want.path.startsWith(got.path + '.'))) { hit = true; break; }
      }
    } else {
      hit = bucket.has(ks);
    }
    if (!hit) extra.push({ kind, ks });
  }
}

console.log(`扫描 ${files.length} 个函数文件\n`);
for (const kind of ['objective', 'tag', 'storage', 'team', 'bossbar']) {
  const bucket = created.get(kind) ?? new Map();
  const rem = removed.get(kind) ?? new Set();
  if (bucket.size === 0 && rem.size === 0) continue;
  console.log(`[${kind}] 创建 ${bucket.size} / 清理 ${rem.size}`);
  for (const ks of bucket.keys()) {
    const mark = covered(kind, ks) ? 'OK  ' : 'MISS';
    const where = [...bucket.get(ks)].join(', ');
    console.log(`  ${mark} ${ks}${mark === 'MISS' ? `   (来源 ${where})` : ''}`);
  }
}

if (missing.length) {
  console.log('\n--- 未登记，需要在 unload.mcfunction 中清理 ---');
  for (const m of missing) console.log(`  ${m.kind}  ${m.ks}   来源：${m.srcs.join(', ')}`);
}
if (extra.length) {
  console.log('\n--- 提示：unload 清理了包内未创建的状态（外部授予的标签属正常）---');
  for (const e of extra) console.log(`  ${e.kind}  ${e.ks}`);
}

console.log(`\n未登记 ${missing.length} 项`);
process.exit(missing.length === 0 ? 0 : 1);
