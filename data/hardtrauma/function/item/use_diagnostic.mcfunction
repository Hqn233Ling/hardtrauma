## 诊断手册：右键读取自身医疗数据
## 只对持有 ht.diag 标签的玩家生效，并带 2 秒自实现冷却
##
## 读数全部交给 debug/report：正面图上的六部位 x/y/z、以及下方的出血与骨折/夹板状态都是同一份实现。
## 这里只保留「能不能看」与「多久能看一次」，不再重复写一套播报。

## 先撤销，保证下一次可再次触发
advancement revoke @s only hardtrauma:use_diagnostic

## 冷却判定放在最前；冷却中静默返回，不播报
execute if score @s ht.diag.cd matches 1.. run return fail
scoreboard players set @s ht.diag.cd 2

## 权限
execute unless entity @s[tag=ht.diag] run return run tellraw @s [{"text":"[诊断]","color":"red"},{"text":" 你没有查看权限","color":"gray"}]

function hardtrauma:debug/report
