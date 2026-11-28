## 右臂：撕裂伤会扯松包扎（任意程度 50%）
##
## 绷带是靠缠住的，伤口继续被扯，纱布就会滑脱。掷点只在标记存在时进行。
## 夹板不看撕裂伤（那由钝器伤震松，见 tear/splint_ar）。
## 撤标签后的失血与减益由下一轮每秒对账读到（最多 1 秒）。
scoreboard players set #roll ht.const 0
execute if entity @s[tag=ht.stop.ar] store result score #roll ht.const run random value 1..100
execute if entity @s[tag=ht.stop.ar] if score #roll ht.const <= #p.loosen ht.cfg run tag @s remove ht.stop.ar
execute if score #roll ht.const <= #p.loosen ht.cfg unless entity @s[tag=ht.stop.ar] run tellraw @s [{"text":"[绷带]","color":"gold"},{"text":" 右臂：包扎被撕裂伤扯松，止血失效","color":"red"}]
