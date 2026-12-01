## 测试面板 · 全拉满（六部位 × 五字段 100，血量 4）
##
## 用来压测：上限压到最低、疼痛拉满、流血与感染同时存在。

execute unless entity @s[tag=hqn.active] run tag @s add hqn.active

function hardtrauma:core/debug/part_max {part:"hd"}
function hardtrauma:core/debug/part_max {part:"ts"}
function hardtrauma:core/debug/part_max {part:"al"}
function hardtrauma:core/debug/part_max {part:"ar"}
function hardtrauma:core/debug/part_max {part:"ll"}
function hardtrauma:core/debug/part_max {part:"lr"}

data merge entity @s {Health:4f}

function hardtrauma:state/bleed/derive
function hardtrauma:state/pain/recalc
function hardtrauma:core/recalc/effect

tellraw @s [{"text":"[测试]","color":"dark_red"},{"text":" 全拉满：六部位伤情 100、血量 4 —— 极限压力测试","color":"gray"}]
