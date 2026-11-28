## 左腿 · 钝器 · 中伤（taken 2.0–4.999）：严重度 +15，封顶 100
scoreboard players operation @s ht.ll.blunt += #sev.medium ht.cfg
execute if score @s ht.ll.blunt > #cap ht.cfg run scoreboard players operation @s ht.ll.blunt = #cap ht.cfg

## 钝器伤可能震松该肢体的夹板（任意程度 50%）
function hardtrauma:state/tear/splint_ll
