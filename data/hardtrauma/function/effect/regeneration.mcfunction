## 生命恢复：每秒六部位内出血 −1、撕裂伤 −1（最低 0）
##
## 内出血压低上限，恢复效果相当于把出血点慢慢吸收；撕裂伤同时收口。
## 只降分数，后果由 recalc/effect 在同一秒内重算。

## 内出血
execute if score @s ht.hd.ibl matches 5.. run scoreboard players remove @s ht.hd.ibl 5
execute if score @s ht.ts.ibl matches 5.. run scoreboard players remove @s ht.ts.ibl 5
execute if score @s ht.al.ibl matches 5.. run scoreboard players remove @s ht.al.ibl 5
execute if score @s ht.ar.ibl matches 5.. run scoreboard players remove @s ht.ar.ibl 5
execute if score @s ht.ll.ibl matches 5.. run scoreboard players remove @s ht.ll.ibl 5
execute if score @s ht.lr.ibl matches 5.. run scoreboard players remove @s ht.lr.ibl 5

## 撕裂伤
execute if score @s ht.hd.lac matches 2.. run scoreboard players remove @s ht.hd.lac 2
execute if score @s ht.ts.lac matches 2.. run scoreboard players remove @s ht.ts.lac 2
execute if score @s ht.al.lac matches 2.. run scoreboard players remove @s ht.al.lac 2
execute if score @s ht.ar.lac matches 2.. run scoreboard players remove @s ht.ar.lac 2
execute if score @s ht.ll.lac matches 2.. run scoreboard players remove @s ht.ll.lac 2
execute if score @s ht.lr.lac matches 2.. run scoreboard players remove @s ht.lr.lac 2
