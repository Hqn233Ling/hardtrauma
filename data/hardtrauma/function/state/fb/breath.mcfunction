## 听觉反馈 · 呼吸（每刻，as @a[tag=ht.fb.breathe]）
##
## 只在档位 ≥3（内出血/失血已经明显）时挂这个标签，周期 #fb.breath.period，
## 同样用世界时间取模定拍；音量压低，别盖过心跳。只有自己听得到。

scoreboard players operation #pb ht.const = #gt ht.const
scoreboard players operation #pb ht.const %= #fb.breath.period ht.cfg
execute unless score #pb ht.const matches 0 run return fail

playsound minecraft:entity.player.breath player @s ~ ~ ~ 0.15 0.85 0.15
