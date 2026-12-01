## 止血带：消耗后弹出部位选择框
##
## 与绷带/剪刀/夹板同一套模式：dialog 按钮只能跑权限 0 的 /trigger，
## 真正的分数与标签结算交给 tick 里的 action/item/tourniquet/apply。

advancement revoke @s only hardtrauma:use_tourniquet

## 总开关：未开启时物品照常消耗、不生效，也不写任何身体数据（不退还）
execute unless entity @s[tag=hqn.active] run tellraw @s {"text":"[止血带] 总开关未开启，物品已消耗（未生效）","color":"gray"}
execute unless entity @s[tag=hqn.active] run return fail

## 操作中守卫：窗口开着就不开第二个（任何 dialog 物品都受这条约束）
execute if entity @s[tag=ht.busy] run return fail
function hardtrauma:state/busy/open

scoreboard players enable @s ht.tq.pick

dialog show @s hardtrauma:tourniquet
