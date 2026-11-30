## 吗啡的结算（state 层）：写疼痛减免、成瘾、副作用与冷却
##
## 减痛量：默认 #med.morphine.pain；成瘾 ≥ #med.morphine.half 时改用 #med.morphine.pain.half。
## 副作用与增益的时长/等级写死在这里（原版药水效果属于「有意保留硬编码」）。

scoreboard players operation #amt ht.const = #med.morphine.pain ht.cfg
execute if score @s ht.addict >= #med.morphine.half ht.cfg run scoreboard players operation #amt ht.const = #med.morphine.pain.half ht.cfg

scoreboard players operation @s ht.pain.relief += #amt ht.const
execute if score @s ht.pain.relief > #cap ht.cfg run scoreboard players set @s ht.pain.relief 100

scoreboard players operation @s ht.addict += #med.morphine.addict ht.cfg
execute if score @s ht.addict > #cap ht.cfg run scoreboard players set @s ht.addict 100

effect give @s minecraft:slowness 30 1 true
effect give @s minecraft:nausea 30 0 true

## 伤害吸收 II 300 秒：有吸收的玩家会跳过钝器伤减益（见 core/recalc/blunt），
## 所以这一段不只是多一层护盾，还顺手免掉了钝器带来的移速/攻速惩罚。
effect give @s minecraft:absorption 300 1 true

