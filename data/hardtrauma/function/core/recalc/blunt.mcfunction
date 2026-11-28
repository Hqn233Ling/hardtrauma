## 钝器伤的部位后果：按该部位严重度分两档（30 起 I 级、70 起 II 级），每秒对账一次
##
## 修饰器不随分数自动消失，所以本函数每秒把每个部位重新对账一遍：
## 先无条件摘掉上一轮，再按当前档位重挂（挂载段在 recalc/blunt_apply）。
## 没挂过的玩家摘除只是命令失败 —— 函数里的失败不刷聊天也不刷日志，所以不需要
## 「挂过没」的记账标签，直接对所有玩家摘即可。
## 也不做「变了没」缓存：四个部位 × 两档要四个缓存目标，而这里连摘带挂只有 40 余条，
## 幂等对账不会出现「缓存说没变、修饰器其实没了」的漂移。
##
## 伤害吸收：有 minecraft:absorption 的玩家不受钝器伤减益影响 —— 摘除照做，
## 挂载段整段跳过，所以吸收在场期间钝器减益一直不挂；吸收一消失，下一轮对账自动补挂。
## 钝器单元在结算末尾也会提前调一次本函数，让「这一击」立刻清干净，而不是等下一秒。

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

## ---- 重挂（伤害吸收在场时整段跳过）----
execute unless predicate hardtrauma:effect/absorption run function hardtrauma:core/recalc/blunt_apply
