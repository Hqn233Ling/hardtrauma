## 夹板：消耗后弹出部位选择框，给选中的肢体打上固定标签
##
## 和绷带同一套链路：dialog 按钮只能跑权限 0 的 /trigger，
## 真正的标签结算交给 tick 里的 item/splint/apply。
## 只在消耗时 enable 一次：trigger 用一次就自动关闭，一次夹板只固定一处。

advancement revoke @s only hardtrauma:use_splint

## 总开关：未开启时原样退还，不写任何身体数据
execute unless entity @s[tag=hqn.active] run loot give @s loot hardtrauma:items/splint
execute unless entity @s[tag=hqn.active] run tellraw @s {"text":"[伤情] 总开关未开启，道具已退还","color":"gray"}
execute unless entity @s[tag=hqn.active] run return fail

scoreboard players enable @s ht.splint.pick

dialog show @s hardtrauma:splint
