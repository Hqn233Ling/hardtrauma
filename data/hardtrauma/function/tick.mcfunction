## 每刻：玩家初始化、死亡检测、1 秒分频

execute as @a unless score @s ht.init matches 1 run function hardtrauma:player/init
execute as @a run function hardtrauma:player/check_death

## 绷带部位选择：dialog 按钮只能跑权限 0 的 /trigger，真正的分数结算在这里
execute as @a[scores={ht.bandage.pick=1..}] run function hardtrauma:item/bandage/apply

## 手术剪刀部位选择：同样由 dialog 按钮写 /trigger
execute as @a[scores={ht.scissors.pick=1..}] run function hardtrauma:item/scissors/apply

## 夹板部位选择：同样由 dialog 按钮写 /trigger
execute as @a[scores={ht.splint.pick=1..}] run function hardtrauma:item/splint/apply

scoreboard players add #tick ht.timer 1
execute if score #tick ht.timer matches 20.. run function hardtrauma:second
