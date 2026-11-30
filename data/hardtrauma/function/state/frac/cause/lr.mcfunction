## 右腿骨折：打上骨折标签，并立刻重挂该部位减益
##
## 由 hurt/lr/blunt/<档> 掷点命中后调用。已经骨折的部位直接返回：
## 不重置愈合计时，也不重复播报。
## 夹板由物品打 ht.splint.lr 标签；持有它则 recalc/frac 不挂减益，但计时照走。

execute if entity @s[tag=ht.frac.lr] run return 0

tag @s add ht.frac.lr
function hardtrauma:core/recalc/frac
tellraw @s [{"text":"[骨折]","color":"red"},{"text":" 右腿骨折了：移动速度、跳跃、台阶高度全部降到三成，需要夹板固定","color":"gray"}]

playsound minecraft:block.bone_block.break player @s ~ ~ ~ 0.8 0.8
