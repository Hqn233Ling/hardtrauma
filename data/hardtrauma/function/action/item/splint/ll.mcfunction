## 左腿 · 夹板：固定该部位的骨折
##
## 夹板只打标签、不改伤情：骨折标签留着，愈合计时继续走，减益由 recalc/frac 立刻摘掉。
## 已经有夹板就报错返回（重复使用没有意义）；没有骨折也允许固定，只是暂时没有效果。

execute if entity @s[tag=ht.splint.ll] run return run tellraw @s [{"text":"[夹板]","color":"red"},{"text":" 左腿已经固定过了","color":"gray"}]
## 处理该部位前先取下这一处的夹钳（只解这一处，其余部位照旧夹着，见 hemostat/release）
function hardtrauma:state/hemostat/release {part:"ll",name:"左腿"}

tag @s add ht.splint.ll
function hardtrauma:core/recalc/frac
function hardtrauma:core/recalc/splint
execute if entity @s[tag=ht.frac.ll] run tellraw @s [{"text":"[夹板]","color":"gold"},{"text":" 左腿：夹板已固定，120 秒后骨折痊愈","color":"gray"}]
execute unless entity @s[tag=ht.frac.ll] run tellraw @s [{"text":"[夹板]","color":"gold"},{"text":" 左腿：夹板已固定（该部位没有骨折）","color":"gray"}]

playsound minecraft:block.wood.place player @s ~ ~ ~ 0.8 1.0
