## 好转：从「病着」回到干净的那一秒说一句（只触发一次）
## 由 tick 直接调用；概率 #voice.chance.recover，成功后由 say 上冷却

execute if score @s ht.cd.voice matches 1.. run return fail

execute store result score #v.roll ht.const run random value 1..100
execute if score #v.roll ht.const > #voice.chance.recover ht.cfg run return fail

function hardtrauma:state/voice/pick {group:"recover"}
scoreboard players set @s ht.voice.sick 0
