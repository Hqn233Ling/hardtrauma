## 手术剪刀：右键弹部位选择框 —— 站立拆包扎，下蹲切开引流
##
## 原版铁镐没有「使用」动作，所以物品带了一个永不完成的 consumable（consume_seconds 极大、
## animation none）：右键只是进入 using 状态，永远不会真的被吃掉，物品不会被消耗。
##
## using_item 在 using 期间每刻都会触发，所以先撤销进度再判冷却，否则每刻都会重开一次窗口。
## 冷却只挡「一直按着右键」的重开，不影响点按钮：按钮走的是 trigger，与这里无关。
##
## 下蹲分支：查 predicate player/sneaking（entity flags.is_sneaking）决定开哪个窗口。
## 两套窗口各自 enable 各自的 trigger objective（pick 拆包扎 / cut 切割），选值与结算互不串台。

advancement revoke @s only hardtrauma:use_scissors

## 总开关：未开启时什么都不做（不弹窗、不写数据）
execute unless entity @s[tag=hqn.active] run return fail

## 操作中守卫：窗口开着时不再开新窗。
## 原因：using_item 在「按着右键」期间每刻都触发，而窗口一开玩家往往松开蹲键，
## 冷却一过就会走到「站立」分支，把切割窗口顶成拆除包扎窗口。
execute if entity @s[tag=ht.busy] run return fail
function hardtrauma:state/busy/open

execute if score @s ht.scissors.cd matches 1.. run return fail
scoreboard players operation @s ht.scissors.cd = #cd.scissors ht.cfg

## 下蹲：切割引流（内出血归零，撕裂伤 +60，先过疼痛检定）
## （守卫与位置快照已在上面登记，两个窗口共享同一个 ht.busy）
execute if predicate hardtrauma:player/sneaking run scoreboard players enable @s ht.scissors.cut
execute if predicate hardtrauma:player/sneaking run dialog show @s hardtrauma:scissors_cut

## 站立：拆掉绷带与夹板
execute unless predicate hardtrauma:player/sneaking run scoreboard players enable @s ht.scissors.pick
execute unless predicate hardtrauma:player/sneaking run dialog show @s hardtrauma:scissors
