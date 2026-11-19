## 重算 max_health —— 用属性修饰器而不是改基础值
##
## 输入：#sum 加权内出血 0-100、#q 加权感染 0-100（由 recalc/sum 算好）
## hardtrauma:ibl  → add_multiplied_total，值 = −(#sum / 100)，按比例压低
## hardtrauma:inf  → add_value，值 = −(#q / 10)，按绝对值压低
## 原版先算加型再算总乘型，所以最终值 = (20 − 感染) × (1 − 内出血比例)，下限 1.0
##
## 两条加权值都没变时直接返回，避免每秒重挂修饰器。

execute if score #sum ht.const = @s ht.cache.ibl if score #q ht.const = @s ht.cache.inf run return 0

scoreboard players operation @s ht.cache.ibl = #sum ht.const
scoreboard players operation @s ht.cache.inf = #q ht.const

## 展示用的整数上限：(200 − 感染) × (100 − 内出血) / 1000
scoreboard players operation #p ht.const = #c200 ht.const
scoreboard players operation #p ht.const -= #q ht.const
scoreboard players operation #max ht.const = #100 ht.const
scoreboard players operation #max ht.const -= #sum ht.const
scoreboard players operation #max ht.const *= #p ht.const
scoreboard players operation #max ht.const /= #c1000 ht.const
execute if score #max ht.const matches ..1 run scoreboard players set #max ht.const 1
scoreboard players operation @s ht.max.cache = #max ht.const

## 摘掉上一轮的修饰器（只在确实挂过时摘，避免控制台刷错误）
execute if entity @s[tag=ht.mod] run attribute @s minecraft:max_health modifier remove hardtrauma:ibl
execute if entity @s[tag=ht.mod] run attribute @s minecraft:max_health modifier remove hardtrauma:inf
tag @s remove ht.mod

## 内出血 → 总乘型
execute store result storage hardtrauma:calc args.ibl double 0.01 run scoreboard players get #sum ht.const
execute if score #sum ht.const matches 1.. run function hardtrauma:recalc/set_ibl with storage hardtrauma:calc args

## 感染 → 加型
execute store result storage hardtrauma:calc args.inf double 0.1 run scoreboard players get #q ht.const
execute if score #q ht.const matches 1.. run function hardtrauma:recalc/set_inf with storage hardtrauma:calc args

## 只要挂过任意一个，就记下标记，供下次摘除
execute if score #sum ht.const matches 1.. run tag @s add ht.mod
execute if score #q ht.const matches 1.. run tag @s add ht.mod
