## 玩家首次进入：初始化部位伤情与后果

scoreboard players set @s ht.init 1

## 六部位伤情全部归零，再由 recalc/effect 推导上限与效果
function hardtrauma:player/reset

function hardtrauma:recalc/effect
