## 钝器 · 中伤 · 全身落点（taken 2.0–4.999）
## 落点范围：头 16% / 躯干 28% / 左臂 10% / 右臂 10% / 左腿 18% / 右腿 18%
## 掷出部位后交给该部位的单元函数写入严重度

## 先撤销自己，保证下一次同档伤害还能再次触发
advancement revoke @s only hardtrauma:hurt/blunt/full/medium

## 本包自己造成的伤害（失血扣血）不参与致伤，用 ht.internal 标记排除
execute if entity @s[tag=ht.internal] run return 0
execute unless entity @s[tag=hqn.active] run return fail

execute store result score #roll ht.const run random value 1..100
execute if score #roll ht.const matches 1..16 run function hardtrauma:hurt/hd/blunt/medium
execute if score #roll ht.const matches 17..44 run function hardtrauma:hurt/ts/blunt/medium
execute if score #roll ht.const matches 45..54 run function hardtrauma:hurt/al/blunt/medium
execute if score #roll ht.const matches 55..64 run function hardtrauma:hurt/ar/blunt/medium
execute if score #roll ht.const matches 65..82 run function hardtrauma:hurt/ll/blunt/medium
execute if score #roll ht.const matches 83..100 run function hardtrauma:hurt/lr/blunt/medium

## 伤害吸收：本击不留钝器减益（立刻摘掉；吸收期间由 recalc/blunt 维持不挂）
execute if predicate hardtrauma:effect/absorption run function hardtrauma:recalc/blunt

## 额外施加：按档位概率再触发一次本档 —— 重新掷部位，可能落在别的部位；本身还能再连锁
## 单次受伤事件最多额外 4 次（ht.chain 由 second 每秒清零）
execute if score @s ht.chain matches 4.. run return 0
execute store result score #chain ht.const run random value 1..100
execute if score #chain ht.const matches 1..25 run scoreboard players add @s ht.chain 1
execute if score #chain ht.const matches 1..25 run function hardtrauma:hurt/blunt/full/medium
