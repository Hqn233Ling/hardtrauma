## 钝器伤部位后果的挂载段：由 recalc/blunt 在「没有伤害吸收」时调用
##
## 腿部：movement_speed 总乘型，两条腿各算各的（各 −10% / −20%，双 II 级 −40%）
## 手部：attack_speed 总乘型（各 −10% / −20%，双 II 级 4.0 → 2.4）
##       实体触及 3.0 → 各 −0.5 / −1.0；方块触及 4.5 → 各 −0.5 / −1.0（双 II 级 1.0 / 2.5）
## 头部：没有属性等价物，改为每秒掷一次失明（I 级 5% / II 级 15%，2 秒）
##
## 本段只管「挂」；上一轮的摘除在 recalc/blunt 里无条件完成。

## ---- 左腿 ----
execute if score @s ht.ll.blunt >= #blunt.t1 ht.cfg if score @s ht.ll.blunt < #blunt.t2 ht.cfg run attribute @s minecraft:movement_speed modifier add hardtrauma:blunt_ll_slow -0.1 add_multiplied_total
execute if score @s ht.ll.blunt >= #blunt.t2 ht.cfg run attribute @s minecraft:movement_speed modifier add hardtrauma:blunt_ll_slow -0.2 add_multiplied_total
execute if score @s ht.ll.blunt >= #blunt.t1 ht.cfg if score @s ht.ll.blunt < #blunt.t2 ht.cfg run attribute @s minecraft:jump_strength modifier add hardtrauma:blunt_ll_slow -0.1 add_multiplied_total
execute if score @s ht.ll.blunt >= #blunt.t2 ht.cfg run attribute @s minecraft:jump_strength modifier add hardtrauma:blunt_ll_slow -0.2 add_multiplied_total
execute if score @s ht.ll.blunt >= #blunt.t1 ht.cfg if score @s ht.ll.blunt < #blunt.t2 ht.cfg run attribute @s minecraft:step_height modifier add hardtrauma:blunt_ll_slow -0.1 add_multiplied_total
execute if score @s ht.ll.blunt >= #blunt.t2 ht.cfg run attribute @s minecraft:step_height modifier add hardtrauma:blunt_ll_slow -0.2 add_multiplied_total

## ---- 右腿 ----
execute if score @s ht.lr.blunt >= #blunt.t1 ht.cfg if score @s ht.lr.blunt < #blunt.t2 ht.cfg run attribute @s minecraft:movement_speed modifier add hardtrauma:blunt_lr_slow -0.1 add_multiplied_total
execute if score @s ht.lr.blunt >= #blunt.t2 ht.cfg run attribute @s minecraft:movement_speed modifier add hardtrauma:blunt_lr_slow -0.2 add_multiplied_total
execute if score @s ht.lr.blunt >= #blunt.t1 ht.cfg if score @s ht.lr.blunt < #blunt.t2 ht.cfg run attribute @s minecraft:jump_strength modifier add hardtrauma:blunt_lr_slow -0.1 add_multiplied_total
execute if score @s ht.lr.blunt >= #blunt.t2 ht.cfg run attribute @s minecraft:jump_strength modifier add hardtrauma:blunt_lr_slow -0.2 add_multiplied_total
execute if score @s ht.lr.blunt >= #blunt.t1 ht.cfg if score @s ht.lr.blunt < #blunt.t2 ht.cfg run attribute @s minecraft:step_height modifier add hardtrauma:blunt_lr_slow -0.1 add_multiplied_total
execute if score @s ht.lr.blunt >= #blunt.t2 ht.cfg run attribute @s minecraft:step_height modifier add hardtrauma:blunt_lr_slow -0.2 add_multiplied_total

## ---- 左臂 ----
execute if score @s ht.al.blunt >= #blunt.t1 ht.cfg if score @s ht.al.blunt < #blunt.t2 ht.cfg run attribute @s minecraft:attack_speed modifier add hardtrauma:blunt_al_atk -0.1 add_multiplied_total
execute if score @s ht.al.blunt >= #blunt.t1 ht.cfg if score @s ht.al.blunt < #blunt.t2 ht.cfg run attribute @s minecraft:entity_interaction_range modifier add hardtrauma:blunt_al_ent -0.5 add_value
execute if score @s ht.al.blunt >= #blunt.t1 ht.cfg if score @s ht.al.blunt < #blunt.t2 ht.cfg run attribute @s minecraft:block_interaction_range modifier add hardtrauma:blunt_al_blk -0.5 add_value
execute if score @s ht.al.blunt >= #blunt.t2 ht.cfg run attribute @s minecraft:attack_speed modifier add hardtrauma:blunt_al_atk -0.2 add_multiplied_total
execute if score @s ht.al.blunt >= #blunt.t2 ht.cfg run attribute @s minecraft:entity_interaction_range modifier add hardtrauma:blunt_al_ent -1.0 add_value
execute if score @s ht.al.blunt >= #blunt.t2 ht.cfg run attribute @s minecraft:block_interaction_range modifier add hardtrauma:blunt_al_blk -1.0 add_value

## ---- 右臂 ----
execute if score @s ht.ar.blunt >= #blunt.t1 ht.cfg if score @s ht.ar.blunt < #blunt.t2 ht.cfg run attribute @s minecraft:attack_speed modifier add hardtrauma:blunt_ar_atk -0.1 add_multiplied_total
execute if score @s ht.ar.blunt >= #blunt.t1 ht.cfg if score @s ht.ar.blunt < #blunt.t2 ht.cfg run attribute @s minecraft:entity_interaction_range modifier add hardtrauma:blunt_ar_ent -0.5 add_value
execute if score @s ht.ar.blunt >= #blunt.t1 ht.cfg if score @s ht.ar.blunt < #blunt.t2 ht.cfg run attribute @s minecraft:block_interaction_range modifier add hardtrauma:blunt_ar_blk -0.5 add_value
execute if score @s ht.ar.blunt >= #blunt.t2 ht.cfg run attribute @s minecraft:attack_speed modifier add hardtrauma:blunt_ar_atk -0.2 add_multiplied_total
execute if score @s ht.ar.blunt >= #blunt.t2 ht.cfg run attribute @s minecraft:entity_interaction_range modifier add hardtrauma:blunt_ar_ent -1.0 add_value
execute if score @s ht.ar.blunt >= #blunt.t2 ht.cfg run attribute @s minecraft:block_interaction_range modifier add hardtrauma:blunt_ar_blk -1.0 add_value

## ---- 头部：脑震荡式间歇失明，每秒掷一次 ----
## #roll 与 hurt 分发共用同一个骰子变量：两者都是「先掷后用」，不跨函数保留
execute store result score #roll ht.const run random value 1..100
execute if score @s ht.hd.blunt >= #blunt.t1 ht.cfg if score @s ht.hd.blunt < #blunt.t2 ht.cfg if score #roll ht.const <= #blind.p1 ht.cfg run effect give @s minecraft:blindness 2 0 true
execute if score @s ht.hd.blunt >= #blunt.t2 ht.cfg if score #roll ht.const <= #blind.p2 ht.cfg run effect give @s minecraft:blindness 2 0 true
