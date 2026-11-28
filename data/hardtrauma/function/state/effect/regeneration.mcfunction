## 生命恢复：每秒六部位内出血 −1、撕裂伤 −1（最低 0）
##
## 内出血压低上限，恢复效果相当于把出血点慢慢吸收；撕裂伤同时收口。
## 只降分数，后果由 recalc/effect 在同一秒内重算。

## 内出血
execute if score @s ht.hd.ibl >= #potion.ibl ht.cfg run scoreboard players operation @s ht.hd.ibl -= #potion.ibl ht.cfg
execute if score @s ht.ts.ibl >= #potion.ibl ht.cfg run scoreboard players operation @s ht.ts.ibl -= #potion.ibl ht.cfg
execute if score @s ht.al.ibl >= #potion.ibl ht.cfg run scoreboard players operation @s ht.al.ibl -= #potion.ibl ht.cfg
execute if score @s ht.ar.ibl >= #potion.ibl ht.cfg run scoreboard players operation @s ht.ar.ibl -= #potion.ibl ht.cfg
execute if score @s ht.ll.ibl >= #potion.ibl ht.cfg run scoreboard players operation @s ht.ll.ibl -= #potion.ibl ht.cfg
execute if score @s ht.lr.ibl >= #potion.ibl ht.cfg run scoreboard players operation @s ht.lr.ibl -= #potion.ibl ht.cfg

## 撕裂伤
execute if score @s ht.hd.lac >= #potion.lac ht.cfg run scoreboard players operation @s ht.hd.lac -= #potion.lac ht.cfg
execute if score @s ht.ts.lac >= #potion.lac ht.cfg run scoreboard players operation @s ht.ts.lac -= #potion.lac ht.cfg
execute if score @s ht.al.lac >= #potion.lac ht.cfg run scoreboard players operation @s ht.al.lac -= #potion.lac ht.cfg
execute if score @s ht.ar.lac >= #potion.lac ht.cfg run scoreboard players operation @s ht.ar.lac -= #potion.lac ht.cfg
execute if score @s ht.ll.lac >= #potion.lac ht.cfg run scoreboard players operation @s ht.ll.lac -= #potion.lac ht.cfg
execute if score @s ht.lr.lac >= #potion.lac ht.cfg run scoreboard players operation @s ht.lr.lac -= #potion.lac ht.cfg
