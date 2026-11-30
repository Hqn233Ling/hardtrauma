## 逐字显示工具 · 入口（由调用方以玩家身份执行）
##
## 用法（先写 pending，再调用；确认拿到播放权才会提交给 text）：
##   data modify storage hardtrauma:type pending set value "左臂：包扎被扯松了。"
##   execute as @s run function hardtrauma:state/typewriter/start
##
## 同一时间只播一段。归属规则：
##   - 正在播**别人**的台词 → 本次直接丢弃（pending 留在那也没关系：text 不会被覆盖）
##   - 正在播**自己**的台词 → 用自己的新台词顶掉旧的
##
## ⚠️ 必须先写 pending 而不是直接写 text：如果在 start 里才做归属判断，
##    调用方早把 text 覆盖了，被拒的那句话会顶进正在播的人嘴里（串台）。

execute if entity @e[tag=ht.tw.show] unless entity @s[tag=ht.tw.show] run return fail

data modify storage hardtrauma:type text set from storage hardtrauma:type pending
tag @e remove ht.tw.show
tag @s add ht.tw.show
scoreboard players set #tw.n ht.const 1
function hardtrauma:state/typewriter/step
