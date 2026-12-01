## 操作中 · 每刻检查（由 core/tick 对带 ht.busy 的玩家调用）
##
## 位置一变（超过 #busy.move，单位厘米）就强制关窗并解除标记：
## 人已经走开了，还留着窗口既没意义，也会挡住下一次开窗。
##
## 三个轴各自比较「当前 − 快照」的正负，任一轴超过正负阈值都算移动。

execute store result score #bx ht.const run data get entity @s Pos[0] 100
execute store result score #by ht.const run data get entity @s Pos[1] 100
execute store result score #bz ht.const run data get entity @s Pos[2] 100

scoreboard players set #moved ht.const 0

scoreboard players operation #d ht.const = #bx ht.const
scoreboard players operation #d ht.const -= @s ht.busy.x
execute if score #d ht.const >= #busy.move ht.cfg run scoreboard players set #moved ht.const 1
execute if score #d ht.const <= #busy.move.neg ht.cfg run scoreboard players set #moved ht.const 1

scoreboard players operation #d ht.const = #by ht.const
scoreboard players operation #d ht.const -= @s ht.busy.y
execute if score #d ht.const >= #busy.move ht.cfg run scoreboard players set #moved ht.const 1
execute if score #d ht.const <= #busy.move.neg ht.cfg run scoreboard players set #moved ht.const 1

scoreboard players operation #d ht.const = #bz ht.const
scoreboard players operation #d ht.const -= @s ht.busy.z
execute if score #d ht.const >= #busy.move ht.cfg run scoreboard players set #moved ht.const 1
execute if score #d ht.const <= #busy.move.neg ht.cfg run scoreboard players set #moved ht.const 1

execute if score #moved ht.const matches 1 run function hardtrauma:state/busy/clear
