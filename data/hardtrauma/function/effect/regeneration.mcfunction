## 生命恢复：每秒六部位内出血 −1、撕裂伤 −1（最低 0）
##
## 内出血压低上限，恢复效果相当于把出血点慢慢吸收；撕裂伤同时收口。
## 只降分数，后果由 recalc/effect 在同一秒内重算。

## 内出血
execute if score @s ht.hd.ibl matches 1.. run scoreboard players remove @s ht.hd.ibl 1
execute if score @s ht.ts.ibl matches 1.. run scoreboard players remove @s ht.ts.ibl 1
execute if score @s ht.al.ibl matches 1.. run scoreboard players remove @s ht.al.ibl 1
execute if score @s ht.ar.ibl matches 1.. run scoreboard players remove @s ht.ar.ibl 1
execute if score @s ht.ll.ibl matches 1.. run scoreboard players remove @s ht.ll.ibl 1
execute if score @s ht.lr.ibl matches 1.. run scoreboard players remove @s ht.lr.ibl 1

## 撕裂伤
execute if score @s ht.hd.lac matches 1.. run scoreboard players remove @s ht.hd.lac 1
execute if score @s ht.ts.lac matches 1.. run scoreboard players remove @s ht.ts.lac 1
execute if score @s ht.al.lac matches 1.. run scoreboard players remove @s ht.al.lac 1
execute if score @s ht.ar.lac matches 1.. run scoreboard players remove @s ht.ar.lac 1
execute if score @s ht.ll.lac matches 1.. run scoreboard players remove @s ht.ll.lac 1
execute if score @s ht.lr.lac matches 1.. run scoreboard players remove @s ht.lr.lac 1
