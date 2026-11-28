## 伤口自愈：每 30 秒把每个严重度降 1，最低 0
##
## 严重度归零后对应伤型不再驱动内出血 / 感染累积。
## 只负责降严重度，不重算后果 —— 调用方随后调用 recalc/effect。

## 钝器
execute if score @s ht.hd.blunt matches 1.. run scoreboard players operation @s ht.hd.blunt -= #regen.wound ht.cfg
execute if score @s ht.ts.blunt matches 1.. run scoreboard players operation @s ht.ts.blunt -= #regen.wound ht.cfg
execute if score @s ht.al.blunt matches 1.. run scoreboard players operation @s ht.al.blunt -= #regen.wound ht.cfg
execute if score @s ht.ar.blunt matches 1.. run scoreboard players operation @s ht.ar.blunt -= #regen.wound ht.cfg
execute if score @s ht.ll.blunt matches 1.. run scoreboard players operation @s ht.ll.blunt -= #regen.wound ht.cfg
execute if score @s ht.lr.blunt matches 1.. run scoreboard players operation @s ht.lr.blunt -= #regen.wound ht.cfg

## 撕裂
execute if score @s ht.hd.lac matches 1.. run scoreboard players operation @s ht.hd.lac -= #regen.wound ht.cfg
execute if score @s ht.ts.lac matches 1.. run scoreboard players operation @s ht.ts.lac -= #regen.wound ht.cfg
execute if score @s ht.al.lac matches 1.. run scoreboard players operation @s ht.al.lac -= #regen.wound ht.cfg
execute if score @s ht.ar.lac matches 1.. run scoreboard players operation @s ht.ar.lac -= #regen.wound ht.cfg
execute if score @s ht.ll.lac matches 1.. run scoreboard players operation @s ht.ll.lac -= #regen.wound ht.cfg
execute if score @s ht.lr.lac matches 1.. run scoreboard players operation @s ht.lr.lac -= #regen.wound ht.cfg

## 撕裂归零后撤掉该部位的止血标记：绷带打的 ht.stop 只负责「这个伤口别再流血」，
## 伤口好了标记就该走，否则该部位以后新受的伤也永远不会流血
execute if score @s ht.hd.lac matches ..0 run tag @s remove ht.stop.hd
execute if score @s ht.ts.lac matches ..0 run tag @s remove ht.stop.ts
execute if score @s ht.al.lac matches ..0 run tag @s remove ht.stop.al
execute if score @s ht.ar.lac matches ..0 run tag @s remove ht.stop.ar
execute if score @s ht.ll.lac matches ..0 run tag @s remove ht.stop.ll
execute if score @s ht.lr.lac matches ..0 run tag @s remove ht.stop.lr

## 烧伤
execute if score @s ht.hd.burn matches 1.. run scoreboard players operation @s ht.hd.burn -= #regen.wound ht.cfg
execute if score @s ht.ts.burn matches 1.. run scoreboard players operation @s ht.ts.burn -= #regen.wound ht.cfg
execute if score @s ht.al.burn matches 1.. run scoreboard players operation @s ht.al.burn -= #regen.wound ht.cfg
execute if score @s ht.ar.burn matches 1.. run scoreboard players operation @s ht.ar.burn -= #regen.wound ht.cfg
execute if score @s ht.ll.burn matches 1.. run scoreboard players operation @s ht.ll.burn -= #regen.wound ht.cfg
execute if score @s ht.lr.burn matches 1.. run scoreboard players operation @s ht.lr.burn -= #regen.wound ht.cfg
