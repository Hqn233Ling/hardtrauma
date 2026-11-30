## 解除全部夹持：六个部位标签 + 汇总标签一次清掉
##
## 头部这一句是幂等守卫：三个轴会各自调用本函数，第一次清完标签后剩下的都直接返回。
## 解除后立刻重算失血派生，该部位当秒就恢复流血（不必等下一秒）。

execute unless entity @s[tag=ht.hemo] run return fail

tag @s remove ht.hemo.hd
tag @s remove ht.hemo.ts
tag @s remove ht.hemo.al
tag @s remove ht.hemo.ar
tag @s remove ht.hemo.ll
tag @s remove ht.hemo.lr
tag @s remove ht.hemo

function hardtrauma:state/bleed/derive

tellraw @s [{"text":"[止血钳]","color":"red"},{"text":" 夹持解除","color":"gray"}]

playsound minecraft:block.metal.break player @s ~ ~ ~ 0.4 0.9
