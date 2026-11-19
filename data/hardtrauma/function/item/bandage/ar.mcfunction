## 绷带结算：清空右臂的撕裂伤与失血
## 失血是派生量，lac 归零后由 bleed/derive 一并归零，不需要单独写
scoreboard players set @s ht.ar.lac 0
function hardtrauma:bleed/derive
tellraw @s [{"text":"[绷带]","color":"gold"},{"text":" 右臂已处理：撕裂伤与失血清零","color":"gray"}]
