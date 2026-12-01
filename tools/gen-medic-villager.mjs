// 生成随军药剂师相关的四个函数（单一真相：交易与两条生成路径都在这里）
//
// 为什么用脚本生成：村民交易的 sell 里必须内联完整物品组件，而真实组件在 loot_table 里。
// 手写就等于维护第三份副本。这里交易只卖「物资包」——钟 + 收纳袋外观 + custom_data.kit =
// 目标战利品表路径，所以输出里没有任何真实物品组件；加货 / 改价改下面的表再重跑：
//
//   node tools/gen-medic-villager.mjs
//
// 产出：
//   core/villager/place_medic.mcfunction    裸召唤（在调用者位置放一个药剂师）
//   action/villager/spawn_medic.mcfunction  管理员入口（32 格去重 + 提示）
//   core/villager/convert_trader.mcfunction 把一名流浪商人替换成药剂师
//   core/villager/trader_watch.mcfunction   每秒扫描：默认自然生成入口
//
import { writeFileSync, mkdirSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
const FN = join(HERE, '..', 'data', 'hardtrauma', 'function');
const OUT_CORE = join(FN, 'core', 'villager');
const OUT_ACTION = join(FN, 'action', 'villager');
mkdirSync(OUT_CORE, { recursive: true });
mkdirSync(OUT_ACTION, { recursive: true });

// name = 显示名；kit = 目标战利品表；price = 绿宝石数；uses = 交易次数
const KITS = [
  { name: '绷带', kit: 'hardtrauma:items/bandage', price: 1, uses: 16 },
  { name: '夹板', kit: 'hardtrauma:items/splint', price: 2, uses: 12 },
  { name: '止血带', kit: 'hardtrauma:items/tourniquet', price: 2, uses: 12 },
  { name: '草药', kit: 'hardtrauma:items/herb', price: 2, uses: 12 },
  { name: '消毒剂', kit: 'hardtrauma:items/antiseptic', price: 2, uses: 12 },
  { name: '金浆果', kit: 'hardtrauma:items/golden_berry', price: 2, uses: 12 },
  { name: '止血钳', kit: 'hardtrauma:items/hemostat', price: 3, uses: 8 },
  { name: '诊断手册', kit: 'hardtrauma:items/diagnostic', price: 3, uses: 4 },
  { name: '吗啡', kit: 'hardtrauma:items/morphine', price: 3, uses: 4 },
  { name: '抗生素', kit: 'hardtrauma:items/antibiotic', price: 4, uses: 4 },
  { name: '血袋', kit: 'hardtrauma:items/blood_bag', price: 5, uses: 3 },
];

// 原版成品药水：直接卖药水本身，不走物资包
const POTIONS = [
  { potion: 'minecraft:healing', price: 2, uses: 6 },
  { potion: 'minecraft:regeneration', price: 3, uses: 4 },
  { potion: 'minecraft:fire_resistance', price: 2, uses: 6 },
  { potion: 'minecraft:swiftness', price: 2, uses: 6 },
];

const kitSell = (name, kit) =>
  `{id:"minecraft:clock",count:1,components:{` +
  `"minecraft:custom_data":{hardtrauma:"kit",kit:"${kit}"},` +
  `"minecraft:item_model":"minecraft:bundle",` +
  `"minecraft:enchantment_glint_override":true,` +
  `"minecraft:use_cooldown":{seconds:0.05,cooldown_group:"hardtrauma:kit"},` +
  `"minecraft:consumable":{consume_seconds:0.05,animation:"none",has_consume_particles:false},` +
  `"minecraft:item_name":{text:"物资包·${name}",color:"gold"},` +
  `"minecraft:custom_name":{text:"物资包·${name}",color:"gold",italic:false}}}`;

const potionSell = (potion) =>
  `{id:"minecraft:potion",count:1,components:{"minecraft:potion_contents":{potion:"${potion}"}}}`;

const recipes = [
  ...KITS.map((k) => `{buy:{id:"minecraft:emerald",count:${k.price}},sell:${kitSell(k.name, k.kit)},maxUses:${k.uses},xp:1,priceMultiplier:0.05f,rewardExp:0b}`),
  ...POTIONS.map((p) => `{buy:{id:"minecraft:emerald",count:${p.price}},sell:${potionSell(p.potion)},maxUses:${p.uses},xp:1,priceMultiplier:0.05f,rewardExp:0b}`),
];

// CustomName 直接写复合标签、不加外层引号（见 doc/conventions.md §8）
const MEDIC_NBT =
  `{Tags:["ht.medic"],VillagerData:{profession:"minecraft:librarian",level:5,type:"minecraft:plains"},` +
  `PersistenceRequired:1b,Xp:0,CustomName:{"text":"随军药剂师","color":"gold"},Offers:{Recipes:[` +
  recipes.join(',') +
  ']}}';

// 1) 裸召唤
writeFileSync(join(OUT_CORE, 'place_medic.mcfunction'), [
  '## 在调用者位置放一位随军药剂师（裸召唤，不去重；由调用方决定是否允许）',
  '##',
  '## 由 tools/gen-medic-villager.mjs 生成：改价 / 改货请改脚本后重跑，不要手改本文件。',
  '## 交易只卖「物资包」（钟 + 收纳袋外观 + custom_data.kit = 目标战利品表路径）与原版成品药水。',
  '## 满级（level:5）+ Xp:0 + PersistenceRequired：不会升级重生成交易，也不会自然消失。',
  '',
  `execute unless entity @e[type=minecraft:villager,tag=ht.medic,distance=..2] run summon minecraft:villager ~ ~ ~ ${MEDIC_NBT}`,
  '',
].join('\n'), 'utf8');

// 2) 管理员入口（32 格去重）
writeFileSync(join(OUT_ACTION, 'spawn_medic.mcfunction'), [
  '## 管理员入口：在脚下生成一位随军药剂师（32 格内已有则拒绝）',
  '##',
  '## 用法：玩家执行；控制台请用 execute positioned <x y z> run function hardtrauma:action/villager/spawn_medic',
  '',
  'execute if entity @e[type=minecraft:villager,tag=ht.medic,distance=..32] run return run tellraw @s {"text":"[药剂师] 附近已有一位随军药剂师","color":"gray"}',
  '',
  'function hardtrauma:core/villager/place_medic',
  '',
  'tellraw @s {"text":"[药剂师] 已就位：右键交易（物资包需再右键拆开）","color":"gold"}',
  '',
].join('\n'), 'utf8');

// 3) 单个流浪商人 → 药剂师
writeFileSync(join(OUT_CORE, 'convert_trader.mcfunction'), [
  '## 把一名流浪商人替换成随军药剂师（@s = 该商人，需 at @s 执行以保留位置）',
  '',
  'particle minecraft:witch ~ ~1 ~ 0.5 0.5 0.5 12 0',
  'function hardtrauma:core/villager/place_medic',
  'kill @s',
  '',
].join('\n'), 'utf8');

// 4) 每秒扫描：自然生成入口
writeFileSync(join(OUT_CORE, 'trader_watch.mcfunction'), [
  '## 自然生成入口：流浪商人一出现就试着替换成随军药剂师',
  '##',
  '## 规则：以该商人为中心 64 格内**没有**药剂师时才替换 —— 既保证「商人出现=多一个药商」，',
  '## 又不会在已有药剂师的村子里把商人白白吃掉。',
  '## 每秒扫一次：商人很稀少，这个 @e 查询的开销可以忽略。',
  '',
  'execute as @e[type=minecraft:wandering_trader] at @s unless entity @e[type=minecraft:villager,tag=ht.medic,distance=..64] run function hardtrauma:core/villager/convert_trader',
  '',
].join('\n'), 'utf8');

console.log('已生成 4 个函数：core/villager/{place_medic,convert_trader,trader_watch} + action/villager/spawn_medic');
console.log('交易数:', recipes.length, `(物资包 ${KITS.length} + 药水 ${POTIONS.length})`);
