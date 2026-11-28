## 玩家首次进入：初始化部位伤情与后果

scoreboard players set @s ht.init 1

## 总开关默认开启：新玩家自动带 hqn.active；`tag @s remove hqn.active` 即退出计算
tag @s add hqn.active

## 成瘾值建档（新玩家从 0 开始；已有分数的不受影响）
scoreboard players add @s ht.pain 0
scoreboard players add @s ht.addict 0

## 六部位伤情全部归零，再由 recalc/effect 推导上限与效果
function hardtrauma:core/player/reset

function hardtrauma:core/recalc/effect
