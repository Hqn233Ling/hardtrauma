## 夹板部位的负担：绑着夹板的肢体一样不好用，数值是绷带的两倍，每秒对账一次
##
## 腿：movement_speed / jump_strength / step_height 各 −20%（绷带是 −10%）
## 手：attack_speed −20%，实体触及 −1.0，方块触及 −1.0（绷带是 −10% / −0.5 / −0.5）
## 头与躯干不会骨折、也绑不了夹板，所以这里只有四条肢体
##
## 为什么夹板也要减速：固定住的是骨头，不是功能。夹板绑着时这条肢体本来就该不灵活；
## 而它换来的是骨折减益（×0.3）被抵消、并在 120 秒后彻底痊愈，净收益仍然很大。
##
## 修饰器 ID 与绷带、钝器、骨折都分开（splint_*），四套可叠加。
## 与其它 recalc 一样的做法：先无条件摘净，再按标签重挂；没挂过摘除只是失败，函数内静默。

## ---- 摘掉上一轮 ----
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

## ---- 左腿 ----
execute if entity @s[tag=ht.splint.ll] run attribute @s minecraft:movement_speed modifier add hardtrauma:splint_ll_slow -0.2 add_multiplied_total
execute if entity @s[tag=ht.splint.ll] run attribute @s minecraft:jump_strength modifier add hardtrauma:splint_ll_slow -0.2 add_multiplied_total
execute if entity @s[tag=ht.splint.ll] run attribute @s minecraft:step_height modifier add hardtrauma:splint_ll_slow -0.2 add_multiplied_total

## ---- 右腿 ----
execute if entity @s[tag=ht.splint.lr] run attribute @s minecraft:movement_speed modifier add hardtrauma:splint_lr_slow -0.2 add_multiplied_total
execute if entity @s[tag=ht.splint.lr] run attribute @s minecraft:jump_strength modifier add hardtrauma:splint_lr_slow -0.2 add_multiplied_total
execute if entity @s[tag=ht.splint.lr] run attribute @s minecraft:step_height modifier add hardtrauma:splint_lr_slow -0.2 add_multiplied_total

## ---- 左臂 ----
execute if entity @s[tag=ht.splint.al] run attribute @s minecraft:attack_speed modifier add hardtrauma:splint_al_atk -0.2 add_multiplied_total
execute if entity @s[tag=ht.splint.al] run attribute @s minecraft:entity_interaction_range modifier add hardtrauma:splint_al_ent -1.0 add_value
execute if entity @s[tag=ht.splint.al] run attribute @s minecraft:block_interaction_range modifier add hardtrauma:splint_al_blk -1.0 add_value

## ---- 右臂 ----
execute if entity @s[tag=ht.splint.ar] run attribute @s minecraft:attack_speed modifier add hardtrauma:splint_ar_atk -0.2 add_multiplied_total
execute if entity @s[tag=ht.splint.ar] run attribute @s minecraft:entity_interaction_range modifier add hardtrauma:splint_ar_ent -1.0 add_value
execute if entity @s[tag=ht.splint.ar] run attribute @s minecraft:block_interaction_range modifier add hardtrauma:splint_ar_blk -1.0 add_value
