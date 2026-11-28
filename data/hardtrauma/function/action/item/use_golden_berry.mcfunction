## 金浆果：食用后获得伤害吸收 I（300 秒），成瘾 +80（封顶 100）
##
## 由 advancement/use_golden_berry.json 的 consume_item 驱动，并且只在物品带
## custom_data {hardtrauma:"golden_berry"} 时命中 —— 所以吃原版发光浆果不会加面板。
## 吸收用原版效果表达，成瘾写 ht.addict；两者互不依赖。
##
## 成瘾 >80 会飘凋零，一次 +80 基本等于「吃一颗就跨线」，这是有意设计。

advancement revoke @s only hardtrauma:use_golden_berry

## 总开关：未开启时原样退还，不写任何身体数据
execute unless entity @s[tag=hqn.active] run loot give @s loot hardtrauma:items/golden_berry
execute unless entity @s[tag=hqn.active] run tellraw @s {"text":"[伤情] 总开关未开启，道具已退还","color":"gray"}
execute unless entity @s[tag=hqn.active] run return fail

effect give @s minecraft:absorption 300 0 true

scoreboard players add @s ht.addict 80
execute if score @s ht.addict > #cap ht.cfg run scoreboard players operation @s ht.addict = #cap ht.cfg

tellraw @s [{"text":"[金浆果]","color":"gold"},{"text":" 伤害吸收 I 300 秒","color":"gray"},{"text":"，成瘾 +80","color":"red"}]
