## 止血钳：右键弹部位选择，夹住一处出血
##
## 原型铁锭没有「使用」动作，所以物品带了一个永不完成的 consumable（consume_seconds 极大、
## animation none）：右键只是进入 using 状态，永远不会真的被吃掉，物品不会被消耗。
##
## using_item 在 using 期间每刻都会触发，所以先撤销进度再判冷却，否则每刻都会重开一次窗口。
## 冷却只挡「一直按着右键」的重开，不影响点按钮：按钮走的是 trigger，与这里无关。

advancement revoke @s only hardtrauma:use_hemostat

## 总开关：未开启时什么都不做（不弹窗、不写数据）
execute unless entity @s[tag=hqn.active] run return fail

execute if score @s ht.hemostat.cd matches 1.. run return fail
scoreboard players operation @s ht.hemostat.cd = #cd.hemostat ht.cfg

## 操作中守卫：窗口开着就不开第二个（任何 dialog 物品都受这条约束）
execute if entity @s[tag=ht.busy] run return fail
function hardtrauma:state/busy/open

scoreboard players enable @s ht.hemostat.pick

dialog show @s hardtrauma:hemostat
