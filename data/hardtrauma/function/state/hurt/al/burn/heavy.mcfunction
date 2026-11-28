## 左臂 · 烧伤 · 重伤（taken 5.0–9.999）：严重度 +25，封顶 100
scoreboard players operation @s ht.al.burn += #sev.heavy ht.cfg
execute if score @s ht.al.burn > #cap ht.cfg run scoreboard players operation @s ht.al.burn = #cap ht.cfg
