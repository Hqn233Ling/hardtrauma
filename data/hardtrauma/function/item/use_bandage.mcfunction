## 绷带：消耗后弹出部位选择框，选中的部位止血 + 削掉一部分撕裂与烧伤
##
## 为什么不在这一步直接清：dialog 的按钮只能跑权限 0 的命令（普通玩家不是 OP），
## 所以按钮只写 /trigger ht.bandage.pick，真正的分数结算交给 tick 里的 item/bandage/apply。
##
## 只在消耗时 enable 一次：trigger 型目标默认关闭，且用一次就自动关闭，
## 因此"没弹过窗就点不动"由 enable 本身保证，不需要额外的「刚用过绷带」标记。
## 每个按钮都会消费掉这次 enable，一次绷带只结算一处。

advancement revoke @s only hardtrauma:use_bandage

## 总开关：未开启时原样退还，不写任何身体数据
execute unless entity @s[tag=hqn.active] run loot give @s loot hardtrauma:items/bandage
execute unless entity @s[tag=hqn.active] run tellraw @s {"text":"[伤情] 总开关未开启，道具已退还","color":"gray"}
execute unless entity @s[tag=hqn.active] run return fail

scoreboard players enable @s ht.bandage.pick

dialog show @s hardtrauma:bandage
