## 把止血钳 dialog 的部位选择结算成一次夹持
##
## 调用链：右键止血钳 → use_hemostat 弹窗（enable 这一次）→ 点击部位 →
##         按钮执行 /trigger ht.hemostat.pick set N（权限 0）→ tick 发现 >= 1 → 本函数

execute if score @s ht.hemostat.pick matches 1 run function hardtrauma:action/item/hemostat/hd
execute if score @s ht.hemostat.pick matches 2 run function hardtrauma:action/item/hemostat/ts
execute if score @s ht.hemostat.pick matches 3 run function hardtrauma:action/item/hemostat/al
execute if score @s ht.hemostat.pick matches 4 run function hardtrauma:action/item/hemostat/ar
execute if score @s ht.hemostat.pick matches 5 run function hardtrauma:action/item/hemostat/ll
execute if score @s ht.hemostat.pick matches 6 run function hardtrauma:action/item/hemostat/lr

scoreboard players set @s ht.hemostat.pick 0
function hardtrauma:state/busy/clear