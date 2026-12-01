## 测试面板 · 失血 12（头部撕裂 60 ÷ 5）
##
## 注意：失血是派生量，直接 set bleed 会被下一秒覆盖，所以设的是撕裂伤。

execute unless entity @s[tag=hqn.active] run tag @s add hqn.active

scoreboard players set @s ht.hd.lac 60

function hardtrauma:state/bleed/derive
function hardtrauma:state/pain/recalc
function hardtrauma:core/recalc/effect

tellraw @s [{"text":"[测试]","color":"aqua"},{"text":" 失血 12（头部撕裂 60）—— 心跳应为 2 秒一拍","color":"gray"}]
