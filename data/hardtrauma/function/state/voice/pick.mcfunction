## 宏：从 $(group) 组里随机挑一句，交给 say
##
## 长度用 `data get` 直接读列表（返回元素个数），所以台词库加减句子不用改任何数字。

$execute store result score #v.len ht.const run data get storage hardtrauma:voice lib.$(group)
execute if score #v.len ht.const matches ..0 run return fail

execute store result score #v.idx ht.const run random value 0..99
scoreboard players operation #v.idx ht.const %= #v.len ht.const

$data modify storage hardtrauma:voice arg set value {group:"$(group)"}
execute store result storage hardtrauma:voice arg.idx int 1 run scoreboard players get #v.idx ht.const
function hardtrauma:state/voice/say with storage hardtrauma:voice arg
