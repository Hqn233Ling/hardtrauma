// 物品副本一致性检查
// 约定见 doc/conventions.md：recipe 与 loot_table 冲突时，以 loot_table 为准。
//
// 用法（在仓库根目录或任意位置）：
//   node tools/check-item-sync.mjs
// 退出码 0 = 全部一致，1 = 存在不一致。

import { readFileSync, readdirSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
const DATA = join(HERE, '..', 'data', 'hardtrauma');
const LT_DIR = join(DATA, 'loot_table', 'items');
const RCP_DIR = join(DATA, 'recipe');

const sortDeep = (v) => {
  if (Array.isArray(v)) return v.map(sortDeep);
  if (v && typeof v === 'object') {
    const o = {};
    for (const k of Object.keys(v).sort()) o[k] = sortDeep(v[k]);
    return o;
  }
  return v;
};
const norm = (v) => JSON.stringify(sortDeep(v));
const labelOf = (c) => c?.['minecraft:item_name']?.text ?? null;

const lootItems = [];
for (const f of readdirSync(LT_DIR).filter((x) => x.endsWith('.json'))) {
  const j = JSON.parse(readFileSync(join(LT_DIR, f), 'utf8'));
  const entry = j?.pools?.[0]?.entries?.[0];
  if (!entry) continue;
  // 26.2 用 functions[].function；26.3 改为 modifier[].type（同一批改动把 condition 也改成了 type）
  const mods = entry.modifier ?? entry.functions ?? [];
  const fn = mods.find((x) => (x.type ?? x.function) === 'minecraft:set_components');
  lootItems.push({
    file: f,
    baseItem: entry.name,
    components: fn?.components ?? null,
    label: labelOf(fn?.components),
  });
}

const recipes = [];
for (const f of readdirSync(RCP_DIR).filter((x) => x.endsWith('.json'))) {
  const j = JSON.parse(readFileSync(join(RCP_DIR, f), 'utf8'));
  const c = j?.result?.components ?? null;
  recipes.push({ file: f, baseItem: j?.result?.id, components: c, label: labelOf(c) });
}

console.log('loot_table 物品：');
for (const it of lootItems) console.log(`  ${it.file.padEnd(18)} ${it.baseItem.padEnd(24)} ${it.label ?? '(无 item_name)'}`);
console.log('\nrecipe 结果：');
for (const it of recipes) console.log(`  ${it.file.padEnd(18)} ${it.baseItem.padEnd(24)} ${it.label ?? '(无 item_name)'}`);

console.log('\n--- 副本比对 ---');
let pairs = 0;
let bad = 0;
for (const r of recipes) {
  if (!r.components) continue;
  const lt = lootItems.find((x) => x.label && r.label && x.label === r.label);
  if (!lt) continue;
  pairs++;
  if (norm(r.components) === norm(lt.components)) {
    console.log(`OK        ${r.file} == ${lt.file}  (${r.label})`);
  } else {
    bad++;
    console.log(`MISMATCH  ${r.file} <-> ${lt.file}`);
    const a = sortDeep(r.components);
    const b = sortDeep(lt.components);
    for (const k of new Set([...Object.keys(a), ...Object.keys(b)])) {
      if (norm(a[k]) !== norm(b[k])) {
        console.log(`    ${k}`);
        console.log(`      recipe     = ${JSON.stringify(a[k])}`);
        console.log(`      loot_table = ${JSON.stringify(b[k])}`);
      }
    }
  }
}
console.log(`\n配对 ${pairs} 组，不一致 ${bad} 组`);
if (pairs === 0) console.log('（没有同名物品的 recipe/loot_table 组合，无需比对）');
process.exit(bad === 0 ? 0 : 1);
