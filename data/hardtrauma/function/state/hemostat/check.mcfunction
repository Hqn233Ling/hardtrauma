## 每刻（只对夹持中的玩家）：位置一变就解除全部夹持
##
## 位置取厘米整数，与夹持时的 ht.pos.x/y/z 相减；差在 -2..2 内视为没动（站原地时的微小抖动），
## 超了就调 clear。clear 自带「没标签直接返回」的守卫，所以三个轴各自触发也不会重复播报。

execute store result score #px ht.const run data get entity @s Pos[0] 100
scoreboard players operation #d ht.const = #px ht.const
scoreboard players operation #d ht.const -= @s ht.pos.x
execute unless score #d ht.const >= #hemo.toln ht.cfg unless score #d ht.const <= #hemo.tol ht.cfg run function hardtrauma:state/hemostat/clear

execute store result score #py ht.const run data get entity @s Pos[1] 100
scoreboard players operation #d ht.const = #py ht.const
scoreboard players operation #d ht.const -= @s ht.pos.y
execute unless score #d ht.const >= #hemo.toln ht.cfg unless score #d ht.const <= #hemo.tol ht.cfg run function hardtrauma:state/hemostat/clear

execute store result score #pz ht.const run data get entity @s Pos[2] 100
scoreboard players operation #d ht.const = #pz ht.const
scoreboard players operation #d ht.const -= @s ht.pos.z
execute unless score #d ht.const >= #hemo.toln ht.cfg unless score #d ht.const <= #hemo.tol ht.cfg run function hardtrauma:state/hemostat/clear