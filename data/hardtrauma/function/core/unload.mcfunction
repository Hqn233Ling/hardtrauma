## HardTrauma · 卸载清理
## 清空本数据包产生的全部全局状态：记分板、实体标签、命令存储、队伍、Boss 栏。
## 单个实体或方块自身携带的数据不在此处理。
##
## 维护约定：新增任何 objective / tag / storage / team / bossbar 时，必须在此登记。

## ---- 记分板目标（连带清除所有玩家与该目标相关的分数）----
scoreboard objectives remove ht.bleed

## ---- 伤型严重度：6 部位 × 3 伤型 ----
scoreboard objectives remove ht.hd.blunt
scoreboard objectives remove ht.hd.lac
scoreboard objectives remove ht.hd.burn
scoreboard objectives remove ht.ts.blunt
scoreboard objectives remove ht.ts.lac
scoreboard objectives remove ht.ts.burn
scoreboard objectives remove ht.al.blunt
scoreboard objectives remove ht.al.lac
scoreboard objectives remove ht.al.burn
scoreboard objectives remove ht.ar.blunt
scoreboard objectives remove ht.ar.lac
scoreboard objectives remove ht.ar.burn
scoreboard objectives remove ht.ll.blunt
scoreboard objectives remove ht.ll.lac
scoreboard objectives remove ht.ll.burn
scoreboard objectives remove ht.lr.blunt
scoreboard objectives remove ht.lr.lac
scoreboard objectives remove ht.lr.burn

## ---- 部位速率与进度：6 部位 × 3 ----
scoreboard objectives remove ht.hd.bleed
scoreboard objectives remove ht.hd.ibl
scoreboard objectives remove ht.hd.inf
scoreboard objectives remove ht.ts.bleed
scoreboard objectives remove ht.ts.ibl
scoreboard objectives remove ht.ts.inf
scoreboard objectives remove ht.al.bleed
scoreboard objectives remove ht.al.ibl
scoreboard objectives remove ht.al.inf
scoreboard objectives remove ht.ar.bleed
scoreboard objectives remove ht.ar.ibl
scoreboard objectives remove ht.ar.inf
scoreboard objectives remove ht.ll.bleed
scoreboard objectives remove ht.ll.ibl
scoreboard objectives remove ht.ll.inf
scoreboard objectives remove ht.lr.bleed
scoreboard objectives remove ht.lr.ibl
scoreboard objectives remove ht.lr.inf

scoreboard objectives remove ht.cache.ibl
scoreboard objectives remove ht.cache.inf
scoreboard objectives remove ht.chain
scoreboard objectives remove ht.max.cache
scoreboard objectives remove ht.timer
scoreboard objectives remove ht.init
scoreboard objectives remove ht.const
scoreboard objectives remove ht.diag.cd
scoreboard objectives remove ht.addict
scoreboard objectives remove ht.pain
scoreboard objectives remove ht.pain.relief
scoreboard objectives remove ht.fb.period
scoreboard objectives remove ht.cd.voice
scoreboard objectives remove ht.voice.sick
scoreboard objectives remove ht.bandage.pick
scoreboard objectives remove ht.scissors.pick
scoreboard objectives remove ht.scissors.cut
scoreboard objectives remove ht.hemostat.pick
scoreboard objectives remove ht.tq.pick
scoreboard objectives remove ht.antiseptic.pick
scoreboard objectives remove ht.hemostat.cd
scoreboard objectives remove ht.pos.x
scoreboard objectives remove ht.pos.y
scoreboard objectives remove ht.pos.z
scoreboard objectives remove ht.scissors.cd
scoreboard objectives remove ht.busy.t
scoreboard objectives remove ht.busy.x
scoreboard objectives remove ht.busy.y
scoreboard objectives remove ht.busy.z
scoreboard objectives remove ht.ll.frac
scoreboard objectives remove ht.lr.frac
scoreboard objectives remove ht.al.frac
scoreboard objectives remove ht.ar.frac
scoreboard objectives remove ht.splint.pick
scoreboard objectives remove ht.deaths
scoreboard objectives remove ht.cfg

## ---- 属性修饰器（挂在实体身上，删记分板不会清除，必须显式摘掉）----
## 对所有玩家无条件摘：没挂过的玩家摘除只是命令失败，函数内静默，不需要记账标签
execute as @a run attribute @s minecraft:max_health modifier remove hardtrauma:ibl
execute as @a run attribute @s minecraft:max_health modifier remove hardtrauma:inf
execute as @a run attribute @s minecraft:attack_damage modifier remove hardtrauma:ibl_weak
execute as @a run attribute @s minecraft:movement_speed modifier remove hardtrauma:ibl_slow
execute as @a run attribute @s minecraft:jump_strength modifier remove hardtrauma:ibl_jump
execute as @a run attribute @s minecraft:movement_speed modifier remove hardtrauma:blunt_ll_slow
execute as @a run attribute @s minecraft:movement_speed modifier remove hardtrauma:blunt_lr_slow
execute as @a run attribute @s minecraft:attack_speed modifier remove hardtrauma:blunt_al_atk
execute as @a run attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:blunt_al_ent
execute as @a run attribute @s minecraft:block_interaction_range modifier remove hardtrauma:blunt_al_blk
execute as @a run attribute @s minecraft:attack_speed modifier remove hardtrauma:blunt_ar_atk
execute as @a run attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:blunt_ar_ent
execute as @a run attribute @s minecraft:block_interaction_range modifier remove hardtrauma:blunt_ar_blk
execute as @a run attribute @s minecraft:movement_speed modifier remove hardtrauma:bandage_ll_slow
execute as @a run attribute @s minecraft:jump_strength modifier remove hardtrauma:bandage_ll_slow
execute as @a run attribute @s minecraft:step_height modifier remove hardtrauma:bandage_ll_slow
execute as @a run attribute @s minecraft:movement_speed modifier remove hardtrauma:bandage_lr_slow
execute as @a run attribute @s minecraft:jump_strength modifier remove hardtrauma:bandage_lr_slow
execute as @a run attribute @s minecraft:step_height modifier remove hardtrauma:bandage_lr_slow
execute as @a run attribute @s minecraft:attack_speed modifier remove hardtrauma:bandage_al_atk
execute as @a run attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:bandage_al_ent
execute as @a run attribute @s minecraft:block_interaction_range modifier remove hardtrauma:bandage_al_blk
execute as @a run attribute @s minecraft:attack_speed modifier remove hardtrauma:bandage_ar_atk
execute as @a run attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:bandage_ar_ent
execute as @a run attribute @s minecraft:block_interaction_range modifier remove hardtrauma:bandage_ar_blk
execute as @a run attribute @s minecraft:movement_speed modifier remove hardtrauma:frac_ll_slow
execute as @a run attribute @s minecraft:jump_strength modifier remove hardtrauma:frac_ll_slow
execute as @a run attribute @s minecraft:step_height modifier remove hardtrauma:frac_ll_slow
execute as @a run attribute @s minecraft:movement_speed modifier remove hardtrauma:frac_lr_slow
execute as @a run attribute @s minecraft:jump_strength modifier remove hardtrauma:frac_lr_slow
execute as @a run attribute @s minecraft:step_height modifier remove hardtrauma:frac_lr_slow
execute as @a run attribute @s minecraft:attack_speed modifier remove hardtrauma:frac_al_atk
execute as @a run attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:frac_al_ent
execute as @a run attribute @s minecraft:block_interaction_range modifier remove hardtrauma:frac_al_blk
execute as @a run attribute @s minecraft:attack_speed modifier remove hardtrauma:frac_ar_atk
execute as @a run attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:frac_ar_ent
execute as @a run attribute @s minecraft:block_interaction_range modifier remove hardtrauma:frac_ar_blk
execute as @a run attribute @s minecraft:movement_speed modifier remove hardtrauma:splint_ll_slow
execute as @a run attribute @s minecraft:jump_strength modifier remove hardtrauma:splint_ll_slow
execute as @a run attribute @s minecraft:step_height modifier remove hardtrauma:splint_ll_slow
execute as @a run attribute @s minecraft:movement_speed modifier remove hardtrauma:splint_lr_slow
execute as @a run attribute @s minecraft:jump_strength modifier remove hardtrauma:splint_lr_slow
execute as @a run attribute @s minecraft:step_height modifier remove hardtrauma:splint_lr_slow
execute as @a run attribute @s minecraft:attack_speed modifier remove hardtrauma:splint_al_atk
execute as @a run attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:splint_al_ent
execute as @a run attribute @s minecraft:block_interaction_range modifier remove hardtrauma:splint_al_blk
execute as @a run attribute @s minecraft:attack_speed modifier remove hardtrauma:splint_ar_atk
execute as @a run attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:splint_ar_ent
execute as @a run attribute @s minecraft:block_interaction_range modifier remove hardtrauma:splint_ar_blk
execute as @a run attribute @s minecraft:max_health base reset

## ---- 实体标签（玩家与生物）----
tag @e remove ht.internal
tag @e remove ht.diag
tag @e remove ht.pain.fail
tag @a remove ht.fb.pulse
tag @a remove ht.fb.breathe
tag @e remove ht.loosen
tag @a remove ht.tw.show
tag @e remove ht.busy
## 逐字显示器的 storage（重载后从空开始，避免残留半句台词）
data remove storage hardtrauma:type text
data remove storage hardtrauma:type pending
## 台词库与挑选时的宏参数
data remove storage hardtrauma:voice lib
data remove storage hardtrauma:voice arg
data remove storage hardtrauma:type n
data remove storage hardtrauma:type shown

## 全身伤型的播报中转（event/global/add → say；每次触发都会覆盖，unload 时清掉）
data remove storage hardtrauma:global n
data remove storage hardtrauma:global label
data remove storage hardtrauma:global stat

## ---- 止血钳夹持标签（部位标签 + 汇总标签）----
tag @e remove ht.hemo
tag @e remove ht.hemo.hd
tag @e remove ht.tq.hd
tag @e remove ht.hemo.ts
tag @e remove ht.tq.ts
tag @e remove ht.hemo.al
tag @e remove ht.tq.al
tag @e remove ht.hemo.ar
tag @e remove ht.tq.ar
tag @e remove ht.hemo.ll
tag @e remove ht.tq.ll
tag @e remove ht.hemo.lr
tag @e remove ht.tq.lr

## ---- 骨折标签（独立系统，按部位登记）----
tag @e remove ht.frac.hd
tag @e remove ht.frac.ts
tag @e remove ht.frac.al
tag @e remove ht.frac.ar
tag @e remove ht.frac.ll
tag @e remove ht.frac.lr

## ---- 夹板标签（固定住骨折，计时照走）----
tag @e remove ht.splint.al
tag @e remove ht.splint.ar
tag @e remove ht.splint.ll
tag @e remove ht.splint.lr

## ---- 止血标签（按部位压制该部位失血速率，由治疗物品打上）----
tag @e remove ht.stop.hd
tag @e remove ht.stop.ts
tag @e remove ht.stop.al
tag @e remove ht.stop.ar
tag @e remove ht.stop.ll
tag @e remove ht.stop.lr

## ---- 总开关标签 ----
tag @e remove hqn.active
tag @e remove hqn.stop

## ---- 命令存储（宏参数）----
data remove storage hardtrauma:calc args

## ---- 队伍 ----
## 本包当前未使用队伍

## ---- 界面 ----
## 关掉可能还开着的 dialog（绷带部位选择），避免卸载后残留一个失效的窗口
dialog clear @a

## ---- Boss 栏 ----
## 本包当前未使用 Boss 栏（HUD 暂缓）
