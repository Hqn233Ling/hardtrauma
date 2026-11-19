## 每刻：玩家初始化、死亡检测、1 秒分频

execute as @a unless score @s ht.init matches 1 run function hardtrauma:player/init
execute as @a run function hardtrauma:player/check_death

## 绷带部位选择：dialog 按钮只能跑权限 0 的 /trigger，真正的分数结算在这里
execute as @a[scores={ht.pick=1..}] run function hardtrauma:item/bandage/apply

scoreboard players add #tick ht.timer 1
execute if score #tick ht.timer matches 20.. run function hardtrauma:second
