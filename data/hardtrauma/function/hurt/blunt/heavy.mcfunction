## 钝器 · 重伤 落点分发（taken 5.0–9.999）
## 按部位权重随机命中一处，再交给该部位的单元函数写入严重度
## 权重：头 20 / 躯干 30 / 双臂各 10 / 双腿各 15，合计 100

## 先撤销自己，保证下一次同档伤害还能再次触发
advancement revoke @s only hardtrauma:hurt/blunt/heavy

## 本包自己造成的伤害（失血扣血）不参与致伤，用 ht.internal 标记排除
execute if entity @s[tag=ht.internal] run return 0

execute store result score #roll ht.const run random value 1..100
execute if score #roll ht.const matches 1..20 run function hardtrauma:hurt/hd/blunt/heavy
execute if score #roll ht.const matches 21..50 run function hardtrauma:hurt/ts/blunt/heavy
execute if score #roll ht.const matches 51..60 run function hardtrauma:hurt/al/blunt/heavy
execute if score #roll ht.const matches 61..70 run function hardtrauma:hurt/ar/blunt/heavy
execute if score #roll ht.const matches 71..85 run function hardtrauma:hurt/ll/blunt/heavy
execute if score #roll ht.const matches 86.. run function hardtrauma:hurt/lr/blunt/heavy
