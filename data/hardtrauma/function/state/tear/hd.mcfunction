## 头部：撕裂伤会扯松包扎（任意程度 50%）
##
## 绷带是靠缠住的，伤口继续被扯，纱布就会滑脱。掷点只在标记存在时进行。
## 撤标签后的失血与减益由下一轮每秒对账读到（最多 1 秒），这里不重复算。
scoreboard players set #roll ht.const 0
execute if entity @s[tag=ht.stop.hd] store result score #roll ht.const run random value 1..100
execute if entity @s[tag=ht.stop.hd] if score #roll ht.const <= #p.loosen ht.cfg run tag @s remove ht.stop.hd
execute if score #roll ht.const <= #p.loosen ht.cfg unless entity @s[tag=ht.stop.hd] run tellraw @s [{"text":"[绷带]","color":"gold"},{"text":" 头部：包扎被撕裂伤扯松，止血失效","color":"red"}]
