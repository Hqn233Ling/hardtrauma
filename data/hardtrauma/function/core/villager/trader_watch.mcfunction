## 自然生成入口：流浪商人一出现就试着替换成随军药剂师
##
## 规则：以该商人为中心 64 格内**没有**药剂师时才替换 —— 既保证「商人出现=多一个药商」，
## 又不会在已有药剂师的村子里把商人白白吃掉。
## 每秒扫一次：商人很稀少，这个 @e 查询的开销可以忽略。

execute as @e[type=minecraft:wandering_trader] at @s unless entity @e[type=minecraft:villager,tag=ht.medic,distance=..64] run function hardtrauma:core/villager/convert_trader
