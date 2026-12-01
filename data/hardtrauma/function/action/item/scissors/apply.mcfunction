## 把 dialog 的部位选择结算成一次拆绷带
##
## 调用链：右键手术剪刀 → use_scissors 弹窗（enable 这一次）→ 点击部位 →
##         按钮执行 /trigger ht.scissors.pick set N（权限 0）→ tick 发现 >= 1 → 本函数
##
## ht.scissors.pick 专供手术剪刀：和绷带的 ht.bandage.pick 各用各的，互不串台。

execute if score @s ht.scissors.pick matches 1 run function hardtrauma:action/item/scissors/hd
execute if score @s ht.scissors.pick matches 2 run function hardtrauma:action/item/scissors/ts
execute if score @s ht.scissors.pick matches 3 run function hardtrauma:action/item/scissors/al
execute if score @s ht.scissors.pick matches 4 run function hardtrauma:action/item/scissors/ar
execute if score @s ht.scissors.pick matches 5 run function hardtrauma:action/item/scissors/ll
execute if score @s ht.scissors.pick matches 6 run function hardtrauma:action/item/scissors/lr

scoreboard players set @s ht.scissors.pick 0
function hardtrauma:state/busy/clear
