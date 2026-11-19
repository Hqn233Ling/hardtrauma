## 左腿 · 钝器 · 轻伤（taken 0.5–1.999）：严重度 +8，封顶 100
scoreboard players add @s ht.ll.blunt 8
execute if score @s ht.ll.blunt matches 101.. run scoreboard players set @s ht.ll.blunt 100

## 钝器伤可能震松该肢体的夹板（任意程度 50%）
function hardtrauma:tear/splint_ll
