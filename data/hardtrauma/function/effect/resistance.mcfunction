## 抗性提升：每秒六部位钝器伤 −1（最低 0）
##
## 抗性提升在原版里只减伤害，这里把「扛住了」也解释成钝器伤在退。
## 只降分数，后果由 recalc/effect 在同一秒内重算（钝器减益与骨折骰子都不受影响）。

execute if score @s ht.hd.blunt matches 1.. run scoreboard players remove @s ht.hd.blunt 1
execute if score @s ht.ts.blunt matches 1.. run scoreboard players remove @s ht.ts.blunt 1
execute if score @s ht.al.blunt matches 1.. run scoreboard players remove @s ht.al.blunt 1
execute if score @s ht.ar.blunt matches 1.. run scoreboard players remove @s ht.ar.blunt 1
execute if score @s ht.ll.blunt matches 1.. run scoreboard players remove @s ht.ll.blunt 1
execute if score @s ht.lr.blunt matches 1.. run scoreboard players remove @s ht.lr.blunt 1
