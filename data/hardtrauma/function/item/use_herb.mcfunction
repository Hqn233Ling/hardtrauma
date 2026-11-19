## 草药：消耗后六个部位的感染各 −10，并返还玻璃瓶
##
## 口径：感染是 ht.<部位>.inf 的六份分数，没有「总感染」这一个变量。
## 这里按「每处各减 10」实现 —— 六处都 ≥10 时加权感染正好 −10（权重合计 100），
## 只有一两处感染时加权降得少（权重 10–30），也就是「草药更擅长处理早期的多处伤口」。
##
## 玻璃瓶只能在消耗之后补发：advancement 的 consume_item 是「已经吃下去」才触发，
## 没法在吃之前把瓶子留下来。

advancement revoke @s only hardtrauma:use_herb

give @s minecraft:glass_bottle 1

scoreboard players remove @s ht.hd.inf 10
execute if score @s ht.hd.inf matches ..0 run scoreboard players set @s ht.hd.inf 0
scoreboard players remove @s ht.ts.inf 10
execute if score @s ht.ts.inf matches ..0 run scoreboard players set @s ht.ts.inf 0
scoreboard players remove @s ht.al.inf 10
execute if score @s ht.al.inf matches ..0 run scoreboard players set @s ht.al.inf 0
scoreboard players remove @s ht.ar.inf 10
execute if score @s ht.ar.inf matches ..0 run scoreboard players set @s ht.ar.inf 0
scoreboard players remove @s ht.ll.inf 10
execute if score @s ht.ll.inf matches ..0 run scoreboard players set @s ht.ll.inf 0
scoreboard players remove @s ht.lr.inf 10
execute if score @s ht.lr.inf matches ..0 run scoreboard players set @s ht.lr.inf 0

## 上限与感染效果立刻跟着重算；反胃/中毒会在 3 秒内自然过期
function hardtrauma:recalc/effect

tellraw @s [{"text":"[草药]","color":"green"},{"text":" 感染 −10（六部位各 −10），已返还玻璃瓶","color":"gray"}]
