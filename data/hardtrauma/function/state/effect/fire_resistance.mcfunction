## 抗火：每秒六部位烧伤 −1（最低 0）
##
## 抗火让皮肤不再继续被烤，烧伤慢慢退；离开火源后同样适用。
## 只降分数，后果由 recalc/effect 在同一秒内重算（感染累积随之变慢）。

execute if score @s ht.hd.burn >= #potion.burn ht.cfg run scoreboard players operation @s ht.hd.burn -= #potion.burn ht.cfg
execute if score @s ht.ts.burn >= #potion.burn ht.cfg run scoreboard players operation @s ht.ts.burn -= #potion.burn ht.cfg
execute if score @s ht.al.burn >= #potion.burn ht.cfg run scoreboard players operation @s ht.al.burn -= #potion.burn ht.cfg
execute if score @s ht.ar.burn >= #potion.burn ht.cfg run scoreboard players operation @s ht.ar.burn -= #potion.burn ht.cfg
execute if score @s ht.ll.burn >= #potion.burn ht.cfg run scoreboard players operation @s ht.ll.burn -= #potion.burn ht.cfg
execute if score @s ht.lr.burn >= #potion.burn ht.cfg run scoreboard players operation @s ht.lr.burn -= #potion.burn ht.cfg
