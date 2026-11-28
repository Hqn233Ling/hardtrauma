## 右腿 · 烧伤 · 轻伤（taken 0.5–1.999）：严重度 +8，封顶 100
scoreboard players operation @s ht.lr.burn += #sev.light ht.cfg
execute if score @s ht.lr.burn > #cap ht.cfg run scoreboard players operation @s ht.lr.burn = #cap ht.cfg
