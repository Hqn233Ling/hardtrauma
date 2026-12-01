## 测试面板 · 戒断（成瘾 -30）
##
## 注意：-100 是「干净」的稳定点，-30 才是戒断区间，所以这里从 -100 往上设。

execute unless entity @s[tag=hqn.active] run tag @s add hqn.active

scoreboard players set @s ht.addict -30

function hardtrauma:state/pain/recalc
function hardtrauma:core/recalc/effect

tellraw @s [{"text":"[测试]","color":"aqua"},{"text":" 成瘾 -30（戒断中）—— 会冒戒断台词；喝牛奶可回到干净","color":"gray"}]
