## 躯干 · 钝器 · 中伤（taken 2.0–4.999）：严重度 +15，封顶 100
scoreboard players operation @s ht.ts.blunt += #sev.medium ht.cfg
execute if score @s ht.ts.blunt > #cap ht.cfg run scoreboard players operation @s ht.ts.blunt = #cap ht.cfg
