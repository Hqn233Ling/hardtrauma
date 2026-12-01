## 把 dialog 的部位选择结算成一次清理
##
## 调用链：绷带被消耗 → use_bandage 弹窗（enable 这一次）→ 点击部位 →
##         按钮执行 /trigger ht.bandage.pick set N（权限 0）→ tick 发现 >= 1 → 本函数
##
## ht.bandage.pick 专供绷带：以后再加"选部位"类物品时用各自的 objective，
## 不会出现两个物品共用同一个选择值、互相触发对方结算。

execute if score @s ht.bandage.pick matches 1 run function hardtrauma:action/item/bandage/hd
execute if score @s ht.bandage.pick matches 2 run function hardtrauma:action/item/bandage/ts
execute if score @s ht.bandage.pick matches 3 run function hardtrauma:action/item/bandage/al
execute if score @s ht.bandage.pick matches 4 run function hardtrauma:action/item/bandage/ar
execute if score @s ht.bandage.pick matches 5 run function hardtrauma:action/item/bandage/ll
execute if score @s ht.bandage.pick matches 6 run function hardtrauma:action/item/bandage/lr

scoreboard players set @s ht.bandage.pick 0
function hardtrauma:state/busy/clear
