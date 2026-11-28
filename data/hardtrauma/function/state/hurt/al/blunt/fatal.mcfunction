## 左臂 · 钝器 · 致命伤（taken 10.0 以上）：严重度 +40，封顶 100
scoreboard players operation @s ht.al.blunt += #sev.fatal ht.cfg
execute if score @s ht.al.blunt > #cap ht.cfg run scoreboard players operation @s ht.al.blunt = #cap ht.cfg

## 严重钝器伤有几率骨折：本档 50%
execute store result score #roll ht.const run random value 1..100
execute if score #roll ht.const <= #p.frac.fatal ht.cfg run function hardtrauma:state/frac/cause/al

## 钝器伤可能震松该肢体的夹板（任意程度 50%）
function hardtrauma:state/tear/splint_al
