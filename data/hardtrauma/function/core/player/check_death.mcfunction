## 直接检测ht.deaths是否大于0,分数未初始化时按0计算

execute if score @s ht.deaths matches 1.. run function hardtrauma:core/player/on_death
scoreboard players set @s ht.deaths 0