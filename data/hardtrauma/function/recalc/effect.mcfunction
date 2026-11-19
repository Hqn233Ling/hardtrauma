## 施加两条系统后果：重算上限 + 挂伴随效果
##
## 加权值由 recalc/sum 算出：#sum 内出血、#q 感染
## 维护：改动任何 ht.<部位>.ibl / .inf 或严重度后，调用本函数。

function hardtrauma:recalc/sum

function hardtrauma:recalc/max

## 内出血：虚弱 + 缓慢，30 起 1 级、70 起 2 级
execute if score #sum ht.const matches 30.. run effect give @s minecraft:weakness 2 0 true
execute if score #sum ht.const matches 30.. run effect give @s minecraft:slowness 2 0 true
execute if score #sum ht.const matches 70.. run effect give @s minecraft:weakness 2 1 true
execute if score #sum ht.const matches 70.. run effect give @s minecraft:slowness 2 1 true

## 感染：反胃 + 中毒，30 起 1 级、70 起中毒 2 级（反胃不叠级）
execute if score #q ht.const matches 30.. run effect give @s minecraft:nausea 3 0 true
execute if score #q ht.const matches 30.. run effect give @s minecraft:poison 3 0 true
execute if score #q ht.const matches 70.. run effect give @s minecraft:poison 3 1 true
