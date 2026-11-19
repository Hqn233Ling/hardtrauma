## 左臂 · 钝器 · 中伤（taken 2.0–4.999）：严重度 +15，封顶 100
scoreboard players add @s ht.al.blunt 15
execute if score @s ht.al.blunt matches 101.. run scoreboard players set @s ht.al.blunt 100

## 钝器伤可能震松该肢体的夹板（任意程度 50%）
function hardtrauma:tear/splint_al
