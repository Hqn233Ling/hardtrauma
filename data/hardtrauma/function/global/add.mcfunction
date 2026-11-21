## 全身伤型：不分部位，一次性给六个部位的同一伤型加同一个值
##
## 为什么单独一层：hurt/* 那套（掷部位 → 单元函数写一个严重度）表达的是「这处伤口有多重」；
## 而僵尸咬、声波震这类是**全身性**的 —— 菌落跟着血走、冲击波震的是整副内脏，没有「哪一处」可掷。
## 所以这里绕过部位掷点，直接对六个部位同时加，字段与上限公式完全沿用 ht.<部位>.inf / .ibl。
##
## 调用：function hardtrauma:global/add {kind:"inf",amount:"4",label:"尸群撕咬",stat:"感染"}
##   kind   = 伤型字段后缀（inf 感染 / ibl 内出血）
##   amount = 六部位各加多少（正数）
##   label  = 播报里的事件名，stat = 播报里的伤型名
## 撤销进度（advancement revoke）由调用方各自负责，这里只管改数值。

execute unless entity @s[tag=hqn.active] run return fail
execute if entity @s[tag=ht.internal] run return fail

$scoreboard players add @s ht.hd.$(kind) $(amount)
$scoreboard players add @s ht.ts.$(kind) $(amount)
$scoreboard players add @s ht.al.$(kind) $(amount)
$scoreboard players add @s ht.ar.$(kind) $(amount)
$scoreboard players add @s ht.ll.$(kind) $(amount)
$scoreboard players add @s ht.lr.$(kind) $(amount)

## 即时封顶：progress/tick 的封顶是每 30 秒一次的，这一次写入不能指望它兜住
$execute if score @s ht.hd.$(kind) matches 101.. run scoreboard players set @s ht.hd.$(kind) 100
$execute if score @s ht.ts.$(kind) matches 101.. run scoreboard players set @s ht.ts.$(kind) 100
$execute if score @s ht.al.$(kind) matches 101.. run scoreboard players set @s ht.al.$(kind) 100
$execute if score @s ht.ar.$(kind) matches 101.. run scoreboard players set @s ht.ar.$(kind) 100
$execute if score @s ht.ll.$(kind) matches 101.. run scoreboard players set @s ht.ll.$(kind) 100
$execute if score @s ht.lr.$(kind) matches 101.. run scoreboard players set @s ht.lr.$(kind) 100

## 立刻对账后果：生命上限、感染的反胃/中毒都在 recalc/effect 里（每秒一次的那份是兜底，不是唯一入口）
function hardtrauma:recalc/effect

$tellraw @s [{"text":"[全身]","color":"dark_red"},{"text":" $(label)","color":"gray"},{"text":"：六部位","color":"gray"},{"text":"$(stat)","color":"red"},{"text":" +$(amount)","color":"red"}]
