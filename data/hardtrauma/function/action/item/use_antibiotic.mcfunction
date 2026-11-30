## 抗生素：六处感染各 −40，代价是 1 分钟虚弱
##
## 门槛就是副作用本身：虚弱期间再吃无效（物品照常消耗）。
## 判定用实体 NBT 里的 active_effects 直接看有没有 weakness，不需要额外的 predicate 文件。

advancement revoke @s only hardtrauma:use_antibiotic

## 总开关：照常消耗，不生效（不退还）
execute unless entity @s[tag=hqn.active] run tellraw @s {"text":"[抗生素] 总开关未开启，物品已消耗（未生效）","color":"gray"}
execute unless entity @s[tag=hqn.active] run return fail

## 虚弱期内无效
execute if entity @s[nbt={active_effects:[{id:"minecraft:weakness"}]}] run return run tellraw @s [{"text":"[抗生素]","color":"red"},{"text":" 还在虚弱期，这剂白用了（感染没有变化）","color":"gray"}]

function hardtrauma:state/drug/antibiotic

tellraw @s [{"text":"[抗生素]","color":"green"},{"text":" 六处感染各 −40，接下来 1 分钟你会很虚弱","color":"gray"}]

playsound minecraft:item.bottle.fill player @s ~ ~ ~ 0.6 0.9
