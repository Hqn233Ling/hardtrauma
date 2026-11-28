## 施加系统后果：重算上限 + 挂伴随状态 + 钝器伤的部位后果
##
## 加权值由 recalc/sum 算出：#sum 内出血、#q 感染
## 维护：改动任何 ht.<部位>.blunt / .ibl / .inf 后，调用本函数。

function hardtrauma:core/recalc/sum

## 内出血的三个属性修饰器：只在加权值变化时重挂
## 必须放在 recalc/max 之前 —— 它靠 ht.cache.ibl 判断「变了没」，而缓存由 max 更新
execute unless score #sum ht.const = @s ht.cache.ibl run function hardtrauma:core/recalc/ibl_attr

function hardtrauma:core/recalc/max

## 感染：反胃 + 中毒，30 起 1 级、70 起中毒 2 级（反胃不叠级）
## 反胃与中毒没有属性等价物，仍用效果；2 秒续期由每秒一次的本函数保证
execute if score #q ht.const >= #inf.mild ht.cfg run effect give @s minecraft:nausea 3 0 true
execute if score #q ht.const >= #inf.mild ht.cfg run effect give @s minecraft:poison 3 0 true
execute if score #q ht.const >= #inf.severe ht.cfg run effect give @s minecraft:poison 3 1 true

## 钝器伤的部位后果：腿/手走属性修饰器，头部走失明掷点（每秒幂等对账，不带缓存）
function hardtrauma:core/recalc/blunt

## 包扎部位的后果：ht.stop.<部位> 存在时按钝器伤 I 级压低该部位（同样每秒幂等对账）
function hardtrauma:core/recalc/bandage

## 骨折后果：骨折且没有夹板固定的部位，六条属性整体 ×0.3（同样每秒幂等对账）
function hardtrauma:core/recalc/frac

## 夹板负担：绑着夹板的肢体按绷带的两倍压低（同样每秒幂等对账，与骨折减益互斥）
function hardtrauma:core/recalc/splint
