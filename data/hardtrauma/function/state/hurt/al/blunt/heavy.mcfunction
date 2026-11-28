## 左臂 · 钝器 · 重伤（taken 5.0–9.999）：严重度 +25，封顶 100
scoreboard players operation @s ht.al.blunt += #sev.heavy ht.cfg
execute if score @s ht.al.blunt > #cap ht.cfg run scoreboard players operation @s ht.al.blunt = #cap ht.cfg

## 严重钝器伤有几率骨折：本档 25%
execute store result score #roll ht.const run random value 1..100
execute if score #roll ht.const <= #p.frac.heavy ht.cfg run function hardtrauma:state/frac/cause/al

## 钝器伤可能震松该肢体的夹板（任意程度 50%）
function hardtrauma:state/tear/splint_al
