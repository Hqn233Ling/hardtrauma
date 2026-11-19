## 按出血等级分档扣血（整数分档，避免浮点运算）
## d = 每次伤害，n = 粒子数量（随出血程度增大）

execute if score @s ht.bleed matches 13.. run function hardtrauma:bleed/strike {d:3.75,n:24}
execute if score @s ht.bleed matches 8..12 run function hardtrauma:bleed/strike {d:2,n:16}
execute if score @s ht.bleed matches 4..7 run function hardtrauma:bleed/strike {d:1.25,n:8}
execute if score @s ht.bleed matches 1..3 run function hardtrauma:bleed/strike {d:0.5,n:4}
