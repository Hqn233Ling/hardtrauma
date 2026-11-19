## 左腿 · 钝器 · 重伤（taken 5.0–9.999）：严重度 +25，封顶 100
scoreboard players add @s ht.ll.blunt 25
execute if score @s ht.ll.blunt matches 101.. run scoreboard players set @s ht.ll.blunt 100

## 严重钝器伤有几率骨折：本档 25%
execute store result score #roll ht.const run random value 1..100
execute if score #roll ht.const matches 1..25 run function hardtrauma:frac/cause/ll

## 钝器伤可能震松该肢体的夹板（任意程度 50%）
function hardtrauma:tear/splint_ll
