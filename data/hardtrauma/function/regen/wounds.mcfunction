## 伤口自愈：每 30 秒把每个严重度降 1，最低 0
##
## 严重度归零后对应伤型不再驱动内出血 / 感染累积。
## 只负责降严重度，不重算后果 —— 调用方随后调用 recalc/effect。

## 钝器
execute if score @s ht.hd.blunt matches 1.. run scoreboard players remove @s ht.hd.blunt 1
execute if score @s ht.ts.blunt matches 1.. run scoreboard players remove @s ht.ts.blunt 1
execute if score @s ht.al.blunt matches 1.. run scoreboard players remove @s ht.al.blunt 1
execute if score @s ht.ar.blunt matches 1.. run scoreboard players remove @s ht.ar.blunt 1
execute if score @s ht.ll.blunt matches 1.. run scoreboard players remove @s ht.ll.blunt 1
execute if score @s ht.lr.blunt matches 1.. run scoreboard players remove @s ht.lr.blunt 1

## 撕裂
execute if score @s ht.hd.lac matches 1.. run scoreboard players remove @s ht.hd.lac 1
execute if score @s ht.ts.lac matches 1.. run scoreboard players remove @s ht.ts.lac 1
execute if score @s ht.al.lac matches 1.. run scoreboard players remove @s ht.al.lac 1
execute if score @s ht.ar.lac matches 1.. run scoreboard players remove @s ht.ar.lac 1
execute if score @s ht.ll.lac matches 1.. run scoreboard players remove @s ht.ll.lac 1
execute if score @s ht.lr.lac matches 1.. run scoreboard players remove @s ht.lr.lac 1

## 撕裂归零后撤掉该部位的止血标记：绷带打的 ht.stop 只负责「这个伤口别再流血」，
## 伤口好了标记就该走，否则该部位以后新受的伤也永远不会流血
execute if score @s ht.hd.lac matches ..0 run tag @s remove ht.stop.hd
execute if score @s ht.ts.lac matches ..0 run tag @s remove ht.stop.ts
execute if score @s ht.al.lac matches ..0 run tag @s remove ht.stop.al
execute if score @s ht.ar.lac matches ..0 run tag @s remove ht.stop.ar
execute if score @s ht.ll.lac matches ..0 run tag @s remove ht.stop.ll
execute if score @s ht.lr.lac matches ..0 run tag @s remove ht.stop.lr

## 烧伤
execute if score @s ht.hd.burn matches 1.. run scoreboard players remove @s ht.hd.burn 1
execute if score @s ht.ts.burn matches 1.. run scoreboard players remove @s ht.ts.burn 1
execute if score @s ht.al.burn matches 1.. run scoreboard players remove @s ht.al.burn 1
execute if score @s ht.ar.burn matches 1.. run scoreboard players remove @s ht.ar.burn 1
execute if score @s ht.ll.burn matches 1.. run scoreboard players remove @s ht.ll.burn 1
execute if score @s ht.lr.burn matches 1.. run scoreboard players remove @s ht.lr.burn 1
