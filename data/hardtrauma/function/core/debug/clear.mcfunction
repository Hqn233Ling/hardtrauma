## 测试面板 · 清空状态（健康基线）
##
## 六部位 × 六字段全归零、回满血、清掉所有部位标记与冷却，让下一次测试从干净的起点开始。

execute unless entity @s[tag=hqn.active] run tag @s add hqn.active

scoreboard players set @s ht.hd.blunt 0
scoreboard players set @s ht.hd.lac 0
scoreboard players set @s ht.hd.burn 0
scoreboard players set @s ht.hd.ibl 0
scoreboard players set @s ht.hd.inf 0
scoreboard players set @s ht.hd.bleed 0
scoreboard players set @s ht.ts.blunt 0
scoreboard players set @s ht.ts.lac 0
scoreboard players set @s ht.ts.burn 0
scoreboard players set @s ht.ts.ibl 0
scoreboard players set @s ht.ts.inf 0
scoreboard players set @s ht.ts.bleed 0
scoreboard players set @s ht.al.blunt 0
scoreboard players set @s ht.al.lac 0
scoreboard players set @s ht.al.burn 0
scoreboard players set @s ht.al.ibl 0
scoreboard players set @s ht.al.inf 0
scoreboard players set @s ht.al.bleed 0
scoreboard players set @s ht.ar.blunt 0
scoreboard players set @s ht.ar.lac 0
scoreboard players set @s ht.ar.burn 0
scoreboard players set @s ht.ar.ibl 0
scoreboard players set @s ht.ar.inf 0
scoreboard players set @s ht.ar.bleed 0
scoreboard players set @s ht.ll.blunt 0
scoreboard players set @s ht.ll.lac 0
scoreboard players set @s ht.ll.burn 0
scoreboard players set @s ht.ll.ibl 0
scoreboard players set @s ht.ll.inf 0
scoreboard players set @s ht.ll.bleed 0
scoreboard players set @s ht.lr.blunt 0
scoreboard players set @s ht.lr.lac 0
scoreboard players set @s ht.lr.burn 0
scoreboard players set @s ht.lr.ibl 0
scoreboard players set @s ht.lr.inf 0
scoreboard players set @s ht.lr.bleed 0

data merge entity @s {Health:20f}

tag @s remove ht.stop.hd
tag @s remove ht.stop.ts
tag @s remove ht.stop.al
tag @s remove ht.stop.ar
tag @s remove ht.stop.ll
tag @s remove ht.stop.lr
tag @s remove ht.splint.al
tag @s remove ht.splint.ar
tag @s remove ht.splint.ll
tag @s remove ht.splint.lr
tag @s remove ht.frac.al
tag @s remove ht.frac.ar
tag @s remove ht.frac.ll
tag @s remove ht.frac.lr
tag @s remove ht.tq.hd
tag @s remove ht.tq.ts
tag @s remove ht.tq.al
tag @s remove ht.tq.ar
tag @s remove ht.tq.ll
tag @s remove ht.tq.lr
tag @s remove ht.hemo
tag @s remove ht.hemo.hd
tag @s remove ht.hemo.ts
tag @s remove ht.hemo.al
tag @s remove ht.hemo.ar
tag @s remove ht.hemo.ll
tag @s remove ht.hemo.lr
tag @s remove ht.pain.fail

scoreboard players set @s ht.ll.frac 0
scoreboard players set @s ht.lr.frac 0
scoreboard players set @s ht.al.frac 0
scoreboard players set @s ht.ar.frac 0
scoreboard players set @s ht.cd.voice 0
scoreboard players set @s ht.diag.cd 0
scoreboard players set @s ht.hemostat.cd 0
scoreboard players set @s ht.scissors.cd 0
scoreboard players set @s ht.voice.sick 0

function hardtrauma:state/bleed/derive
function hardtrauma:state/pain/recalc
function hardtrauma:core/recalc/effect

tellraw @s [{"text":"[测试]","color":"aqua"},{"text":" 已清空：六部位归零、回满血、标记与冷却全清","color":"gray"}]
