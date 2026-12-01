## 把 dialog 的部位选择结算成一次夹板固定
##
## 调用链：夹板被消耗 → use_splint 弹窗（enable 这一次）→ 点击部位 →
##         按钮执行 /trigger ht.splint.pick set N（权限 0）→ tick 发现 >= 1 → 本函数
##
## 只有四肢会骨折，所以这里也只有 4 个分支。

execute if score @s ht.splint.pick matches 1 run function hardtrauma:action/item/splint/al
execute if score @s ht.splint.pick matches 2 run function hardtrauma:action/item/splint/ar
execute if score @s ht.splint.pick matches 3 run function hardtrauma:action/item/splint/ll
execute if score @s ht.splint.pick matches 4 run function hardtrauma:action/item/splint/lr

scoreboard players set @s ht.splint.pick 0
function hardtrauma:state/busy/clear
