## 血袋：直接补当前血量（无前置判定）
##
## 结算在 state/drug/blood_bag：instant_health II 回 4 颗心 + 六部位内出血小幅上升。
## 它不回生命上限、不治任何伤口 —— 上限是被内出血/感染压下来的，血袋只补「当前血量」。

advancement revoke @s only hardtrauma:use_blood_bag

## 总开关：照常消耗，不生效（不退还）
execute unless entity @s[tag=hqn.active] run tellraw @s {"text":"[血袋] 总开关未开启，物品已消耗（未生效）","color":"gray"}
execute unless entity @s[tag=hqn.active] run return fail

function hardtrauma:state/drug/blood_bag

tellraw @s [{"text":"[血袋]","color":"dark_red"},{"text":" 输血完成：回 4 颗心（溢出时会反胃）","color":"gray"}]

playsound minecraft:entity.warden.heartbeat player @s ~ ~ ~ 0.25 1.4
