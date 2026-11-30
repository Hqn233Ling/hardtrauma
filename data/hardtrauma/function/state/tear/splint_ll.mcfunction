## 左腿：钝器伤会震松夹板（任意程度 50%）
##
## 夹板靠木板与绑带夹住，被砸中就会滑脱；撕裂伤不影响夹板（那是绷带的事）。
## 掷点只在标记存在时进行；撤标签后骨折减益回来、愈合计时暂停在原秒数。
## 只有「当时确实绑着、且这一掷命中」才摘标签并播报。
## 用临时标记 ht.loosen 传递这一掷的结果 —— 原来写成「掷点命中 + unless 标签」，
## 在没有绑东西时也成立（#roll 停在 0，恒 ≤ 阈值），于是空手挨打也会报「刚被震松」。
scoreboard players set #roll ht.const 0
tag @s remove ht.loosen
execute if entity @s[tag=ht.splint.ll] store result score #roll ht.const run random value 1..100
execute if entity @s[tag=ht.splint.ll] if score #roll ht.const <= #p.loosen ht.cfg run tag @s add ht.loosen
execute if entity @s[tag=ht.loosen] run tag @s remove ht.splint.ll
execute if entity @s[tag=ht.loosen] run tellraw @s [{"text":"[夹板]","color":"gold"},{"text":" 左腿：夹板被钝器伤震松，骨折减益回来、愈合计时暂停","color":"red"}]
execute if entity @s[tag=ht.loosen] run playsound minecraft:block.wood.break player @s ~ ~ ~ 0.5 1.1
tag @s remove ht.loosen

