## 视角随机小幅偏移：左右 -2 ~ 2 度、上下 -1 ~ 1 度
##
## 用 /rotate 的相对旋转实现。横纵各掷一次骰子，各自单独一次旋转，
## 两个方向互不干扰，所以只要 4 + 2 个分支，而不是 15 个组合分支。
## 0 度不调用 —— /rotate ~0 没有意义，省两次函数调用。

scoreboard players set #yaw ht.const 0
scoreboard players set #pitch ht.const 0

execute store result score #yaw ht.const run random value 1..5
execute store result score #pitch ht.const run random value 1..3
scoreboard players remove #yaw ht.const 3
scoreboard players remove #pitch ht.const 2

execute if score #yaw ht.const matches -2 at @s run function hardtrauma:state/addict/sway_yaw {yaw:"-5"}
execute if score #yaw ht.const matches -1 at @s run function hardtrauma:state/addict/sway_yaw {yaw:"-3"}
execute if score #yaw ht.const matches 1 at @s run function hardtrauma:state/addict/sway_yaw {yaw:"3"}
execute if score #yaw ht.const matches 2 at @s run function hardtrauma:state/addict/sway_yaw {yaw:"5"}

execute if score #pitch ht.const matches -1 at @s run function hardtrauma:state/addict/sway_pitch {pitch:"-6"}
execute if score #pitch ht.const matches 1 at @s run function hardtrauma:state/addict/sway_pitch {pitch:"6"}
