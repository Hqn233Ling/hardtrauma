## 内出血的伴随状态：三处属性修饰器，而不是药水效果
##
## 用修饰器而不是 effect 的理由：
##   1. 牛奶喝不掉、死亡不会自然过期，只有「加权值掉回阈值以下」才解除；
##   2. 效果只能靠 effect give 每 2 秒续期，续期期间数值改动无法被别的系统读回；
##   3. 与 max_health 用的是同一套「只在变化时重挂」机制，成本一致。
##
## 档位与 recalc/effect 的阈值一致：加权内出血 30 起 I 级，70 起 II 级
##   attack_damage   add_value            −4 / −8      （对齐原版虚弱 I / II）
##   movement_speed  add_multiplied_total −15% / −30%  （对齐原版缓慢 I / II）
##   jump_strength   add_multiplied_total −15% / −30%  （跳跃力度同比例削弱）
##
## 只在加权值变化时被调用一次（由 recalc/effect 用 ht.cache.ibl 判定），不要每秒调。

## 摘掉上一轮的三条：直接摘，没挂过的玩家摘除只是命令失败（函数内静默）
attribute @s minecraft:attack_damage modifier remove hardtrauma:ibl_weak
attribute @s minecraft:movement_speed modifier remove hardtrauma:ibl_slow
attribute @s minecraft:jump_strength modifier remove hardtrauma:ibl_jump

## I 级：30–69
execute if score #sum ht.const >= #blunt.t1 ht.cfg if score #sum ht.const < #blunt.t2 ht.cfg run attribute @s minecraft:attack_damage modifier add hardtrauma:ibl_weak -4 add_value
execute if score #sum ht.const >= #blunt.t1 ht.cfg if score #sum ht.const < #blunt.t2 ht.cfg run attribute @s minecraft:movement_speed modifier add hardtrauma:ibl_slow -0.15 add_multiplied_total
execute if score #sum ht.const >= #blunt.t1 ht.cfg if score #sum ht.const < #blunt.t2 ht.cfg run attribute @s minecraft:jump_strength modifier add hardtrauma:ibl_jump -0.15 add_multiplied_total

## II 级：70 以上
execute if score #sum ht.const >= #blunt.t2 ht.cfg run attribute @s minecraft:attack_damage modifier add hardtrauma:ibl_weak -8 add_value
execute if score #sum ht.const >= #blunt.t2 ht.cfg run attribute @s minecraft:movement_speed modifier add hardtrauma:ibl_slow -0.3 add_multiplied_total
execute if score #sum ht.const >= #blunt.t2 ht.cfg run attribute @s minecraft:jump_strength modifier add hardtrauma:ibl_jump -0.3 add_multiplied_total
