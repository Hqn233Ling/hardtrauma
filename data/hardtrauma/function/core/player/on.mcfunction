## 总开关 · 开启：该玩家重新参与状态计算
##
## 用法：execute as <玩家> run function hardtrauma:core/player/on
## 身体数据一直都在，开启后立刻按现有伤情把上限与减益挂回去。

tag @s add hqn.active
## 清掉「已关闭」标记（player/off 打的），否则再次关闭时摘修饰器会被跳过
tag @s remove hqn.stop

## 缓存置 −1：recalc/max 只在「加权值变了」时重挂，不清缓存会把重挂跳过
scoreboard players set @s ht.cache.ibl -1
scoreboard players set @s ht.cache.inf -1

function hardtrauma:core/recalc/effect
