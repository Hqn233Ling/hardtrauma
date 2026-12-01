## 把 dialog 的部位选择结算成一次消毒
##
## ht.antiseptic.pick 专供消毒剂，与其它「选部位」道具的 objective 分开。

execute if score @s ht.antiseptic.pick matches 1 run function hardtrauma:state/drug/antiseptic {part:"hd",name:"头部"}
execute if score @s ht.antiseptic.pick matches 2 run function hardtrauma:state/drug/antiseptic {part:"ts",name:"躯干"}
execute if score @s ht.antiseptic.pick matches 3 run function hardtrauma:state/drug/antiseptic {part:"al",name:"左臂"}
execute if score @s ht.antiseptic.pick matches 4 run function hardtrauma:state/drug/antiseptic {part:"ar",name:"右臂"}
execute if score @s ht.antiseptic.pick matches 5 run function hardtrauma:state/drug/antiseptic {part:"ll",name:"左腿"}
execute if score @s ht.antiseptic.pick matches 6 run function hardtrauma:state/drug/antiseptic {part:"lr",name:"右腿"}

scoreboard players set @s ht.antiseptic.pick 0
function hardtrauma:state/busy/clear
