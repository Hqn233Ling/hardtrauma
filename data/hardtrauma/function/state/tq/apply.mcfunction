## 止血带：给一个部位绑上（宏）
##
## 调用：function hardtrauma:state/tq/apply {part:"ts",name:"躯干"}
##
## 与包扎的区别（重要）：
##   · 包扎（ht.stop.<部位>）止住失血、但不改变任何伤型；
##   · 止血带（ht.tq.<部位>）同样止住失血，**额外**让该部位内出血每秒 +1（见 state/tq/grow），
##     而且不会自己解除 —— 这是「应急」的代价，必须由玩家主动拆（剪刀 / 施治）。
##   · 两者都只是把失血速率按 0 算，都不治伤口本体。
##
## 与止血钳互斥：同一个部位不需要夹钳 + 带子，夹钳严格更优（不涨内出血），所以绑带时摘掉这一处的夹钳。

$execute if entity @s[tag=ht.tq.$(part)] run return run tellraw @s [{"text":"[止血带]","color":"red"},{"text":" $(name)","color":"gray"},{"text":"：已经绑着了","color":"gray"}]

## 先把这一处的夹钳摘掉（其余部位照旧夹着）
$execute if entity @s[tag=ht.hemo.$(part)] run tag @s remove ht.hemo.$(part)
$execute if entity @s[tag=ht.hemo.$(part)] run tellraw @s [{"text":"[止血带]","color":"gold"},{"text":" $(name)","color":"gray"},{"text":"：这里的夹钳已换成本带","color":"gray"}]
## 六处都不剩夹钳时连汇总标签一起摘（否则 tick 还每刻比对位置）
execute unless entity @s[tag=ht.hemo.hd] unless entity @s[tag=ht.hemo.ts] unless entity @s[tag=ht.hemo.al] unless entity @s[tag=ht.hemo.ar] unless entity @s[tag=ht.hemo.ll] unless entity @s[tag=ht.hemo.lr] run tag @s remove ht.hemo

$tag @s add ht.tq.$(part)

## 当秒立刻按 0 速率派生（不等下一秒）
function hardtrauma:state/bleed/derive

$tellraw @s [{"text":"[止血带]","color":"gold"},{"text":" $(name)","color":"gray"},{"text":"：已止住出血（该部位内出血每秒 +1，用剪刀解除）","color":"gray"}]

playsound minecraft:item.armor.equip_leather player @s ~ ~ ~ 0.7 1.2
