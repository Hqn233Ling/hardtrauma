## 宏：取出 $(group)[$(idx)] 这一句，交给打字机，并上冷却

$data modify storage hardtrauma:type pending set from storage hardtrauma:voice lib.$(group)[$(idx)]
execute as @s run function hardtrauma:state/typewriter/start
scoreboard players operation @s ht.cd.voice = #voice.cd ht.cfg
