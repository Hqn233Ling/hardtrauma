## 抗性提升：每秒六部位钝器伤 −1（最低 0）
##
## 抗性提升在原版里只减伤害，这里把「扛住了」也解释成钝器伤在退。
## 只降分数，后果由 recalc/effect 在同一秒内重算（钝器减益与骨折骰子都不受影响）。

execute if score @s ht.hd.blunt >= #potion.blunt ht.cfg run scoreboard players operation @s ht.hd.blunt -= #potion.blunt ht.cfg
execute if score @s ht.ts.blunt >= #potion.blunt ht.cfg run scoreboard players operation @s ht.ts.blunt -= #potion.blunt ht.cfg
execute if score @s ht.al.blunt >= #potion.blunt ht.cfg run scoreboard players operation @s ht.al.blunt -= #potion.blunt ht.cfg
execute if score @s ht.ar.blunt >= #potion.blunt ht.cfg run scoreboard players operation @s ht.ar.blunt -= #potion.blunt ht.cfg
execute if score @s ht.ll.blunt >= #potion.blunt ht.cfg run scoreboard players operation @s ht.ll.blunt -= #potion.blunt ht.cfg
execute if score @s ht.lr.blunt >= #potion.blunt ht.cfg run scoreboard players operation @s ht.lr.blunt -= #potion.blunt ht.cfg
