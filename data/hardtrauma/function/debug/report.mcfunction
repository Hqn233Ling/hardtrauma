## 调试：转储六部位全部伤情指标，并预算最终生命上限
##
## 用法： /function hardtrauma:debug/report
##       必须由玩家本人执行 —— 读的是执行者 @s 的分数。
##       诊断手册（item/use_diagnostic）也是直接调这里，只有一份读数实现。
##
## 只读：不写任何伤情分数、不施加效果、不改上限。
## 副作用仅三条：占用 ht.const 上五个临时虚拟玩家（#dp #dw #di #df #hp）、
## 把 #sum / #q 刷成本人最新加权值（recalc/sum 本身每 15 秒也会刷一次）、
## 用 bleed/derive 把六部位失血速率刷成当前撕裂伤对应的值（每秒本来也会刷）。
##
## 预测公式与 recalc/max 实际挂的两个修饰器等价：
##   max_health = (20 − 加权感染 / 10) × (1 − 加权内出血 / 100)   下限 1.0

## ---- 先按本人当前分数重算两条加权值与六部位失血速率 ----
function hardtrauma:recalc/sum
function hardtrauma:bleed/derive

## ---- 预算值算成"十分之一 HP"的整数 ----
## #dp = (200 − 感染) × (100 − 内出血) / 100
## 例：50 / 50 → 150 × 50 / 100 = 75 → 7.5 HP
scoreboard players operation #dp ht.const = #c200 ht.const
scoreboard players operation #dp ht.const -= #q ht.const
scoreboard players operation #dw ht.const = #100 ht.const
scoreboard players operation #dw ht.const -= #sum ht.const
scoreboard players operation #dp ht.const *= #dw ht.const
scoreboard players operation #dp ht.const /= #100 ht.const

## 属性下限 1.0：不足 10 个十分之一的一律按 1.0 显示
execute if score #dp ht.const matches ..9 run scoreboard players set #dp ht.const 10

## 拆成整数位与小数位，好让 tellraw 拼出 "7.5"
scoreboard players operation #di ht.const = #dp ht.const
scoreboard players operation #di ht.const /= #c10 ht.const
scoreboard players operation #df ht.const = #dp ht.const
scoreboard players operation #df ht.const %= #c10 ht.const

## ---- 部位明细：严重度 [钝/撕/烧] + 部位量 [失血/内出血/感染] ----
tellraw @s [{"text":"──── HardTrauma 指标 ────","color":"aqua"}]
tellraw @s [{"text":"头  ","color":"yellow"},{"text":"钝 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.hd.blunt"}},{"text":" 撕 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.hd.lac"}},{"text":" 烧 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.hd.burn"}},{"text":"  ｜ ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.hd.bleed"}},{"text":" ","color":"gray"},{"score":{"name":"@s","objective":"ht.hd.ibl"}},{"text":" ","color":"gray"},{"score":{"name":"@s","objective":"ht.hd.inf"}}]
tellraw @s [{"text":"躯干","color":"yellow"},{"text":"钝 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.ts.blunt"}},{"text":" 撕 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.ts.lac"}},{"text":" 烧 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.ts.burn"}},{"text":"  ｜ ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.ts.bleed"}},{"text":" ","color":"gray"},{"score":{"name":"@s","objective":"ht.ts.ibl"}},{"text":" ","color":"gray"},{"score":{"name":"@s","objective":"ht.ts.inf"}}]
tellraw @s [{"text":"左臂","color":"yellow"},{"text":"钝 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.al.blunt"}},{"text":" 撕 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.al.lac"}},{"text":" 烧 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.al.burn"}},{"text":"  ｜ ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.al.bleed"}},{"text":" ","color":"gray"},{"score":{"name":"@s","objective":"ht.al.ibl"}},{"text":" ","color":"gray"},{"score":{"name":"@s","objective":"ht.al.inf"}}]
tellraw @s [{"text":"右臂","color":"yellow"},{"text":"钝 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.ar.blunt"}},{"text":" 撕 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.ar.lac"}},{"text":" 烧 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.ar.burn"}},{"text":"  ｜ ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.ar.bleed"}},{"text":" ","color":"gray"},{"score":{"name":"@s","objective":"ht.ar.ibl"}},{"text":" ","color":"gray"},{"score":{"name":"@s","objective":"ht.ar.inf"}}]
tellraw @s [{"text":"左腿","color":"yellow"},{"text":"钝 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.ll.blunt"}},{"text":" 撕 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.ll.lac"}},{"text":" 烧 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.ll.burn"}},{"text":"  ｜ ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.ll.bleed"}},{"text":" ","color":"gray"},{"score":{"name":"@s","objective":"ht.ll.ibl"}},{"text":" ","color":"gray"},{"score":{"name":"@s","objective":"ht.ll.inf"}}]
tellraw @s [{"text":"右腿","color":"yellow"},{"text":"钝 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.lr.blunt"}},{"text":" 撕 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.lr.lac"}},{"text":" 烧 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.lr.burn"}},{"text":"  ｜ ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.lr.bleed"}},{"text":" ","color":"gray"},{"score":{"name":"@s","objective":"ht.lr.ibl"}},{"text":" ","color":"gray"},{"score":{"name":"@s","objective":"ht.lr.inf"}}]
tellraw @s [{"text":"权重：头 20 / 躯干 30 / 双臂各 10 / 双腿各 15","color":"dark_gray"}]

## ---- 加权与两个修饰器的实际取值 ----
tellraw @s [{"text":"──── 加权与修饰器 ────","color":"aqua"}]
tellraw @s [{"text":"加权内出血 ","color":"white"},{"score":{"name":"#sum","objective":"ht.const"}},{"text":"  → hardtrauma:ibl 总乘 −","color":"gray"},{"score":{"name":"#sum","objective":"ht.const"}},{"text":"%","color":"gray"}]
tellraw @s [{"text":"加权感染   ","color":"white"},{"score":{"name":"#q","objective":"ht.const"}},{"text":"  → hardtrauma:inf 加型 −","color":"gray"},{"score":{"name":"#q","objective":"ht.const"}},{"text":" 的十分之一 HP","color":"gray"}]
tellraw @s [{"text":"全局失血速率 ","color":"white"},{"score":{"name":"@s","objective":"ht.bleed"}},{"text":" / 20（六部位之和，÷20 即每秒掉血）","color":"gray"}]

## 当前血量：取整后播报，方便直接和下面的预测上限对照
execute store result score #hp ht.const run data get entity @s Health 1
tellraw @s [{"text":"当前血量   ","color":"white"},{"score":{"name":"#hp","objective":"ht.const"}},{"text":" HP","color":"gray"}]

## ---- 预测上限 ----
tellraw @s [{"text":"──── 预测生命上限 ────","color":"aqua"}]
tellraw @s [{"text":"(20 − ","color":"gray"},{"score":{"name":"#q","objective":"ht.const"}},{"text":"×0.1) × (1 − ","color":"gray"},{"score":{"name":"#sum","objective":"ht.const"}},{"text":"%) = ","color":"gray"},{"score":{"name":"#di","objective":"ht.const"}},{"text":".","color":"white"},{"score":{"name":"#df","objective":"ht.const"}},{"text":" HP","color":"white"}]

## ---- 与 recalc 已挂上的上限对账 ----
tellraw @s [{"text":"recalc 已挂上限 ","color":"gray"},{"score":{"name":"@s","objective":"ht.max.cache"}},{"text":" HP","color":"gray"}]
execute if score #di ht.const = @s ht.max.cache run tellraw @s [{"text":"OK  修饰器与当前指标同步","color":"green"}]
execute unless score #di ht.const = @s ht.max.cache run tellraw @s [{"text":"!!  缓存滞后 —— 分数变了但修饰器没重挂，跑一次 /function hardtrauma:recalc/effect","color":"red"}]

## ---- 症状阈值预览（按公式复述，不读实体效果）----
tellraw @s [{"text":"──── 症状阈值 ────","color":"aqua"}]
execute if score #sum ht.const matches ..29 run tellraw @s [{"text":"内出血 < 30：无","color":"dark_gray"}]
execute if score #sum ht.const matches 30..69 run tellraw @s [{"text":"内出血 30–69：攻击力 −4、移速 −15%、跳跃 −15%","color":"yellow"}]
execute if score #sum ht.const matches 70.. run tellraw @s [{"text":"内出血 ≥ 70：攻击力 −8、移速 −30%、跳跃 −30%","color":"red"}]
execute if score #q ht.const matches ..29 run tellraw @s [{"text":"感染 < 30：无","color":"dark_gray"}]
execute if score #q ht.const matches 30..69 run tellraw @s [{"text":"感染 30–69：反胃 + 中毒 I","color":"yellow"}]
execute if score #q ht.const matches 70.. run tellraw @s [{"text":"感染 ≥ 70：反胃 + 中毒 II","color":"red"}]
