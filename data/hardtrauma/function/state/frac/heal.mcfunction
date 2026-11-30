## 骨折愈合计时：四肢各自一条，只有「骨折 + 夹板固定」同时成立的部位才走表
##
## 每秒 +1，满 120 秒（2 分钟）痊愈：撤掉骨折标签，计时归零。
## 拆掉夹板则计时暂停（不归零），重新固定后从原处继续。
## 减益由 recalc/frac 每秒对账，标签一撤下一秒就恢复，这里不必再摘修饰器。

## ---- 左腿 ----
execute as @a[tag=ht.frac.ll,tag=ht.splint.ll,tag=hqn.active] run scoreboard players operation @s ht.ll.frac += #frac.heal ht.cfg
execute as @a[scores={ht.ll.frac=120..}] run tag @s remove ht.frac.ll
execute as @a[scores={ht.ll.frac=120..}] run tellraw @s [{"text":"[骨折]","color":"green"},{"text":" 左腿已愈合","color":"gray"}]
execute as @a[scores={ht.ll.frac=120..}] run playsound minecraft:block.amethyst_block.chime player @s ~ ~ ~ 0.6 1.2
execute as @a[scores={ht.ll.frac=120..}] run scoreboard players set @s ht.ll.frac 0

## ---- 右腿 ----
execute as @a[tag=ht.frac.lr,tag=ht.splint.lr,tag=hqn.active] run scoreboard players operation @s ht.lr.frac += #frac.heal ht.cfg
execute as @a[scores={ht.lr.frac=120..}] run tag @s remove ht.frac.lr
execute as @a[scores={ht.lr.frac=120..}] run tellraw @s [{"text":"[骨折]","color":"green"},{"text":" 右腿已愈合","color":"gray"}]
execute as @a[scores={ht.lr.frac=120..}] run playsound minecraft:block.amethyst_block.chime player @s ~ ~ ~ 0.6 1.2
execute as @a[scores={ht.lr.frac=120..}] run scoreboard players set @s ht.lr.frac 0

## ---- 左臂 ----
execute as @a[tag=ht.frac.al,tag=ht.splint.al,tag=hqn.active] run scoreboard players operation @s ht.al.frac += #frac.heal ht.cfg
execute as @a[scores={ht.al.frac=120..}] run tag @s remove ht.frac.al
execute as @a[scores={ht.al.frac=120..}] run tellraw @s [{"text":"[骨折]","color":"green"},{"text":" 左臂已愈合","color":"gray"}]
execute as @a[scores={ht.al.frac=120..}] run playsound minecraft:block.amethyst_block.chime player @s ~ ~ ~ 0.6 1.2
execute as @a[scores={ht.al.frac=120..}] run scoreboard players set @s ht.al.frac 0

## ---- 右臂 ----
execute as @a[tag=ht.frac.ar,tag=ht.splint.ar,tag=hqn.active] run scoreboard players operation @s ht.ar.frac += #frac.heal ht.cfg
execute as @a[scores={ht.ar.frac=120..}] run tag @s remove ht.frac.ar
execute as @a[scores={ht.ar.frac=120..}] run tellraw @s [{"text":"[骨折]","color":"green"},{"text":" 右臂已愈合","color":"gray"}]
execute as @a[scores={ht.ar.frac=120..}] run playsound minecraft:block.amethyst_block.chime player @s ~ ~ ~ 0.6 1.2
execute as @a[scores={ht.ar.frac=120..}] run scoreboard players set @s ht.ar.frac 0
