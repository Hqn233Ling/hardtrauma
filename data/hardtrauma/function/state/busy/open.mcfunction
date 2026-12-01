## 操作中 · 开窗时打标记（由各 dialog 物品的 use_* 调用）
##
## 目的：窗口开着的时候不允许再开第二个窗（using_item 每刻触发、蹲键状态变化，
## 都可能导致另一个窗口顶掉当前这个）。
##
## 记录三件事：
##   ht.busy     标签 —— 有它就不能开新窗
##   ht.busy.t   超时（秒）—— 万一手滑按 Esc 关掉窗口又不动，标签也不会永久挂着
##   ht.busy.x/y/z  开窗时的位置快照（×100，即厘米）

tag @s add ht.busy
scoreboard players operation @s ht.busy.t = #busy.timeout ht.cfg

execute store result score @s ht.busy.x run data get entity @s Pos[0] 100
execute store result score @s ht.busy.y run data get entity @s Pos[1] 100
execute store result score @s ht.busy.z run data get entity @s Pos[2] 100
