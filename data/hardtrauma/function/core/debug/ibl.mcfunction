## 测试面板 · 内出血 60（躯干）

execute unless entity @s[tag=hqn.active] run tag @s add hqn.active

scoreboard players set @s ht.ts.ibl 60

function hardtrauma:state/bleed/derive
function hardtrauma:state/pain/recalc
function hardtrauma:core/recalc/effect

tellraw @s [{"text":"[测试]","color":"aqua"},{"text":" 内出血 60（躯干）—— 生命上限被压低","color":"gray"}]
