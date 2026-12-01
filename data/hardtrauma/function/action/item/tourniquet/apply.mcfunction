## 把 dialog 的部位选择结算成一次绑带
##
## 调用链：止血带被消耗 → use_tourniquet 弹窗（enable 这一次）→ 点击部位 →
##         按钮执行 /trigger ht.tq.pick set N（权限 0）→ tick 发现 >= 1 → 本函数
##
## ht.tq.pick 专供止血带，与绷带 / 剪刀 / 夹板的 objective 分开，
## 不会出现两个物品共用同一个选择值、互相触发对方结算。

execute if score @s ht.tq.pick matches 1 run function hardtrauma:state/tq/apply {part:"hd",name:"头部"}
execute if score @s ht.tq.pick matches 2 run function hardtrauma:state/tq/apply {part:"ts",name:"躯干"}
execute if score @s ht.tq.pick matches 3 run function hardtrauma:state/tq/apply {part:"al",name:"左臂"}
execute if score @s ht.tq.pick matches 4 run function hardtrauma:state/tq/apply {part:"ar",name:"右臂"}
execute if score @s ht.tq.pick matches 5 run function hardtrauma:state/tq/apply {part:"ll",name:"左腿"}
execute if score @s ht.tq.pick matches 6 run function hardtrauma:state/tq/apply {part:"lr",name:"右腿"}

scoreboard players set @s ht.tq.pick 0
function hardtrauma:state/busy/clear
