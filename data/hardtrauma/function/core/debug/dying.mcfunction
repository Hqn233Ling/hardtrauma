## 测试面板 · 濒死（失血 + 内出血 + 4 点血）

execute unless entity @s[tag=hqn.active] run tag @s add hqn.active

scoreboard players set @s ht.hd.lac 60
scoreboard players set @s ht.ts.ibl 60
data merge entity @s {Health:4f}

function hardtrauma:state/bleed/derive
function hardtrauma:state/pain/recalc
function hardtrauma:core/recalc/effect

tellraw @s [{"text":"[测试]","color":"dark_red"},{"text":" 濒死：心跳最快、呼吸声起，失血会继续扣","color":"gray"}]
