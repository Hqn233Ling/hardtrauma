## 施治解钳：绷带 / 夹板 / 手术剪刀（拆包扎）处理某一部位时，只取下这一处的夹钳
##
## 为什么按部位解、而不是调 hemostat/clear：clear 是「一动全解」的移动判定，
## 而治疗是**有意**去动那个部位——钳子夹在伤口上，不取下来没法包扎/固定/进刀。
## 所以这里只摘 ht.hemo.<部位>，其余部位照旧夹着（同一站姿下它们本来就没被碰）。
##
## 调用：function hardtrauma:state/hemostat/release {part:"ts",name:"躯干"}
##   part = 部位代码（hd / ts / al / ar / ll / lr），name = 播报用的中文名
## 该部位没夹钳时直接返回、不播报 —— 没夹过的人用绷带不会多一行提示。

$execute unless entity @s[tag=ht.hemo.$(part)] run return fail

$tag @s remove ht.hemo.$(part)

## 六处都不剩了就连汇总标签一起摘掉：tick 的每刻位置检查与诊断手册都只看这个汇总标签，
## 留着它会让「已经全解了」还每刻比对位置、报告里也还写着夹持中。
execute unless entity @s[tag=ht.hemo.hd] unless entity @s[tag=ht.hemo.ts] unless entity @s[tag=ht.hemo.al] unless entity @s[tag=ht.hemo.ar] unless entity @s[tag=ht.hemo.ll] unless entity @s[tag=ht.hemo.lr] run tag @s remove ht.hemo

## 该部位当秒恢复按残余撕裂伤派生（治疗方随后会自己再算一次，读到的是治疗后的值）
function hardtrauma:state/bleed/derive

$tellraw @s [{"text":"[止血钳]","color":"red"},{"text":" $(name)","color":"gray"},{"text":"：已取下夹钳","color":"gray"}]
