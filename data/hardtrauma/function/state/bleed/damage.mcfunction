## 按出血等级分档扣血（整数分档，避免浮点运算）
## d = 每次伤害，n = 粒子数量（随出血程度增大）

execute if score @s ht.bleed > #bleed.t3 ht.cfg run function hardtrauma:state/bleed/strike {d:3.75,n:24}
execute if score @s ht.bleed > #bleed.t2 ht.cfg if score @s ht.bleed <= #bleed.t3 ht.cfg run function hardtrauma:state/bleed/strike {d:2,n:16}
execute if score @s ht.bleed > #bleed.t1 ht.cfg if score @s ht.bleed <= #bleed.t2 ht.cfg run function hardtrauma:state/bleed/strike {d:1.25,n:8}
execute if score @s ht.bleed <= #bleed.t1 ht.cfg run function hardtrauma:state/bleed/strike {d:0.5,n:4}
