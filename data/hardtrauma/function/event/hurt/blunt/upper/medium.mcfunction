## 钝器 · 中伤 · 上半身落点（taken 2.0–4.999）
## 落点范围：头 20% / 躯干 40% / 左臂 20% / 右臂 20%
## 掷出部位后交给该部位的单元函数写入严重度

## 先撤销自己，保证下一次同档伤害还能再次触发
advancement revoke @s only hardtrauma:hurt/blunt/upper/medium

## 本包自己造成的伤害（失血扣血）不参与致伤，用 ht.internal 标记排除
execute if entity @s[tag=ht.internal] run return 0
execute unless entity @s[tag=hqn.active] run return fail

execute store result score #roll ht.const run random value 1..100
execute if score #roll ht.const <= #cu.u.hd ht.cfg run function hardtrauma:state/hurt/hd/blunt/medium
execute if score #roll ht.const > #cu.u.hd ht.cfg if score #roll ht.const <= #cu.u.ts ht.cfg run function hardtrauma:state/hurt/ts/blunt/medium
execute if score #roll ht.const > #cu.u.ts ht.cfg if score #roll ht.const <= #cu.u.al ht.cfg run function hardtrauma:state/hurt/al/blunt/medium
execute if score #roll ht.const > #cu.u.al ht.cfg if score #roll ht.const <= #cu.u.ar ht.cfg run function hardtrauma:state/hurt/ar/blunt/medium

## 伤害吸收：本击不留钝器减益（立刻摘掉；吸收期间由 recalc/blunt 维持不挂）
execute if predicate hardtrauma:effect/absorption run function hardtrauma:core/recalc/blunt

## 额外施加：按档位概率再触发一次本档 —— 重新掷部位，可能落在别的部位；本身还能再连锁
## 单次受伤事件最多额外 4 次（ht.chain 由 second 每秒清零）
execute if score @s ht.chain >= #chain.max ht.cfg run return 0
execute store result score #chain ht.const run random value 1..100
execute if score #chain ht.const <= #p.chain.medium ht.cfg run scoreboard players add @s ht.chain 1
execute if score #chain ht.const <= #p.chain.medium ht.cfg run function hardtrauma:event/hurt/blunt/upper/medium
