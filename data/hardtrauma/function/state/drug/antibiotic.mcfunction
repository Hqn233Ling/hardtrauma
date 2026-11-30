## 抗生素的结算（state 层）
##
## 六部位感染各 −#med.abx.inf，下限 0；成瘾 + #med.abx.addict（封顶 #cap）。
## 副作用：虚弱 1 分钟（时长属于「原版药水效果」，按约定硬编码）。
## 虚弱既是代价，也是下一剂的门槛（见 action/item/use_antibiotic 的判定）。

scoreboard players operation @s ht.hd.inf -= #med.abx.inf ht.cfg
scoreboard players operation @s ht.ts.inf -= #med.abx.inf ht.cfg
scoreboard players operation @s ht.al.inf -= #med.abx.inf ht.cfg
scoreboard players operation @s ht.ar.inf -= #med.abx.inf ht.cfg
scoreboard players operation @s ht.ll.inf -= #med.abx.inf ht.cfg
scoreboard players operation @s ht.lr.inf -= #med.abx.inf ht.cfg

execute if score @s ht.hd.inf matches ..-1 run scoreboard players set @s ht.hd.inf 0
execute if score @s ht.ts.inf matches ..-1 run scoreboard players set @s ht.ts.inf 0
execute if score @s ht.al.inf matches ..-1 run scoreboard players set @s ht.al.inf 0
execute if score @s ht.ar.inf matches ..-1 run scoreboard players set @s ht.ar.inf 0
execute if score @s ht.ll.inf matches ..-1 run scoreboard players set @s ht.ll.inf 0
execute if score @s ht.lr.inf matches ..-1 run scoreboard players set @s ht.lr.inf 0

scoreboard players operation @s ht.addict += #med.abx.addict ht.cfg
execute if score @s ht.addict > #cap ht.cfg run scoreboard players set @s ht.addict 100

effect give @s minecraft:weakness 60 0 true

function hardtrauma:core/recalc/effect
