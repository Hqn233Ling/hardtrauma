## 吗啡：一次性减痛 + 成瘾代价
##
## 走 state/drug/morphine：减痛不是直接改 ht.pain（那是每秒从伤情重算的派生量），
## 而是写 ht.pain.relief（正值减痛），由 pain/recalc 在算完之后相减，再由 second 每秒向 0 衰减。
##
## 成瘾 ≥ #med.morphine.half 时只减一半 —— 「越依赖越不灵」是这套设计的核心代价。

advancement revoke @s only hardtrauma:use_morphine

## 总开关：照常消耗，不生效（不退还）
execute unless entity @s[tag=hqn.active] run tellraw @s {"text":"[吗啡] 总开关未开启，物品已消耗（未生效）","color":"gray"}
execute unless entity @s[tag=hqn.active] run return fail

function hardtrauma:state/drug/morphine

function hardtrauma:state/pain/recalc

tellraw @s [{"text":"[吗啡]","color":"light_purple"},{"text":" 疼痛被压下去了，300 秒内还扛得住钝器；代价是成瘾 +40、手软与反胃","color":"gray"}]

playsound minecraft:entity.player.breath player @s ~ ~ ~ 0.35 1.1
