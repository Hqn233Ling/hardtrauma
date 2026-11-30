## 右臂 · 切割引流：切开该部位给内出血找出路 —— 该部位内出血归零（−100），代价是撕裂伤 +60
##
## 疼痛检定在动刀之前：失手则这一刀既不降内出血也不加撕裂伤，可以立刻重试（pain/check 的失败率 = 疼痛 ÷ 2）。
## 撕裂伤封顶 100，内出血不会变负；包扎中的部位照旧被 ht.stop 压制，不会因为这一刀突然飙血。

function hardtrauma:state/pain/check
execute if entity @s[tag=ht.pain.fail] run return run tellraw @s [{"text":"[手术剪刀]","color":"red"},{"text":" 手抖，右臂这一刀没切成（失败率 ","color":"gray"},{"score":{"name":"#pain.need","objective":"ht.const"},"color":"white"},{"text":"%）；可以再试","color":"gray"}]

scoreboard players operation @s ht.ar.lac += #cut.lac ht.cfg
execute if score @s ht.ar.lac > #cap ht.cfg run scoreboard players operation @s ht.ar.lac = #cap ht.cfg
scoreboard players operation @s ht.ar.ibl -= #cut.ibl ht.cfg
execute if score @s ht.ar.ibl matches ..0 run scoreboard players set @s ht.ar.ibl 0
function hardtrauma:state/bleed/derive
function hardtrauma:core/recalc/effect
tellraw @s [{"text":"[手术剪刀]","color":"gold"},{"text":" 右臂：已切开引流，内出血清零，撕裂伤 +60","color":"gray"}]

playsound minecraft:entity.player.hurt player @s ~ ~ ~ 0.3 0.85
