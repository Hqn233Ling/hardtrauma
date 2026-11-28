## 头 · 钝器 · 致命伤（taken 10.0 以上）：严重度 +40，封顶 100
scoreboard players operation @s ht.hd.blunt += #sev.fatal ht.cfg
execute if score @s ht.hd.blunt > #cap ht.cfg run scoreboard players operation @s ht.hd.blunt = #cap ht.cfg
