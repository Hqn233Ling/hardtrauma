## 抗火：每秒六部位烧伤 −1（最低 0）
##
## 抗火让皮肤不再继续被烤，烧伤慢慢退；离开火源后同样适用。
## 只降分数，后果由 recalc/effect 在同一秒内重算（感染累积随之变慢）。

execute if score @s ht.hd.burn matches 1.. run scoreboard players remove @s ht.hd.burn 1
execute if score @s ht.ts.burn matches 1.. run scoreboard players remove @s ht.ts.burn 1
execute if score @s ht.al.burn matches 1.. run scoreboard players remove @s ht.al.burn 1
execute if score @s ht.ar.burn matches 1.. run scoreboard players remove @s ht.ar.burn 1
execute if score @s ht.ll.burn matches 1.. run scoreboard players remove @s ht.ll.burn 1
execute if score @s ht.lr.burn matches 1.. run scoreboard players remove @s ht.lr.burn 1
