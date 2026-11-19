## 右臂 · 钝器 · 致命伤（taken 10.0 以上）：严重度 +40，封顶 100
scoreboard players add @s ht.ar.blunt 40
execute if score @s ht.ar.blunt matches 101.. run scoreboard players set @s ht.ar.blunt 100

## 严重钝器伤有几率骨折：本档 50%
execute store result score #roll ht.const run random value 1..100
execute if score #roll ht.const matches 1..50 run function hardtrauma:frac/cause/ar

## 钝器伤可能震松该肢体的夹板（任意程度 50%）
function hardtrauma:tear/splint_ar
