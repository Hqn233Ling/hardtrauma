## 测试面板 · 疼痛高（左腿钝器 80）

execute unless entity @s[tag=hqn.active] run tag @s add hqn.active

scoreboard players set @s ht.ll.blunt 80

function hardtrauma:state/bleed/derive
function hardtrauma:state/pain/recalc
function hardtrauma:core/recalc/effect

tellraw @s [{"text":"[测试]","color":"aqua"},{"text":" 左腿钝器 80 —— 疼痛升高，剪刀检定开始失手","color":"gray"}]
