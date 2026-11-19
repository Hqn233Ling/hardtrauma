## 手术剪刀：右键弹出部位选择框，拆掉该部位上的绷带
##
## 原版铁镐没有「使用」动作，所以物品带了一个永不完成的 consumable（consume_seconds 极大、
## animation none）：右键只是进入 using 状态，永远不会真的被吃掉，物品不会被消耗。
##
## using_item 在 using 期间每刻都会触发，所以先撤销进度再判冷却，否则每刻都会重开一次窗口。
## 冷却只挡「一直按着右键」的重开，不影响点按钮：按钮走的是 trigger，与这里无关。

advancement revoke @s only hardtrauma:use_scissors

execute if score @s ht.scissors.cd matches 1.. run return fail
scoreboard players set @s ht.scissors.cd 2

scoreboard players enable @s ht.scissors.pick

dialog show @s hardtrauma:scissors
