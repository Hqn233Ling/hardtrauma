// 物品副本一致性检查
// 约定见 doc/conventions.md：recipe 与 loot_table 冲突时，以 loot_table 为准。
//
// 配对规则：**按文件名配**（recipe/x.json ↔ loot_table/items/x.json）。
// 旧版按 item_name 配对，结果「recipe/diagnostic.json 里写着绷带」这种复制粘贴错误会被蒙混过去
// ——因为绷带配方确实和绷带模板一致，只是文件名不对。现在把这类情况单独报出来。
//
// 用法（在仓库根目录或任意位置）：
//   node tools/check-item-sync.mjs
// 退出码 0 = 全部一致，1 = 存在不一致。

import { existsSync, readFileSync, readdirSync } from 'node:fs';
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

const lootItems = new Map();
for (const f of readdirSync(LT_DIR).filter((x) => x.endsWith('.json'))) {
  const j = JSON.parse(readFileSync(join(LT_DIR, f), 'utf8'));
  const entry = j?.pools?.[0]?.entries?.[0];
  if (!entry) continue;
  // 26.2 用 functions[].function；26.3 改为 modifier[].type（同一批改动把 condition 也改成了 type）
  const mods = entry.modifier ?? entry.functions ?? [];
  const fn = mods.find((x) => (x.type ?? x.function) === 'minecraft:set_components');
  lootItems.set(f, {
    file: f,
    baseItem: entry.name,
    components: fn?.components ?? null,
    label: labelOf(fn?.components),
  });
}

const recipes = new Map();
for (const f of readdirSync(RCP_DIR).filter((x) => x.endsWith('.json'))) {
  const j = JSON.parse(readFileSync(join(RCP_DIR, f), 'utf8'));
  const c = j?.result?.components ?? null;
  recipes.set(f, { file: f, baseItem: j?.result?.id, components: c, label: labelOf(c) });
}

console.log('loot_table 物品：');
for (const it of lootItems.values()) {
  console.log(`  ${it.file.padEnd(18)} ${String(it.baseItem).padEnd(24)} ${it.label ?? '(无 item_name)'}`);
}
console.log('\nrecipe 结果：');
for (const it of recipes.values()) {
  console.log(`  ${it.file.padEnd(18)} ${String(it.baseItem).padEnd(24)} ${it.label ?? '(无 item_name)'}`);
}

const problems = [];
const warn = (msg) => problems.push(msg);

// 1) 同名文件成对比较（主判据）
console.log('\n--- 按文件名配对 ---');
let pairs = 0;
for (const r of recipes.values()) {
  const lt = lootItems.get(r.file);
  if (!lt) {
    console.log(`-         ${r.file} 没有同名 loot_table（跳过）`);
    continue;
  }
  if (!r.components || !lt.components) {
    console.log(`-         ${r.file} 一方没有 components（跳过）`);
    continue;
  }
  pairs++;
  if (norm(r.components) === norm(lt.components)) {
    console.log(`OK        ${r.file}  (${r.label})`);
    continue;
  }
  warn(`${r.file} 与 loot_table/items/${lt.file} 的组件不一致`);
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

// 2) 显示名与文件名对不上：典型是复制了别的配方忘了改结果
console.log('\n--- 显示名与文件名是否匹配 ---');
for (const r of recipes.values()) {
  if (!r.label) continue;
  const sameName = lootItems.get(r.file);
  if (sameName && sameName.label === r.label) continue;
  const owner = [...lootItems.values()].find((x) => x.label === r.label);
  if (owner && owner.file !== r.file) {
    warn(`recipe/${r.file} 的结果是「${r.label}」，但「${r.label}」的模板是 loot_table/items/${owner.file}`);
    console.log(`BAD       ${r.file} 显示「${r.label}」→ 应为 ${owner.file}`);
  } else {
    console.log(`OK        ${r.file} 显示「${r.label}」`);
  }
}

// 3) 两个配方产出同一个显示名
console.log('\n--- 显示名是否唯一 ---');
const byLabel = new Map();
for (const r of recipes.values()) {
  if (!r.label) continue;
  byLabel.set(r.label, [...(byLabel.get(r.label) ?? []), r.file]);
}
for (const [label, files] of byLabel) {
  if (files.length > 1) {
    warn(`多个配方产出「${label}」：${files.join(', ')}`);
    console.log(`BAD       「${label}」由 ${files.join(', ')} 产出`);
  } else {
    console.log(`OK        「${label}」唯一`);
  }
}

// 4) 物资包引用的 kit 路径必须真有对应战利品表
//    扫整棵 function 树：物资包的 NBT 现在由生成脚本写在 core/villager/place_medic 里，
//    以后挪位置也不需要改这里。
function collectKits(dir, out = new Set()) {
  for (const name of readdirSync(dir, { withFileTypes: true })) {
    const p = join(dir, name.name);
    if (name.isDirectory()) collectKits(p, out);
    else if (name.name.endsWith('.mcfunction')) {
      for (const m of readFileSync(p, 'utf8').matchAll(/kit:"hardtrauma:items\/([a-z0-9_]+)"/g)) out.add(m[1]);
    }
  }
  return out;
}

const kitIds = [...collectKits(join(DATA, 'function'))];
console.log('\n--- 物资包路径 ---');
for (const id of kitIds) {
  if (existsSync(join(LT_DIR, `${id}.json`))) {
    console.log(`OK        kit -> items/${id}.json`);
  } else {
    warn(`物资包引用了不存在的战利品表：hardtrauma:items/${id}`);
    console.log(`BAD       kit -> items/${id}.json 不存在`);
  }
}
console.log(`物资包 ${kitIds.length} 种`);

// 5) 组件补丁里**不要**写 use_remainder：它来自物品定义（item_definition），
//    不是可打补丁的组件 —— 写了会被静默忽略（实测 item replace / loot set_components 都不生效，
//    Item.components 里也不会出现）。药物喝完返还玻璃瓶是 potion 底物的默认行为，
//    不需要任何声明；真要改返还物只能改物品定义或写函数。
console.log('\n--- 余物（use_remainder）---');
for (const it of lootItems.values()) {
  if (Object.hasOwn(it.components ?? {}, 'minecraft:use_remainder') || Object.hasOwn(it.components ?? {}, '!minecraft:use_remainder')) {
    warn(`items/${it.file} 写了 use_remainder，但它不可打补丁、会被静默忽略`);
    console.log(`BAD       items/${it.file}`);
  }
}
for (const r of recipes.values()) {
  if (Object.hasOwn(r.components ?? {}, 'minecraft:use_remainder') || Object.hasOwn(r.components ?? {}, '!minecraft:use_remainder')) {
    warn(`recipe/${r.file} 写了 use_remainder，但它不可打补丁、会被静默忽略`);
    console.log(`BAD       recipe/${r.file}`);
  }
}
console.log('余物检查完成（未写 = 走 potion 默认，喝完返还玻璃瓶）');

console.log(`\n按文件名配对 ${pairs} 组；问题 ${problems.length} 个`);
for (const p of problems) console.log(`  ! ${p}`);
process.exit(problems.length === 0 ? 0 : 1);
