## 血袋的结算（state 层）
##
## 瞬间治疗 II = 8 点（4 颗心）；`true` 表示不显示粒子。
##
## 副作用改成「溢出惩罚」：先算缺口 = 最大生命 − 当前生命，
## 缺口 < #med.blood.heal（也就是这一袋血会溢出）时，补完给 15 秒反胃（高血压）。
## 所以在满血时喝血袋只会换来反胃 —— 这也是它的使用门槛。
##
## 判定要用真实属性：本系统把「生命上限」做成 max_health 的修饰器，
## 所以 attribute get 读到的就是被内出血/感染压过之后的上限。

execute store result score #hp ht.const run data get entity @s Health 1
execute store result score #hpmax ht.const run attribute @s minecraft:max_health get

scoreboard players operation #room ht.const = #hpmax ht.const
scoreboard players operation #room ht.const -= #hp ht.const

scoreboard players set #over ht.const 0
execute if score #room ht.const < #med.blood.heal ht.cfg run scoreboard players set #over ht.const 1

effect give @s minecraft:instant_health 1 1 true

## 溢出：补进去的血装不下、血压顶上来 —— 反胃，并把原因说清楚
execute if score #over ht.const matches 1 run tellraw @s [{"text":"[血袋]","color":"dark_red"},{"text":" 血已经满了，补不进去 —— 反胃 15 秒","color":"gray"}]

## 溢出：15 秒反胃（时长属于「原版药水效果」，按约定硬编码）
execute if score #over ht.const matches 1 run effect give @s minecraft:nausea 15 0 true
