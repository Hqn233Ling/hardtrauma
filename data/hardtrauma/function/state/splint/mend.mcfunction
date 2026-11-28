## 夹板固定中的肢体：每秒钝器伤 −1（最低 0）
##
## 骨折的意义是错位的骨头一直在自我伤害，夹板把它固定住，钝器伤才会开始退。
## 只有打了夹板的肢体走这条；头与躯干永远不会被固定，不受影响。
## 只负责降严重度，不重算后果 —— 调用方随后调用 recalc/effect（同一秒内生效）。

execute if entity @s[tag=ht.splint.ll] if score @s ht.ll.blunt matches 1.. run scoreboard players operation @s ht.ll.blunt -= #mend.splint ht.cfg
execute if entity @s[tag=ht.splint.lr] if score @s ht.lr.blunt matches 1.. run scoreboard players operation @s ht.lr.blunt -= #mend.splint ht.cfg
execute if entity @s[tag=ht.splint.al] if score @s ht.al.blunt matches 1.. run scoreboard players operation @s ht.al.blunt -= #mend.splint ht.cfg
execute if entity @s[tag=ht.splint.ar] if score @s ht.ar.blunt matches 1.. run scoreboard players operation @s ht.ar.blunt -= #mend.splint ht.cfg
