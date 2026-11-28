## 包扎收口：打了绷带（ht.stop）的部位每秒撕裂伤 −1（最低 0）
##
## 绷带只负责把伤口按住止血，真正合口靠这段每秒结算；伤口归零的同一秒顺手撤掉 ht.stop，
## 包扎减益随即失效，该部位以后新受的伤也会重新流血（判据与 regen/wounds 一致）。
## 只负责降严重度，不重算后果 —— 调用方随后调用 recalc/effect，同一秒内读到新数值。

execute if entity @s[tag=ht.stop.hd] if score @s ht.hd.lac matches 1.. run scoreboard players operation @s ht.hd.lac -= #mend.bandage ht.cfg
execute if entity @s[tag=ht.stop.ts] if score @s ht.ts.lac matches 1.. run scoreboard players operation @s ht.ts.lac -= #mend.bandage ht.cfg
execute if entity @s[tag=ht.stop.al] if score @s ht.al.lac matches 1.. run scoreboard players operation @s ht.al.lac -= #mend.bandage ht.cfg
execute if entity @s[tag=ht.stop.ar] if score @s ht.ar.lac matches 1.. run scoreboard players operation @s ht.ar.lac -= #mend.bandage ht.cfg
execute if entity @s[tag=ht.stop.ll] if score @s ht.ll.lac matches 1.. run scoreboard players operation @s ht.ll.lac -= #mend.bandage ht.cfg
execute if entity @s[tag=ht.stop.lr] if score @s ht.lr.lac matches 1.. run scoreboard players operation @s ht.lr.lac -= #mend.bandage ht.cfg
