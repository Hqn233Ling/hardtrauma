## 四肢骨折的减益：骨折且没有夹板固定的部位，六条属性一律 ×0.3（−70%），每秒对账一次
##
## 腿：movement_speed / jump_strength / step_height
## 手：attack_speed / entity_interaction_range / block_interaction_range
##
## 一律用 add_multiplied_total（−0.7）：骨折是「这条肢体的能力整体掉到三成」，
## 所以触及距离也按比例掉（实体 3.0 → 0.9、方块 4.5 → 1.35），与钝器伤用加法扣绝对值不同：
## 钝器扣的是「固定多难够到」，骨折扣的是「这条胳膊废了七成」。
##
## 修饰器 ID 与钝器伤、包扎都分开（frac_*），三者可叠加；
## 叠加到超过 −100% 时由属性自身的下限截断（移速最低 0），所以重伤+骨折会接近瘫痪。
##
## 与 recalc/blunt、recalc/bandage 同一套做法：先无条件摘净，再按标签重挂。
## 没挂过的玩家摘除只是命令失败，函数内静默，不需要记账标签。
## 夹板标签 ht.splint.<部位> 存在时该部位视为已固定，不再挂减益（但仍持有骨折标签，计时继续走）。

## ---- 摘掉上一轮 ----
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

## ---- 左腿 ----
execute if entity @s[tag=ht.frac.ll,tag=!ht.splint.ll] run attribute @s minecraft:movement_speed modifier add hardtrauma:frac_ll_slow -0.7 add_multiplied_total
execute if entity @s[tag=ht.frac.ll,tag=!ht.splint.ll] run attribute @s minecraft:jump_strength modifier add hardtrauma:frac_ll_slow -1 add_multiplied_total
execute if entity @s[tag=ht.frac.ll,tag=!ht.splint.ll] run attribute @s minecraft:step_height modifier add hardtrauma:frac_ll_slow -0.7 add_multiplied_total

## ---- 右腿 ----
execute if entity @s[tag=ht.frac.lr,tag=!ht.splint.lr] run attribute @s minecraft:movement_speed modifier add hardtrauma:frac_lr_slow -0.7 add_multiplied_total
execute if entity @s[tag=ht.frac.lr,tag=!ht.splint.lr] run attribute @s minecraft:jump_strength modifier add hardtrauma:frac_lr_slow -1 add_multiplied_total
execute if entity @s[tag=ht.frac.lr,tag=!ht.splint.lr] run attribute @s minecraft:step_height modifier add hardtrauma:frac_lr_slow -0.7 add_multiplied_total

## ---- 左臂 ----
execute if entity @s[tag=ht.frac.al,tag=!ht.splint.al] run attribute @s minecraft:attack_speed modifier add hardtrauma:frac_al_atk -0.7 add_multiplied_total
execute if entity @s[tag=ht.frac.al,tag=!ht.splint.al] run attribute @s minecraft:entity_interaction_range modifier add hardtrauma:frac_al_ent -0.7 add_multiplied_total
execute if entity @s[tag=ht.frac.al,tag=!ht.splint.al] run attribute @s minecraft:block_interaction_range modifier add hardtrauma:frac_al_blk -0.7 add_multiplied_total

## ---- 右臂 ----
execute if entity @s[tag=ht.frac.ar,tag=!ht.splint.ar] run attribute @s minecraft:attack_speed modifier add hardtrauma:frac_ar_atk -0.7 add_multiplied_total
execute if entity @s[tag=ht.frac.ar,tag=!ht.splint.ar] run attribute @s minecraft:entity_interaction_range modifier add hardtrauma:frac_ar_ent -0.7 add_multiplied_total
execute if entity @s[tag=ht.frac.ar,tag=!ht.splint.ar] run attribute @s minecraft:block_interaction_range modifier add hardtrauma:frac_ar_blk -0.7 add_multiplied_total
