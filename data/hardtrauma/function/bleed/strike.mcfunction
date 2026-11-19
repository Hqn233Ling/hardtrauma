## 施加一次失血伤害
## ht.internal 标记用于让受伤监听忽略自身造成的伤害
## 粒子数量 $(n) 随出血程度递增
## 必须用 execute at @s 定位：execute as 只换执行者，不换坐标
## 伤害类型已加入 #minecraft:no_knockback，不会击退

tag @s add ht.internal
$execute at @s run particle minecraft:block{block_state:"minecraft:redstone_block"} ~ ~1 ~ 0.35 0.5 0.35 0.05 $(n)
$damage @s $(d) hardtrauma:bleeding
tag @s remove ht.internal
