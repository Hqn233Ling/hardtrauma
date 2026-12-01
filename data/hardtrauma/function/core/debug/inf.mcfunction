## 测试面板 · 感染 50（头部）

execute unless entity @s[tag=hqn.active] run tag @s add hqn.active

scoreboard players set @s ht.hd.inf 50

function hardtrauma:state/bleed/derive
function hardtrauma:state/pain/recalc
function hardtrauma:core/recalc/effect

tellraw @s [{"text":"[测试]","color":"aqua"},{"text":" 感染 50（头部）—— 可用草药/抗生素压","color":"gray"}]
