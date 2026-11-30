## 止血带：生效部位每秒内出血 +1
##
## 放在 core/second 里 state/progress/grow（内出血 ×1.5）**之后**调用，
## 否则这 +1 会被那一次的 ×1.5 复利放大。
##
## 只用标签判定，不需要计时器：止血带不会自己解除（设计如此），
## 解除全部由玩家动作触发 —— 剪刀、或用绷带 / 夹板 / 止血钳处理该部位。

execute if entity @s[tag=ht.tq.hd] run scoreboard players operation @s ht.hd.ibl += #med.tq.ibl ht.cfg
execute if entity @s[tag=ht.tq.ts] run scoreboard players operation @s ht.ts.ibl += #med.tq.ibl ht.cfg
execute if entity @s[tag=ht.tq.al] run scoreboard players operation @s ht.al.ibl += #med.tq.ibl ht.cfg
execute if entity @s[tag=ht.tq.ar] run scoreboard players operation @s ht.ar.ibl += #med.tq.ibl ht.cfg
execute if entity @s[tag=ht.tq.ll] run scoreboard players operation @s ht.ll.ibl += #med.tq.ibl ht.cfg
execute if entity @s[tag=ht.tq.lr] run scoreboard players operation @s ht.lr.ibl += #med.tq.ibl ht.cfg

## 封顶走统一上限（#cap），与其它伤型一致
execute if score @s ht.hd.ibl > #cap ht.cfg run scoreboard players set @s ht.hd.ibl 100
execute if score @s ht.ts.ibl > #cap ht.cfg run scoreboard players set @s ht.ts.ibl 100
execute if score @s ht.al.ibl > #cap ht.cfg run scoreboard players set @s ht.al.ibl 100
execute if score @s ht.ar.ibl > #cap ht.cfg run scoreboard players set @s ht.ar.ibl 100
execute if score @s ht.ll.ibl > #cap ht.cfg run scoreboard players set @s ht.ll.ibl 100
execute if score @s ht.lr.ibl > #cap ht.cfg run scoreboard players set @s ht.lr.ibl 100
