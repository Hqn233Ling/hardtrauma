## 躯干 · 钝器 · 重伤（taken 5.0–9.999）：严重度 +25，封顶 100
scoreboard players operation @s ht.ts.blunt += #sev.heavy ht.cfg
execute if score @s ht.ts.blunt > #cap ht.cfg run scoreboard players operation @s ht.ts.blunt = #cap ht.cfg
