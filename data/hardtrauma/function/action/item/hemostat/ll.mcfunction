## 左腿 · 止血钳：夹住这一处出血（不等于治好）
##
## 只改失血派生：bleed/derive 把该部位速率按 0 算，全局失血伤害里就少了这一份。
## 伤口本体（钝器 / 撕裂 / 烧伤 / 内出血 / 感染 / 上限）全都不动。
## 夹持是「站着别动」的临时手段：位置一变，六个部位一起解除（hemostat/check 每刻比对锚点）。

execute if entity @s[tag=ht.hemo.ll] run return run tellraw @s [{"text":"[止血钳]","color":"red"},{"text":" 左腿已经夹住了","color":"gray"}]

execute unless entity @s[tag=ht.hemo] run function hardtrauma:state/hemostat/anchor
tag @s remove ht.tq.ll
tag @s add ht.hemo.ll
function hardtrauma:state/bleed/derive
tellraw @s [{"text":"[止血钳]","color":"gold"},{"text":" 左腿：已夹住","color":"gray"}]

playsound minecraft:block.metal.place player @s ~ ~ ~ 0.5 1.4
