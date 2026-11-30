## 失血速率派生（速率型）：每秒由各部位撕裂伤严重度重算并覆盖写
##
## lac 0-100 → bleed 0-20，即 ÷5（lac 100 = 该部位满速失血，够把全局速率顶到上限）
## ht.stop.<部位>（包扎）与 ht.hemo.<部位>（止血钳夹持）标签存在时该部位速率归零
## 六部位求和进 ht.bleed（0-20 封顶），bleed/damage 只读这一个数
##
## 钝器与烧伤完全不参与：它们走内出血/感染两条进度，不产生失血
## 只做分数运算，不施加任何效果，也不改严重度

## ── 头 ──
scoreboard players operation @s ht.hd.bleed = @s ht.hd.lac
scoreboard players operation @s ht.hd.bleed /= #bleed.div ht.cfg
execute if entity @s[tag=ht.stop.hd] run scoreboard players set @s ht.hd.bleed 0
execute if entity @s[tag=ht.hemo.hd] run scoreboard players set @s ht.hd.bleed 0
execute if entity @s[tag=ht.tq.hd] run scoreboard players set @s ht.hd.bleed 0

## ── 躯干 ──
scoreboard players operation @s ht.ts.bleed = @s ht.ts.lac
scoreboard players operation @s ht.ts.bleed /= #bleed.div ht.cfg
execute if entity @s[tag=ht.stop.ts] run scoreboard players set @s ht.ts.bleed 0
execute if entity @s[tag=ht.hemo.ts] run scoreboard players set @s ht.ts.bleed 0
execute if entity @s[tag=ht.tq.ts] run scoreboard players set @s ht.ts.bleed 0

## ── 左臂 ──
scoreboard players operation @s ht.al.bleed = @s ht.al.lac
scoreboard players operation @s ht.al.bleed /= #bleed.div ht.cfg
execute if entity @s[tag=ht.stop.al] run scoreboard players set @s ht.al.bleed 0
execute if entity @s[tag=ht.hemo.al] run scoreboard players set @s ht.al.bleed 0
execute if entity @s[tag=ht.tq.al] run scoreboard players set @s ht.al.bleed 0

## ── 右臂 ──
scoreboard players operation @s ht.ar.bleed = @s ht.ar.lac
scoreboard players operation @s ht.ar.bleed /= #bleed.div ht.cfg
execute if entity @s[tag=ht.stop.ar] run scoreboard players set @s ht.ar.bleed 0
execute if entity @s[tag=ht.hemo.ar] run scoreboard players set @s ht.ar.bleed 0
execute if entity @s[tag=ht.tq.ar] run scoreboard players set @s ht.ar.bleed 0

## ── 左腿 ──
scoreboard players operation @s ht.ll.bleed = @s ht.ll.lac
scoreboard players operation @s ht.ll.bleed /= #bleed.div ht.cfg
execute if entity @s[tag=ht.stop.ll] run scoreboard players set @s ht.ll.bleed 0
execute if entity @s[tag=ht.hemo.ll] run scoreboard players set @s ht.ll.bleed 0
execute if entity @s[tag=ht.tq.ll] run scoreboard players set @s ht.ll.bleed 0

## ── 右腿 ──
scoreboard players operation @s ht.lr.bleed = @s ht.lr.lac
scoreboard players operation @s ht.lr.bleed /= #bleed.div ht.cfg
execute if entity @s[tag=ht.stop.lr] run scoreboard players set @s ht.lr.bleed 0
execute if entity @s[tag=ht.hemo.lr] run scoreboard players set @s ht.lr.bleed 0
execute if entity @s[tag=ht.tq.lr] run scoreboard players set @s ht.lr.bleed 0

## ── 汇总：全局失血速率 ──
scoreboard players set @s ht.bleed 0
scoreboard players operation @s ht.bleed += @s ht.hd.bleed
scoreboard players operation @s ht.bleed += @s ht.ts.bleed
scoreboard players operation @s ht.bleed += @s ht.al.bleed
scoreboard players operation @s ht.bleed += @s ht.ar.bleed
scoreboard players operation @s ht.bleed += @s ht.ll.bleed
scoreboard players operation @s ht.bleed += @s ht.lr.bleed
execute if score @s ht.bleed matches 21.. run scoreboard players set @s ht.bleed 20
