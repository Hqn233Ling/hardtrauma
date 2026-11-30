## 把一名流浪商人替换成随军药剂师（@s = 该商人，需 at @s 执行以保留位置）

particle minecraft:witch ~ ~1 ~ 0.5 0.5 0.5 12 0
function hardtrauma:core/villager/place_medic
kill @s
