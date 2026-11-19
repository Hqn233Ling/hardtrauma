## 施加两条系统后果：重算上限 + 挂伴随状态
##
## 加权值由 recalc/sum 算出：#sum 内出血、#q 感染
## 维护：改动任何 ht.<部位>.ibl / .inf 或严重度后，调用本函数。

function hardtrauma:recalc/sum

## 内出血的三个属性修饰器：只在加权值变化时重挂
## 必须放在 recalc/max 之前 —— 它靠 ht.cache.ibl 判断「变了没」，而缓存由 max 更新
execute unless score #sum ht.const = @s ht.cache.ibl run function hardtrauma:recalc/ibl_attr

function hardtrauma:recalc/max

## 感染：反胃 + 中毒，30 起 1 级、70 起中毒 2 级（反胃不叠级）
## 反胃与中毒没有属性等价物，仍用效果；2 秒续期由每秒一次的本函数保证
execute if score #q ht.const matches 30.. run effect give @s minecraft:nausea 3 0 true
execute if score #q ht.const matches 30.. run effect give @s minecraft:poison 3 0 true
execute if score #q ht.const matches 70.. run effect give @s minecraft:poison 3 1 true
