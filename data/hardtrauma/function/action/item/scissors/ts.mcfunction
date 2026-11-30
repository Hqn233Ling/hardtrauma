## 躯干 · 手术剪刀：拆掉该部位的绷带
##
## 拆掉 ht.stop.ts 只恢复失血；绷带削掉的那 35 点撕裂伤不会回来，
## 所以拆完该部位仍按残余撕裂伤流血（这正是「拆绷带」的代价）。
## 该部位若本来就没包扎，直接报错返回，不改任何状态。

execute unless entity @s[tag=ht.stop.ts] unless entity @s[tag=ht.tq.ts] run return run tellraw @s [{"text":"[手术剪刀]","color":"red"},{"text":" 躯干没有包扎或止血带","color":"gray"}]

## 疼痛检定：疼痛越高越容易失手；失手时这一处什么都不拆，可以立刻重来
function hardtrauma:state/pain/check
execute if entity @s[tag=ht.pain.fail] run return run tellraw @s [{"text":"[手术剪刀]","color":"red"},{"text":" 手抖，躯干的包扎没剪开（失败率 ","color":"gray"},{"score":{"name":"#pain.need","objective":"ht.const"},"color":"white"},{"text":"%）；可以再试","color":"gray"}]
## 处理该部位前先取下这一处的夹钳（只解这一处，其余部位照旧夹着，见 hemostat/release）
function hardtrauma:state/hemostat/release {part:"ts",name:"躯干"}

execute if entity @s[tag=ht.stop.ts] run tellraw @s [{"text":"[手术剪刀]","color":"gold"},{"text":" 躯干：绷带已拆除","color":"gray"}]
tag @s remove ht.stop.ts
function hardtrauma:core/recalc/bandage
function hardtrauma:state/bleed/derive

playsound minecraft:entity.sheep.shear player @s ~ ~ ~ 0.7 1.0
