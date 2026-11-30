## 左腿 · 手术剪刀：拆掉该部位的绷带与夹板
##
## 拆掉 ht.stop.ll 会摘掉包扎减益（移速/跳跃/抬腿各 −10%），并重新按残余撕裂伤派生失血；
## 拆掉 ht.splint.ll 会让骨折减益回来、愈合计时暂停（归零前不再走表）。
## 两样都没有时直接报错返回，不改任何状态。

execute unless entity @s[tag=ht.stop.ll] unless entity @s[tag=ht.splint.ll] unless entity @s[tag=ht.tq.ll] run return run tellraw @s [{"text":"[手术剪刀]","color":"red"},{"text":" 左腿没有绷带、夹板或止血带","color":"gray"}]

## 疼痛检定：疼痛越高越容易失手；失手时这一处什么都不拆，可以立刻重来
function hardtrauma:state/pain/check
execute if entity @s[tag=ht.pain.fail] run return run tellraw @s [{"text":"[手术剪刀]","color":"red"},{"text":" 手抖，左腿的包扎没剪开（失败率 ","color":"gray"},{"score":{"name":"#pain.need","objective":"ht.const"},"color":"white"},{"text":"%）；可以再试","color":"gray"}]
## 处理该部位前先取下这一处的夹钳（只解这一处，其余部位照旧夹着，见 hemostat/release）
function hardtrauma:state/hemostat/release {part:"ll",name:"左腿"}

execute if entity @s[tag=ht.stop.ll] run tellraw @s [{"text":"[手术剪刀]","color":"gold"},{"text":" 左腿：绷带已拆除","color":"gray"}]
execute if entity @s[tag=ht.splint.ll] run tellraw @s [{"text":"[手术剪刀]","color":"gold"},{"text":" 左腿：夹板已拆除","color":"gray"}]
tag @s remove ht.stop.ll
tag @s remove ht.splint.ll
function hardtrauma:core/recalc/bandage
function hardtrauma:core/recalc/frac
function hardtrauma:core/recalc/splint
function hardtrauma:state/bleed/derive

playsound minecraft:entity.sheep.shear player @s ~ ~ ~ 0.7 1.0
