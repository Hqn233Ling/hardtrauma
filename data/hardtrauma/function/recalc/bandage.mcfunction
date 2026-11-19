## 包扎部位的减益：被绷带处理过的部位（ht.stop.<部位>）按钝器伤 I 级处理，每秒对账一次
##
## 腿：movement_speed / jump_strength / step_height 各 −10%
## 手：attack_speed −10%，实体触及 −0.5，方块触及 −0.5
## 头：钝器 I 级只有概率失明、没有属性修饰器，所以包扎头部不产生属性减益
##
## 修饰器 ID 与钝器伤分开（bandage_*）：两者可以叠，包扎 + 钝器 I 级 = 腿 −20%
## 与 recalc/blunt 同一套做法：先无条件摘净，再按标签重挂。
## 没挂过的玩家摘除只是命令失败，函数内静默，不需要「挂过没」的记账标签。
## 标记本身由 item/bandage/<部位> 打上、由 regen/wounds（撕裂归零）与 player/reset 撤掉，
## 所以这个减益的生命周期就是「该部位的伤口被包扎着」。

## ---- 摘掉上一轮 ----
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

## ---- 左腿 ----
execute if entity @s[tag=ht.stop.ll] run attribute @s minecraft:movement_speed modifier add hardtrauma:bandage_ll_slow -0.1 add_multiplied_total
execute if entity @s[tag=ht.stop.ll] run attribute @s minecraft:jump_strength modifier add hardtrauma:bandage_ll_slow -0.1 add_multiplied_total
execute if entity @s[tag=ht.stop.ll] run attribute @s minecraft:step_height modifier add hardtrauma:bandage_ll_slow -0.1 add_multiplied_total

## ---- 右腿 ----
execute if entity @s[tag=ht.stop.lr] run attribute @s minecraft:movement_speed modifier add hardtrauma:bandage_lr_slow -0.1 add_multiplied_total
execute if entity @s[tag=ht.stop.lr] run attribute @s minecraft:jump_strength modifier add hardtrauma:bandage_lr_slow -0.1 add_multiplied_total
execute if entity @s[tag=ht.stop.lr] run attribute @s minecraft:step_height modifier add hardtrauma:bandage_lr_slow -0.1 add_multiplied_total

## ---- 左臂 ----
execute if entity @s[tag=ht.stop.al] run attribute @s minecraft:attack_speed modifier add hardtrauma:bandage_al_atk -0.1 add_multiplied_total
execute if entity @s[tag=ht.stop.al] run attribute @s minecraft:entity_interaction_range modifier add hardtrauma:bandage_al_ent -0.5 add_value
execute if entity @s[tag=ht.stop.al] run attribute @s minecraft:block_interaction_range modifier add hardtrauma:bandage_al_blk -0.5 add_value

## ---- 右臂 ----
execute if entity @s[tag=ht.stop.ar] run attribute @s minecraft:attack_speed modifier add hardtrauma:bandage_ar_atk -0.1 add_multiplied_total
execute if entity @s[tag=ht.stop.ar] run attribute @s minecraft:entity_interaction_range modifier add hardtrauma:bandage_ar_ent -0.5 add_value
execute if entity @s[tag=ht.stop.ar] run attribute @s minecraft:block_interaction_range modifier add hardtrauma:bandage_ar_blk -0.5 add_value
