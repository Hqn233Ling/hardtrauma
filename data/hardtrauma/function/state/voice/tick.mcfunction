## 自言自语 · 每秒判定（由 core/second 对每名玩家调用）
##
## 读现有分数，挑一组台词；掷点命中才说，并给 #voice.cd 的冷却。
## 说话本身交给 typewriter（state/typewriter），这里只负责「说什么、要不要说」。

## 总开关
execute unless entity @s[tag=hqn.active] run return fail

## 汇总失血速率
scoreboard players set #v.bleed ht.const 0
scoreboard players operation #v.bleed ht.const += @s ht.hd.bleed
scoreboard players operation #v.bleed ht.const += @s ht.ts.bleed
scoreboard players operation #v.bleed ht.const += @s ht.al.bleed
scoreboard players operation #v.bleed ht.const += @s ht.ar.bleed
scoreboard players operation #v.bleed ht.const += @s ht.ll.bleed
scoreboard players operation #v.bleed ht.const += @s ht.lr.bleed

## 汇总内出血
scoreboard players set #v.ibl ht.const 0
scoreboard players operation #v.ibl ht.const += @s ht.hd.ibl
scoreboard players operation #v.ibl ht.const += @s ht.ts.ibl
scoreboard players operation #v.ibl ht.const += @s ht.al.ibl
scoreboard players operation #v.ibl ht.const += @s ht.ar.ibl
scoreboard players operation #v.ibl ht.const += @s ht.ll.ibl
scoreboard players operation #v.ibl ht.const += @s ht.lr.ibl

## 汇总感染
scoreboard players set #v.inf ht.const 0
scoreboard players operation #v.inf ht.const += @s ht.hd.inf
scoreboard players operation #v.inf ht.const += @s ht.ts.inf
scoreboard players operation #v.inf ht.const += @s ht.al.inf
scoreboard players operation #v.inf ht.const += @s ht.ar.inf
scoreboard players operation #v.inf ht.const += @s ht.ll.inf
scoreboard players operation #v.inf ht.const += @s ht.lr.inf

## 三项合计（判「病着」用）
scoreboard players operation #v.total ht.const = #v.ibl ht.const
scoreboard players operation #v.total ht.const += #v.inf ht.const
scoreboard players operation #v.total ht.const += #v.bleed ht.const

execute store result score #v.hp ht.const run data get entity @s Health 1

## 病 → 好的那一秒：说一句「好转」（只触发一次）
execute if score @s ht.voice.sick matches 1 if score #v.total ht.const < #voice.sick ht.cfg run function hardtrauma:state/voice/say_recover
execute if score #v.total ht.const >= #voice.sick ht.cfg run scoreboard players set @s ht.voice.sick 1
execute if score #v.total ht.const < #voice.sick ht.cfg run scoreboard players set @s ht.voice.sick 0

## 冷却中就不说
execute if score @s ht.cd.voice matches 1.. run return fail

## 挑组：后写的覆盖先写的（优先级由下往上递增）
scoreboard players set #v.group ht.const 0
execute if score @s ht.pain >= #voice.pain ht.cfg run scoreboard players set #v.group ht.const 5
execute if score #v.inf ht.const >= #voice.body ht.cfg run scoreboard players set #v.group ht.const 3
execute if score #v.ibl ht.const >= #voice.body ht.cfg run scoreboard players set #v.group ht.const 2
execute if score #v.bleed ht.const >= #voice.bleed ht.cfg run scoreboard players set #v.group ht.const 1
execute if score @s ht.addict <= #voice.withdraw ht.cfg if score @s ht.addict > #addict.min ht.cfg run scoreboard players set #v.group ht.const 4
execute if score #v.hp ht.const <= #voice.hp ht.cfg run scoreboard players set #v.group ht.const 6
execute if score #v.group ht.const matches 0 run return fail

## 掷点：常规 6%，濒死 / 戒断 25%
scoreboard players operation #v.chance ht.const = #voice.chance ht.cfg
execute if score #v.group ht.const matches 4 run scoreboard players operation #v.chance ht.const = #voice.chance.urgent ht.cfg
execute if score #v.group ht.const matches 6 run scoreboard players operation #v.chance ht.const = #voice.chance.urgent ht.cfg
execute store result score #v.roll ht.const run random value 1..100
execute if score #v.roll ht.const > #v.chance ht.const run return fail

## 分派到具体分组
execute if score #v.group ht.const matches 1 run function hardtrauma:state/voice/pick {group:"bleed"}
execute if score #v.group ht.const matches 2 run function hardtrauma:state/voice/pick {group:"blood"}
execute if score #v.group ht.const matches 3 run function hardtrauma:state/voice/pick {group:"inf"}
execute if score #v.group ht.const matches 4 run function hardtrauma:state/voice/pick {group:"withdraw"}
execute if score #v.group ht.const matches 5 run function hardtrauma:state/voice/pick {group:"pain"}
execute if score #v.group ht.const matches 6 run function hardtrauma:state/voice/pick {group:"dying"}
