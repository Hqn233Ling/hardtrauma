## 总开关 · 关闭：该玩家退出状态计算
##
## 用法：execute as <玩家> run function hardtrauma:core/player/off
## 只摘「计算产生的东西」：属性修饰器与上限缓存。身体数据（18 个严重度、速率、进度、
## 部位标签、成瘾）原样保留，重新开启后从原值继续。
##
## 摘除不存在的修饰器只会让该条命令失败，函数内静默，所以不需要「挂过没」的判断。

tag @s remove hqn.active

## 上限回到默认 20，基础值不动
attribute @s minecraft:attack_damage modifier remove hardtrauma:ibl_weak
attribute @s minecraft:attack_speed modifier remove hardtrauma:bandage_al_atk
attribute @s minecraft:attack_speed modifier remove hardtrauma:bandage_ar_atk
attribute @s minecraft:attack_speed modifier remove hardtrauma:blunt_al_atk
attribute @s minecraft:attack_speed modifier remove hardtrauma:blunt_ar_atk
attribute @s minecraft:attack_speed modifier remove hardtrauma:frac_al_atk
attribute @s minecraft:attack_speed modifier remove hardtrauma:frac_ar_atk
attribute @s minecraft:attack_speed modifier remove hardtrauma:splint_al_atk
attribute @s minecraft:attack_speed modifier remove hardtrauma:splint_ar_atk
attribute @s minecraft:block_interaction_range modifier remove hardtrauma:bandage_al_blk
attribute @s minecraft:block_interaction_range modifier remove hardtrauma:bandage_ar_blk
attribute @s minecraft:block_interaction_range modifier remove hardtrauma:blunt_al_blk
attribute @s minecraft:block_interaction_range modifier remove hardtrauma:blunt_ar_blk
attribute @s minecraft:block_interaction_range modifier remove hardtrauma:frac_al_blk
attribute @s minecraft:block_interaction_range modifier remove hardtrauma:frac_ar_blk
attribute @s minecraft:block_interaction_range modifier remove hardtrauma:splint_al_blk
attribute @s minecraft:block_interaction_range modifier remove hardtrauma:splint_ar_blk
attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:bandage_al_ent
attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:bandage_ar_ent
attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:blunt_al_ent
attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:blunt_ar_ent
attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:frac_al_ent
attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:frac_ar_ent
attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:splint_al_ent
attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:splint_ar_ent
attribute @s minecraft:jump_strength modifier remove hardtrauma:bandage_ll_slow
attribute @s minecraft:jump_strength modifier remove hardtrauma:bandage_lr_slow
attribute @s minecraft:jump_strength modifier remove hardtrauma:blunt_ll_slow
attribute @s minecraft:jump_strength modifier remove hardtrauma:blunt_lr_slow
attribute @s minecraft:jump_strength modifier remove hardtrauma:frac_ll_slow
attribute @s minecraft:jump_strength modifier remove hardtrauma:frac_lr_slow
attribute @s minecraft:jump_strength modifier remove hardtrauma:ibl_jump
attribute @s minecraft:jump_strength modifier remove hardtrauma:splint_ll_slow
attribute @s minecraft:jump_strength modifier remove hardtrauma:splint_lr_slow
attribute @s minecraft:max_health modifier remove hardtrauma:ibl
attribute @s minecraft:max_health modifier remove hardtrauma:inf
attribute @s minecraft:movement_speed modifier remove hardtrauma:bandage_ll_slow
attribute @s minecraft:movement_speed modifier remove hardtrauma:bandage_lr_slow
attribute @s minecraft:movement_speed modifier remove hardtrauma:blunt_ll_slow
attribute @s minecraft:movement_speed modifier remove hardtrauma:blunt_lr_slow
attribute @s minecraft:movement_speed modifier remove hardtrauma:frac_ll_slow
attribute @s minecraft:movement_speed modifier remove hardtrauma:frac_lr_slow
attribute @s minecraft:movement_speed modifier remove hardtrauma:ibl_slow
attribute @s minecraft:movement_speed modifier remove hardtrauma:splint_ll_slow
attribute @s minecraft:movement_speed modifier remove hardtrauma:splint_lr_slow
attribute @s minecraft:step_height modifier remove hardtrauma:bandage_ll_slow
attribute @s minecraft:step_height modifier remove hardtrauma:bandage_lr_slow
attribute @s minecraft:step_height modifier remove hardtrauma:blunt_ll_slow
attribute @s minecraft:step_height modifier remove hardtrauma:blunt_lr_slow
attribute @s minecraft:step_height modifier remove hardtrauma:frac_ll_slow
attribute @s minecraft:step_height modifier remove hardtrauma:frac_lr_slow
attribute @s minecraft:step_height modifier remove hardtrauma:splint_ll_slow
attribute @s minecraft:step_height modifier remove hardtrauma:splint_lr_slow

## 缓存
tag @s add hqn.stop
