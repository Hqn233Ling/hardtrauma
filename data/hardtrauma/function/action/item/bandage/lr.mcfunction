## 右腿 · 绷带：停止该部位失血、烧伤 −10；撕裂伤此后每秒 −1 慢慢收口
##
## 失血是派生量（lac ÷ 5），所以「清零」不是写分数，而是打 ht.stop 让该部位速率归零；
## 绷带不再一次削掉撕裂伤，改由 bandage/mend 每秒 −1 把伤口合上，收口期间速率自然变小。
## 不回血，对钝器与内出血无效。
## 处理该部位前先取下这一处的夹钳（只解这一处，其余部位照旧夹着，见 hemostat/release）
function hardtrauma:state/hemostat/release {part:"lr",name:"右腿"}
scoreboard players operation @s ht.lr.burn -= #bandage.burn ht.cfg
execute if score @s ht.lr.burn matches ..0 run scoreboard players set @s ht.lr.burn 0
tag @s add ht.stop.lr
## 包扎即刻生效：顺手对账一次减益，不用等下一秒的定时对账
function hardtrauma:core/recalc/bandage
function hardtrauma:state/bleed/derive
tellraw @s [{"text":"[绷带]","color":"gold"},{"text":" 右腿：失血已停止、烧伤 −10，撕裂伤开始收口","color":"gray"}]

playsound minecraft:block.wool.place player @s ~ ~ ~ 0.8 1.0
