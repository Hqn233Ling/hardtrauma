## 把六部位的全部伤情归零：18 个严重度 + 18 个速率/进度 + 全局失血速率
##
## 同时把上限修饰器拆干净、基础值复位，缓存置 −1 强制下一次 recalc/effect 重挂。
## 只做清零，不推导上限 —— 调用方负责随后调用 recalc/effect。

scoreboard players set @s ht.bleed 0
scoreboard players set @s ht.pain 0

## 上限复位：摘修饰器（含死亡后残留），基础值回到默认 20
## 没挂过的修饰器摘除只是命令失败，函数内静默，所以不需要「挂过没」的判断
attribute @s minecraft:max_health modifier remove hardtrauma:ibl
attribute @s minecraft:max_health modifier remove hardtrauma:inf
attribute @s minecraft:max_health base reset

## 内出血伴随状态复位：三条属性修饰器一并摘掉（死亡后不会自然过期）
attribute @s minecraft:attack_damage modifier remove hardtrauma:ibl_weak
attribute @s minecraft:movement_speed modifier remove hardtrauma:ibl_slow
attribute @s minecraft:jump_strength modifier remove hardtrauma:ibl_jump

## 钝器部位后果复位：腿部各 1 条、手部各 3 条（同样不随死亡过期）
attribute @s minecraft:movement_speed modifier remove hardtrauma:blunt_ll_slow
attribute @s minecraft:movement_speed modifier remove hardtrauma:blunt_lr_slow
attribute @s minecraft:attack_speed modifier remove hardtrauma:blunt_al_atk
attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:blunt_al_ent
attribute @s minecraft:block_interaction_range modifier remove hardtrauma:blunt_al_blk
attribute @s minecraft:attack_speed modifier remove hardtrauma:blunt_ar_atk
attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:blunt_ar_ent
attribute @s minecraft:block_interaction_range modifier remove hardtrauma:blunt_ar_blk

## 包扎部位减益复位：止血标记在下面被撤掉，这里顺手把修饰器也摘干净
attribute @s minecraft:movement_speed modifier remove hardtrauma:bandage_ll_slow
attribute @s minecraft:jump_strength modifier remove hardtrauma:bandage_ll_slow
attribute @s minecraft:step_height modifier remove hardtrauma:bandage_ll_slow
attribute @s minecraft:movement_speed modifier remove hardtrauma:bandage_lr_slow
attribute @s minecraft:jump_strength modifier remove hardtrauma:bandage_lr_slow
attribute @s minecraft:step_height modifier remove hardtrauma:bandage_lr_slow
attribute @s minecraft:attack_speed modifier remove hardtrauma:bandage_al_atk
attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:bandage_al_ent
attribute @s minecraft:block_interaction_range modifier remove hardtrauma:bandage_al_blk
attribute @s minecraft:attack_speed modifier remove hardtrauma:bandage_ar_atk
attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:bandage_ar_ent
attribute @s minecraft:block_interaction_range modifier remove hardtrauma:bandage_ar_blk

## 骨折减益复位：四肢各 3 条（同样不随死亡过期）
attribute @s minecraft:movement_speed modifier remove hardtrauma:frac_ll_slow
attribute @s minecraft:jump_strength modifier remove hardtrauma:frac_ll_slow
attribute @s minecraft:step_height modifier remove hardtrauma:frac_ll_slow
attribute @s minecraft:movement_speed modifier remove hardtrauma:frac_lr_slow
attribute @s minecraft:jump_strength modifier remove hardtrauma:frac_lr_slow
attribute @s minecraft:step_height modifier remove hardtrauma:frac_lr_slow
attribute @s minecraft:attack_speed modifier remove hardtrauma:frac_al_atk
attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:frac_al_ent
attribute @s minecraft:block_interaction_range modifier remove hardtrauma:frac_al_blk
attribute @s minecraft:attack_speed modifier remove hardtrauma:frac_ar_atk
attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:frac_ar_ent
attribute @s minecraft:block_interaction_range modifier remove hardtrauma:frac_ar_blk

## 夹板负担复位：四肢各 3 条（标签在下面一并撤掉）
attribute @s minecraft:movement_speed modifier remove hardtrauma:splint_ll_slow
attribute @s minecraft:jump_strength modifier remove hardtrauma:splint_ll_slow
attribute @s minecraft:step_height modifier remove hardtrauma:splint_ll_slow
attribute @s minecraft:movement_speed modifier remove hardtrauma:splint_lr_slow
attribute @s minecraft:jump_strength modifier remove hardtrauma:splint_lr_slow
attribute @s minecraft:step_height modifier remove hardtrauma:splint_lr_slow
attribute @s minecraft:attack_speed modifier remove hardtrauma:splint_al_atk
attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:splint_al_ent
attribute @s minecraft:block_interaction_range modifier remove hardtrauma:splint_al_blk
attribute @s minecraft:attack_speed modifier remove hardtrauma:splint_ar_atk
attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:splint_ar_ent
attribute @s minecraft:block_interaction_range modifier remove hardtrauma:splint_ar_blk

## 骨折与夹板：标签、愈合计时一并归零（死亡不留下永久残疾）
tag @s remove ht.frac.al
tag @s remove ht.frac.ar
tag @s remove ht.frac.ll
tag @s remove ht.frac.lr
tag @s remove ht.splint.al
tag @s remove ht.splint.ar
tag @s remove ht.splint.ll
tag @s remove ht.splint.lr
scoreboard players set @s ht.al.frac 0
scoreboard players set @s ht.ar.frac 0
scoreboard players set @s ht.ll.frac 0
scoreboard players set @s ht.lr.frac 0

## 止血标记不随分数归零，死亡时一并撤掉（否则该部位以后永不流血）
tag @s remove ht.stop.hd
tag @s remove ht.stop.ts
tag @s remove ht.stop.al
tag @s remove ht.stop.ar
tag @s remove ht.stop.ll
tag @s remove ht.stop.lr

## 止血带同理：死亡即解除，否则复活后还绑着
tag @s remove ht.tq.hd
tag @s remove ht.tq.ts
tag @s remove ht.tq.al
tag @s remove ht.tq.ar
tag @s remove ht.tq.ll
tag @s remove ht.tq.lr

## 听觉反馈残留：周期与两个标签都清掉，复活后从静音开始
scoreboard players set @s ht.fb.period 0
tag @s remove ht.fb.pulse
tag @s remove ht.fb.breathe
tag @s remove ht.tw.show
scoreboard players set @s ht.cd.voice 0
scoreboard players set @s ht.voice.sick 0

## 药物残留：疼痛减免归零（否则复活后还带着上一局的止痛）
scoreboard players set @s ht.pain.relief 0
scoreboard players set @s ht.antiseptic.pick 0

scoreboard players set @s ht.cache.ibl -1
scoreboard players set @s ht.cache.inf -1
scoreboard players set @s ht.chain 0

## 绷带 dialog 的临时选择值一并清掉
scoreboard players set @s ht.bandage.pick 0

## 手术剪刀 dialog 的临时选择值（冷却不必清，它只是个短计时）
scoreboard players set @s ht.scissors.pick 0
scoreboard players set @s ht.scissors.cut 0
scoreboard players set @s ht.busy.t 0
tag @s remove ht.busy
scoreboard players set @s ht.hemostat.pick 0
scoreboard players set @s ht.pos.x 0
scoreboard players set @s ht.pos.y 0
scoreboard players set @s ht.pos.z 0
tag @s remove ht.hemo
tag @s remove ht.hemo.hd
tag @s remove ht.hemo.ts
tag @s remove ht.hemo.al
tag @s remove ht.hemo.ar
tag @s remove ht.hemo.ll
tag @s remove ht.hemo.lr

## 夹板 dialog 的临时选择值
scoreboard players set @s ht.splint.pick 0

## 头
scoreboard players set @s ht.hd.blunt 0
scoreboard players set @s ht.hd.lac 0
scoreboard players set @s ht.hd.burn 0
scoreboard players set @s ht.hd.bleed 0
scoreboard players set @s ht.hd.ibl 0
scoreboard players set @s ht.hd.inf 0

## 躯干
scoreboard players set @s ht.ts.blunt 0
scoreboard players set @s ht.ts.lac 0
scoreboard players set @s ht.ts.burn 0
scoreboard players set @s ht.ts.bleed 0
scoreboard players set @s ht.ts.ibl 0
scoreboard players set @s ht.ts.inf 0

## 左臂
scoreboard players set @s ht.al.blunt 0
scoreboard players set @s ht.al.lac 0
scoreboard players set @s ht.al.burn 0
scoreboard players set @s ht.al.bleed 0
scoreboard players set @s ht.al.ibl 0
scoreboard players set @s ht.al.inf 0

## 右臂
scoreboard players set @s ht.ar.blunt 0
scoreboard players set @s ht.ar.lac 0
scoreboard players set @s ht.ar.burn 0
scoreboard players set @s ht.ar.bleed 0
scoreboard players set @s ht.ar.ibl 0
scoreboard players set @s ht.ar.inf 0

## 左腿
scoreboard players set @s ht.ll.blunt 0
scoreboard players set @s ht.ll.lac 0
scoreboard players set @s ht.ll.burn 0
scoreboard players set @s ht.ll.bleed 0
scoreboard players set @s ht.ll.ibl 0
scoreboard players set @s ht.ll.inf 0

## 右腿
scoreboard players set @s ht.lr.blunt 0
scoreboard players set @s ht.lr.lac 0
scoreboard players set @s ht.lr.burn 0
scoreboard players set @s ht.lr.bleed 0
scoreboard players set @s ht.lr.ibl 0
scoreboard players set @s ht.lr.inf 0
