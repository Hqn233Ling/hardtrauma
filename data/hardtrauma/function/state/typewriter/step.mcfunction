## 逐字显示工具 · 推进一步（每 #tw.speed tick，由 core/tick 调用，前提是有人在「说话」）
##
## ⚠️ 每步先删 shown：`data modify` 只在**值真的改变**时算 success，
##    文本里有重复字时（「啊啊啊」）不删会被误判成「已到结尾」。
## 越界会报错（success = 0），这就是文本结束的判据，不需要单独算长度。

data remove storage hardtrauma:type shown

execute store result storage hardtrauma:type n int 1 run scoreboard players get #tw.n ht.const
function hardtrauma:state/typewriter/slice with storage hardtrauma:type

execute if score #tw.ok ht.const matches 0 run function hardtrauma:state/typewriter/finish
execute if score #tw.ok ht.const matches 0 run return fail

## 显示：用 extra 把动态文本挂在灰色父组件下强制继承颜色，
## 不依赖 nbt 组件自身是否支持 color（不同版本行为不一致，会掉成默认色）。
execute as @e[tag=ht.tw.show,type=minecraft:player] run title @s actionbar {"text":"","color":"gray","italic":true,"extra":[{"nbt":"shown","storage":"hardtrauma:type"}]}
scoreboard players add #tw.n ht.const 1
