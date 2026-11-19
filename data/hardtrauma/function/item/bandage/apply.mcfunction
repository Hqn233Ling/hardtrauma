## 把 dialog 的部位选择结算成一次清理
##
## 调用链：绷带被消耗 → use_bandage 置 ht.armed=1 并弹窗 → 点击部位 →
##         按钮执行 /trigger ht.pick set N（权限 0）→ tick 发现 ht.pick >= 1 → 本函数
##
## ht.armed 是这一整套的门槛：没有刚消耗的绷带就清掉选择并直接返回。

execute unless score @s ht.armed matches 1 run scoreboard players set @s ht.pick 0
execute unless score @s ht.armed matches 1 run return 0

## 一绷带一次，先销账再结算
scoreboard players set @s ht.armed 0

execute if score @s ht.pick matches 1 run function hardtrauma:item/bandage/hd
execute if score @s ht.pick matches 2 run function hardtrauma:item/bandage/ts
execute if score @s ht.pick matches 3 run function hardtrauma:item/bandage/al
execute if score @s ht.pick matches 4 run function hardtrauma:item/bandage/ar
execute if score @s ht.pick matches 5 run function hardtrauma:item/bandage/ll
execute if score @s ht.pick matches 6 run function hardtrauma:item/bandage/lr

scoreboard players set @s ht.pick 0
