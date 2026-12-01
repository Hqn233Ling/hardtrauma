## 把「切割」dialog 的部位选择结算成一次开刀（引流内出血）
##
## 调用链：下蹲右键手术剪刀 → use_scissors 判 sneaking → 弹切割窗口 → 点击部位 →
##         按钮执行 /trigger ht.scissors.cut set N（权限 0）→ tick 发现 >= 1 → 本函数
##
## ht.scissors.cut 与拆包扎用的 ht.scissors.pick 分开：两套窗口的选择值不能串台。

execute if score @s ht.scissors.cut matches 1 run function hardtrauma:action/item/scissors/cut/hd
execute if score @s ht.scissors.cut matches 2 run function hardtrauma:action/item/scissors/cut/ts
execute if score @s ht.scissors.cut matches 3 run function hardtrauma:action/item/scissors/cut/al
execute if score @s ht.scissors.cut matches 4 run function hardtrauma:action/item/scissors/cut/ar
execute if score @s ht.scissors.cut matches 5 run function hardtrauma:action/item/scissors/cut/ll
execute if score @s ht.scissors.cut matches 6 run function hardtrauma:action/item/scissors/cut/lr

scoreboard players set @s ht.scissors.cut 0
function hardtrauma:state/busy/clear
