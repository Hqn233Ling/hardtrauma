## 每刻：玩家初始化、死亡检测、1 秒分频

execute as @a unless score @s ht.init matches 1 run function hardtrauma:player/init
execute as @a run function hardtrauma:player/check_death

## 绷带部位选择：dialog 按钮只能跑权限 0 的 /trigger，真正的分数结算在这里
execute as @a[tag=hqn.active,scores={ht.bandage.pick=1..}] run function hardtrauma:item/bandage/apply

## 手术剪刀部位选择：同样由 dialog 按钮写 /trigger
execute as @a[tag=hqn.active,scores={ht.scissors.pick=1..}] run function hardtrauma:item/scissors/apply

## 手术剪刀·切割部位选择：下蹲分支的另一套窗口，同样由 /trigger 写分数
execute as @a[tag=hqn.active,scores={ht.scissors.cut=1..}] run function hardtrauma:item/scissors/apply_cut

## 止血钳部位选择：同样由 dialog 按钮写 /trigger
execute as @a[tag=hqn.active,scores={ht.hemostat.pick=1..}] run function hardtrauma:item/hemostat/apply

## 止血钳夹持：每刻比对位置，一动就解除全部夹持
execute as @a[tag=ht.hemo,tag=hqn.active] run function hardtrauma:hemostat/check

## 夹板部位选择：同样由 dialog 按钮写 /trigger
execute as @a[tag=hqn.active,scores={ht.splint.pick=1..}] run function hardtrauma:item/splint/apply

scoreboard players add #tick ht.timer 1
execute if score #tick ht.timer matches 20.. run function hardtrauma:second

