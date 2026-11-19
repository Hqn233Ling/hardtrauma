## 把六部位的全部伤情归零：18 个严重度 + 18 个速率/进度 + 全局失血速率
##
## 同时把上限修饰器拆干净、基础值复位，缓存置 −1 强制下一次 recalc/effect 重挂。
## 只做清零，不推导上限 —— 调用方负责随后调用 recalc/effect。

scoreboard players set @s ht.bleed 0

## 上限复位：摘修饰器（含死亡后残留），基础值回到默认 20
execute if entity @s[tag=ht.mod] run attribute @s minecraft:max_health modifier remove hardtrauma:ibl
execute if entity @s[tag=ht.mod] run attribute @s minecraft:max_health modifier remove hardtrauma:inf
tag @s remove ht.mod
attribute @s minecraft:max_health base reset

## 内出血伴随状态复位：三条属性修饰器一并摘掉（死亡后不会自然过期）
execute if entity @s[tag=ht.mod.ibl] run attribute @s minecraft:attack_damage modifier remove hardtrauma:ibl_weak
execute if entity @s[tag=ht.mod.ibl] run attribute @s minecraft:movement_speed modifier remove hardtrauma:ibl_slow
execute if entity @s[tag=ht.mod.ibl] run attribute @s minecraft:jump_strength modifier remove hardtrauma:ibl_jump
tag @s remove ht.mod.ibl

scoreboard players set @s ht.cache.ibl -1
scoreboard players set @s ht.cache.inf -1

## 绷带 dialog 的临时状态：选择值与「刚用过绷带」标记一并清掉
scoreboard players set @s ht.pick 0
scoreboard players set @s ht.armed 0

## 头
scoreboard players set @s ht.hd.blunt 0
scoreboard players set @s ht.hd.lac 0
scoreboard players set @s ht.hd.burn 0
scoreboard players set @s ht.hd.bleed 0
scoreboard players set @s ht.hd.ibl 0
scoreboard players set @s ht.hd.inf 0

## 躯干
scoreboard players set @s ht.ts.blunt 0
scoreboard players set @s ht.ts.lac 0
scoreboard players set @s ht.ts.burn 0
scoreboard players set @s ht.ts.bleed 0
scoreboard players set @s ht.ts.ibl 0
scoreboard players set @s ht.ts.inf 0

## 左臂
scoreboard players set @s ht.al.blunt 0
scoreboard players set @s ht.al.lac 0
scoreboard players set @s ht.al.burn 0
scoreboard players set @s ht.al.bleed 0
scoreboard players set @s ht.al.ibl 0
scoreboard players set @s ht.al.inf 0

## 右臂
scoreboard players set @s ht.ar.blunt 0
scoreboard players set @s ht.ar.lac 0
scoreboard players set @s ht.ar.burn 0
scoreboard players set @s ht.ar.bleed 0
scoreboard players set @s ht.ar.ibl 0
scoreboard players set @s ht.ar.inf 0

## 左腿
scoreboard players set @s ht.ll.blunt 0
scoreboard players set @s ht.ll.lac 0
scoreboard players set @s ht.ll.burn 0
scoreboard players set @s ht.ll.bleed 0
scoreboard players set @s ht.ll.ibl 0
scoreboard players set @s ht.ll.inf 0

## 右腿
scoreboard players set @s ht.lr.blunt 0
scoreboard players set @s ht.lr.lac 0
scoreboard players set @s ht.lr.burn 0
scoreboard players set @s ht.lr.bleed 0
scoreboard players set @s ht.lr.ibl 0
scoreboard players set @s ht.lr.inf 0
