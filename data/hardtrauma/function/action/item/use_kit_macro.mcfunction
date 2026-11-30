## 物资包宏：$(kit) = 目标战利品表路径（来自物品的 custom_data.kit）
##
## 例：custom_data{hardtrauma:"kit", kit:"hardtrauma:items/bandage"}
##     → loot give @s loot hardtrauma:items/bandage
##
## 总开关关闭时：把包换成一份「功能等价但没名字」的包（只保留 custom_data + cooldown + consumable），
## 因为 vanilla 的 consumable 无法被数据包取消，不换就白吃；带名字/说明的完整外观只在村民交易里定义。
##
## 总开关关闭时：包照样收走，但不给内容物（消耗不退还）
$execute if entity @s[tag=hqn.active] run loot give @s loot $(kit)
$clear @s minecraft:clock[minecraft:custom_data~{hardtrauma:"kit",kit:"$(kit)"}] 1
execute if entity @s[tag=hqn.active] run tellraw @s [{"text":"[物资包]","color":"gold"},{"text":" 已拆开","color":"gray"}]
execute unless entity @s[tag=hqn.active] run tellraw @s {"text":"[物资包] 总开关未开启，物资包已消耗（未拆出内容物）","color":"gray"}

playsound minecraft:item.bundle.drop_contents player @s ~ ~ ~ 0.8 1.0
