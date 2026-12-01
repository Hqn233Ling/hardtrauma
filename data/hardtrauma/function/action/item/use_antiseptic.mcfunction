## 消毒剂：消耗后弹出部位选择框（与绷带 / 剪刀 / 夹板 / 止血带同一套模式）
##
## dialog 按钮只能跑权限 0 的 /trigger，真正的结算交给 tick 里的 action/item/antiseptic/apply。

advancement revoke @s only hardtrauma:use_antiseptic

## 总开关：照常消耗，不生效（不退还）
execute unless entity @s[tag=hqn.active] run tellraw @s {"text":"[消毒剂] 总开关未开启，物品已消耗（未生效）","color":"gray"}
execute unless entity @s[tag=hqn.active] run return fail

## 操作中守卫：窗口开着就不开第二个（任何 dialog 物品都受这条约束）
execute if entity @s[tag=ht.busy] run return fail
function hardtrauma:state/busy/open

scoreboard players enable @s ht.antiseptic.pick

dialog show @s hardtrauma:antiseptic
