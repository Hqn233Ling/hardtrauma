## 听觉反馈 · 心跳（每刻，as @a[tag=ht.fb.pulse]）
##
## 调用前 core/tick 已经把世界时间写进 #gt（time query gametime），
## 这里用「世界时间 % 该玩家的周期」定拍 —— 不需要任何额外计数器。
## 周期越短 = 心跳越快；音高同时抬高，听起来更"贴近"。
##
## 只有自己听得到：playsound 的目标是 @s。

scoreboard players operation #ph ht.const = #gt ht.const
scoreboard players operation #ph ht.const %= @s ht.fb.period
execute unless score #ph ht.const matches 0 run return fail

execute if score @s ht.fb.period matches 40.. run playsound minecraft:entity.warden.heartbeat player @s ~ ~ ~ 0.12 0.9 0.12
execute if score @s ht.fb.period matches 24..39 run playsound minecraft:entity.warden.heartbeat player @s ~ ~ ~ 0.16 1.0 0.16
execute if score @s ht.fb.period matches 16..23 run playsound minecraft:entity.warden.heartbeat player @s ~ ~ ~ 0.2 1.1 0.2
execute if score @s ht.fb.period matches 10..15 run playsound minecraft:entity.warden.heartbeat player @s ~ ~ ~ 0.24 1.2 0.24
execute if score @s ht.fb.period matches ..9 run playsound minecraft:entity.warden.heartbeat player @s ~ ~ ~ 0.3 1.3 0.3
