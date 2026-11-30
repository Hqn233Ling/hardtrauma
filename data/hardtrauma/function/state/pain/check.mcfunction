## 疼痛检定：疼痛越高，越容易失手
##
## 失败率 = ⌊疼痛 ÷ 2⌋（%）：疼痛 40 → 20%，疼痛 100 → 50%。
## 疼痛 0~1 时失败率为 0，直接判成功、不掷点（初期不该有手感惩罚）。
## 掷点用 #pain.roll（random 1..100），与失血档位、骨折判定用的 #roll 分开，互不覆盖。
##
## 结果只落在标签上：失手 → tag ht.pain.fail；成功 → 没有标签。
## 调用方：先 function hardtrauma:state/pain/check，再按 tag 分失败/成功两支；
## 本函数每次进来先清标签，所以可以反复调用，不会读到上一次的结果。
## 读的是上一秒 pain/recalc 写出的 ht.pain：同一秒内多处检定读数一致。

tag @s remove ht.pain.fail

## 失败率（百分点），留给调用方播报用
scoreboard players operation #pain.need ht.const = @s ht.pain
scoreboard players operation #pain.need ht.const /= #pain.fail.div ht.cfg

execute if score #pain.need ht.const matches ..0 run return fail

execute store result score #pain.roll ht.const run random value 1..100
execute if score #pain.roll ht.const <= #pain.need ht.const run tag @s add ht.pain.fail

execute if entity @s[tag=ht.pain.fail] run playsound minecraft:block.vault.insert_item_fail player @s ~ ~ ~ 0.5 0.8
