## 草药：消耗后六个部位的感染各 −10
##
## 口径：感染是 ht.<部位>.inf 的六份分数，没有「总感染」这一个变量。
## 这里按「每处各减 10」实现 —— 六处都 ≥10 时加权感染正好 −10（权重合计 100），
## 只有一两处感染时加权降得少（权重 10–30），也就是「草药更擅长处理早期的多处伤口」。
##
advancement revoke @s only hardtrauma:use_herb

## 总开关：未开启时原样退还，不写任何身体数据
execute unless entity @s[tag=hqn.active] run loot give @s loot hardtrauma:items/herb
execute unless entity @s[tag=hqn.active] run tellraw @s {"text":"[伤情] 总开关未开启，道具已退还","color":"gray"}
execute unless entity @s[tag=hqn.active] run return fail

scoreboard players operation scoreboard players remove @s ht.hd.inf -= #herb.inf ht.cfg
execute if score @s ht.hd.inf matches ..0 run scoreboard players set @s ht.hd.inf 0
scoreboard players operation scoreboard players remove @s ht.ts.inf -= #herb.inf ht.cfg
execute if score @s ht.ts.inf matches ..0 run scoreboard players set @s ht.ts.inf 0
scoreboard players operation scoreboard players remove @s ht.al.inf -= #herb.inf ht.cfg
execute if score @s ht.al.inf matches ..0 run scoreboard players set @s ht.al.inf 0
scoreboard players operation scoreboard players remove @s ht.ar.inf -= #herb.inf ht.cfg
execute if score @s ht.ar.inf matches ..0 run scoreboard players set @s ht.ar.inf 0
scoreboard players operation scoreboard players remove @s ht.ll.inf -= #herb.inf ht.cfg
execute if score @s ht.ll.inf matches ..0 run scoreboard players set @s ht.ll.inf 0
scoreboard players operation scoreboard players remove @s ht.lr.inf -= #herb.inf ht.cfg
execute if score @s ht.lr.inf matches ..0 run scoreboard players set @s ht.lr.inf 0

## 上限与感染效果立刻跟着重算；反胃/中毒会在 3 秒内自然过期
function hardtrauma:core/recalc/effect

tellraw @s [{"text":"[草药]","color":"green"},{"text":" 感染 −10（六部位各 −10）","color":"gray"}]
