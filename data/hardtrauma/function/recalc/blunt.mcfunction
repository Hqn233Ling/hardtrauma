## 钝器伤的部位后果：按该部位严重度分两档（30 起 I 级、70 起 II 级），每秒对账一次
##
## 腿部：movement_speed 总乘型，两条腿各算各的（各 −10% / −20%，双 II 级 −40%）
## 手部：attack_speed 总乘型（各 −10% / −20%，双 II 级 4.0 → 2.4）
##       实体触及 3.0 → 各 −0.5 / −1.0；方块触及 4.5 → 各 −0.5 / −1.0（双 II 级 1.0 / 2.5）
## 头部：没有属性等价物，改为每秒掷一次失明（I 级 5% / II 级 15%，2 秒）
##
## 修饰器不随分数自动消失，所以本函数每秒把每个部位重新对账一遍：
## 先无条件摘掉上一轮，再按当前档位重挂。
## 没挂过的玩家摘除只是命令失败 —— 函数里的失败不刷聊天也不刷日志，所以不需要
## 「挂过没」的记账标签，直接对所有玩家摘即可。
## 也不做「变了没」缓存：四个部位 × 两档要四个缓存目标，而这里连摘带挂只有 40 余条，
## 幂等对账不会出现「缓存说没变、修饰器其实没了」的漂移。

## ---- 摘掉上一轮 ----
attribute @s minecraft:movement_speed modifier remove hardtrauma:blunt_ll_slow
attribute @s minecraft:movement_speed modifier remove hardtrauma:blunt_lr_slow
attribute @s minecraft:jump_strength modifier remove hardtrauma:blunt_ll_slow
attribute @s minecraft:jump_strength modifier remove hardtrauma:blunt_lr_slow
attribute @s minecraft:step_height modifier remove hardtrauma:blunt_ll_slow
attribute @s minecraft:step_height modifier remove hardtrauma:blunt_lr_slow
attribute @s minecraft:attack_speed modifier remove hardtrauma:blunt_al_atk
attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:blunt_al_ent
attribute @s minecraft:block_interaction_range modifier remove hardtrauma:blunt_al_blk
attribute @s minecraft:attack_speed modifier remove hardtrauma:blunt_ar_atk
attribute @s minecraft:entity_interaction_range modifier remove hardtrauma:blunt_ar_ent
attribute @s minecraft:block_interaction_range modifier remove hardtrauma:blunt_ar_blk

## ---- 左腿 ----
execute if score @s ht.ll.blunt matches 30..69 run attribute @s minecraft:movement_speed modifier add hardtrauma:blunt_ll_slow -0.1 add_multiplied_total
execute if score @s ht.ll.blunt matches 70.. run attribute @s minecraft:movement_speed modifier add hardtrauma:blunt_ll_slow -0.2 add_multiplied_total
execute if score @s ht.ll.blunt matches 30..69 run attribute @s minecraft:jump_strength modifier add hardtrauma:blunt_ll_slow -0.1 add_multiplied_total
execute if score @s ht.ll.blunt matches 70.. run attribute @s minecraft:jump_strength modifier add hardtrauma:blunt_ll_slow -0.2 add_multiplied_total
execute if score @s ht.ll.blunt matches 30..69 run attribute @s minecraft:step_height modifier add hardtrauma:blunt_ll_slow -0.1 add_multiplied_total
execute if score @s ht.ll.blunt matches 70.. run attribute @s minecraft:step_height modifier add hardtrauma:blunt_ll_slow -0.2 add_multiplied_total

## ---- 右腿 ----
execute if score @s ht.lr.blunt matches 30..69 run attribute @s minecraft:movement_speed modifier add hardtrauma:blunt_lr_slow -0.1 add_multiplied_total
execute if score @s ht.lr.blunt matches 70.. run attribute @s minecraft:movement_speed modifier add hardtrauma:blunt_lr_slow -0.2 add_multiplied_total
execute if score @s ht.lr.blunt matches 30..69 run attribute @s minecraft:jump_strength modifier add hardtrauma:blunt_lr_slow -0.1 add_multiplied_total
execute if score @s ht.lr.blunt matches 70.. run attribute @s minecraft:jump_strength modifier add hardtrauma:blunt_lr_slow -0.2 add_multiplied_total
execute if score @s ht.lr.blunt matches 30..69 run attribute @s minecraft:step_height modifier add hardtrauma:blunt_lr_slow -0.1 add_multiplied_total
execute if score @s ht.lr.blunt matches 70.. run attribute @s minecraft:step_height modifier add hardtrauma:blunt_lr_slow -0.2 add_multiplied_total

## ---- 左臂 ----
execute if score @s ht.al.blunt matches 30..69 run attribute @s minecraft:attack_speed modifier add hardtrauma:blunt_al_atk -0.1 add_multiplied_total
execute if score @s ht.al.blunt matches 30..69 run attribute @s minecraft:entity_interaction_range modifier add hardtrauma:blunt_al_ent -0.5 add_value
execute if score @s ht.al.blunt matches 30..69 run attribute @s minecraft:block_interaction_range modifier add hardtrauma:blunt_al_blk -0.5 add_value
execute if score @s ht.al.blunt matches 70.. run attribute @s minecraft:attack_speed modifier add hardtrauma:blunt_al_atk -0.2 add_multiplied_total
execute if score @s ht.al.blunt matches 70.. run attribute @s minecraft:entity_interaction_range modifier add hardtrauma:blunt_al_ent -1.0 add_value
execute if score @s ht.al.blunt matches 70.. run attribute @s minecraft:block_interaction_range modifier add hardtrauma:blunt_al_blk -1.0 add_value

## ---- 右臂 ----
execute if score @s ht.ar.blunt matches 30..69 run attribute @s minecraft:attack_speed modifier add hardtrauma:blunt_ar_atk -0.1 add_multiplied_total
execute if score @s ht.ar.blunt matches 30..69 run attribute @s minecraft:entity_interaction_range modifier add hardtrauma:blunt_ar_ent -0.5 add_value
execute if score @s ht.ar.blunt matches 30..69 run attribute @s minecraft:block_interaction_range modifier add hardtrauma:blunt_ar_blk -0.5 add_value
execute if score @s ht.ar.blunt matches 70.. run attribute @s minecraft:attack_speed modifier add hardtrauma:blunt_ar_atk -0.2 add_multiplied_total
execute if score @s ht.ar.blunt matches 70.. run attribute @s minecraft:entity_interaction_range modifier add hardtrauma:blunt_ar_ent -1.0 add_value
execute if score @s ht.ar.blunt matches 70.. run attribute @s minecraft:block_interaction_range modifier add hardtrauma:blunt_ar_blk -1.0 add_value

## ---- 头部：脑震荡式间歇失明，每秒掷一次 ----
## #roll 与 hurt 分发共用同一个骰子变量：两者都是「先掷后用」，不跨函数保留
execute store result score #roll ht.const run random value 1..100
execute if score @s ht.hd.blunt matches 30..69 if score #roll ht.const matches 1..5 run effect give @s minecraft:blindness 2 0 true
execute if score @s ht.hd.blunt matches 70.. if score #roll ht.const matches 1..15 run effect give @s minecraft:blindness 2 0 true
