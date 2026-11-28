## 右臂 · 烧伤 · 中伤（taken 2.0–4.999）：严重度 +15，封顶 100
scoreboard players operation @s ht.ar.burn += #sev.medium ht.cfg
execute if score @s ht.ar.burn > #cap ht.cfg run scoreboard players operation @s ht.ar.burn = #cap ht.cfg
