## 左腿 · 烧伤 · 致命伤（taken 10.0 以上）：严重度 +40，封顶 100
scoreboard players operation @s ht.ll.burn += #sev.fatal ht.cfg
execute if score @s ht.ll.burn > #cap ht.cfg run scoreboard players operation @s ht.ll.burn = #cap ht.cfg
