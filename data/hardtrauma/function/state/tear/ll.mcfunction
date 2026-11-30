## 左腿：撕裂伤会扯松包扎（任意程度 50%）
##
## 绷带是靠缠住的，伤口继续被扯，纱布就会滑脱。掷点只在标记存在时进行。
## 夹板不看撕裂伤（那由钝器伤震松，见 tear/splint_ll）。
## 撤标签后的失血与减益由下一轮每秒对账读到（最多 1 秒）。
## 只有「当时确实绑着、且这一掷命中」才摘标签并播报。
## 用临时标记 ht.loosen 传递这一掷的结果 —— 原来写成「掷点命中 + unless 标签」，
## 在没有绑东西时也成立（#roll 停在 0，恒 ≤ 阈值），于是空手挨打也会报「刚被震松」。
scoreboard players set #roll ht.const 0
tag @s remove ht.loosen
execute if entity @s[tag=ht.stop.ll] store result score #roll ht.const run random value 1..100
execute if entity @s[tag=ht.stop.ll] if score #roll ht.const <= #p.loosen ht.cfg run tag @s add ht.loosen
execute if entity @s[tag=ht.loosen] run tag @s remove ht.stop.ll
execute if entity @s[tag=ht.loosen] run tellraw @s [{"text":"[绷带]","color":"gold"},{"text":" 左腿：包扎被撕裂伤扯松，止血失效","color":"red"}]
execute if entity @s[tag=ht.loosen] run playsound minecraft:block.wool.break player @s ~ ~ ~ 0.5 1.1
tag @s remove ht.loosen

