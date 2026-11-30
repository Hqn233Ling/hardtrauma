## 管理员入口：在脚下生成一位随军药剂师（32 格内已有则拒绝）
##
## 用法：玩家执行；控制台请用 execute positioned <x y z> run function hardtrauma:action/villager/spawn_medic

execute if entity @e[type=minecraft:villager,tag=ht.medic,distance=..32] run return run tellraw @s {"text":"[药剂师] 附近已有一位随军药剂师","color":"gray"}

function hardtrauma:core/villager/place_medic

tellraw @s {"text":"[药剂师] 已就位：右键交易（物资包需再右键拆开）","color":"gold"}
