## 消毒剂在一个部位上的结算（宏）
##
## 调用：function hardtrauma:state/drug/antiseptic {part:"ts",name:"躯干"}
##
## 降的是该部位感染（ht.<部位>.inf），代价写进 ht.pain.relief 的负值 ——
## pain 是每秒重算的派生量，直接改 ht.pain 会被下一秒覆盖。

$scoreboard players operation @s ht.$(part).inf -= #med.anti.inf ht.cfg
$execute if score @s ht.$(part).inf matches ..-1 run scoreboard players set @s ht.$(part).inf 0

scoreboard players operation @s ht.pain.relief -= #med.anti.pain ht.cfg
execute if score @s ht.pain.relief < #med.relief.min ht.cfg run scoreboard players set @s ht.pain.relief -100

## 感染影响生命上限与伴随效果，立刻重算；疼痛也跟着刷新一次
function hardtrauma:core/recalc/effect
function hardtrauma:state/pain/recalc

$tellraw @s [{"text":"[消毒剂]","color":"aqua"},{"text":" $(name)","color":"gray"},{"text":"：感染 −20，刺痛 +15","color":"gray"}]

playsound minecraft:item.bottle.empty player @s ~ ~ ~ 0.6 1.2
