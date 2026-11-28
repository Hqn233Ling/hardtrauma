## 躯干 · 钝器 · 轻伤（taken 0.5–1.999）：严重度 +8，封顶 100
scoreboard players operation @s ht.ts.blunt += #sev.light ht.cfg
execute if score @s ht.ts.blunt > #cap ht.cfg run scoreboard players operation @s ht.ts.blunt = #cap ht.cfg
