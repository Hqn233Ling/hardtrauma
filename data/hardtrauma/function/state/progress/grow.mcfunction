## 内出血 / 感染自增长：每 5 秒一次，只有 > 0 的分数才乘
##
## 内出血 ×1.5（×15 ÷ 10）、感染 ×1.1（×11 ÷ 10），整数向下取整。
## 先乘后除：先除再乘会把 1 点抹成 0，且 1 点的内出血乘完仍是 1（1.5 取整），
## 只能靠 progress/tick 里每 30 秒的 −1 自然回落掉回 0。
## 封顶 100 必须有：不封顶时加权和会超过 100，上限公式的 (100 − 和) 会变负数。

## ---- 内出血：×1.5 ----
## 头
execute if score @s ht.hd.ibl matches 1.. run scoreboard players operation @s ht.hd.ibl *= #grow.ibl.mul ht.cfg
scoreboard players operation @s ht.hd.ibl /= #grow.div ht.cfg
execute if score @s ht.hd.ibl matches 101.. run scoreboard players set @s ht.hd.ibl 100

## 躯干
execute if score @s ht.ts.ibl matches 1.. run scoreboard players operation @s ht.ts.ibl *= #grow.ibl.mul ht.cfg
scoreboard players operation @s ht.ts.ibl /= #grow.div ht.cfg
execute if score @s ht.ts.ibl matches 101.. run scoreboard players set @s ht.ts.ibl 100

## 左臂
execute if score @s ht.al.ibl matches 1.. run scoreboard players operation @s ht.al.ibl *= #grow.ibl.mul ht.cfg
scoreboard players operation @s ht.al.ibl /= #grow.div ht.cfg
execute if score @s ht.al.ibl matches 101.. run scoreboard players set @s ht.al.ibl 100

## 右臂
execute if score @s ht.ar.ibl matches 1.. run scoreboard players operation @s ht.ar.ibl *= #grow.ibl.mul ht.cfg
scoreboard players operation @s ht.ar.ibl /= #grow.div ht.cfg
execute if score @s ht.ar.ibl matches 101.. run scoreboard players set @s ht.ar.ibl 100

## 左腿
execute if score @s ht.ll.ibl matches 1.. run scoreboard players operation @s ht.ll.ibl *= #grow.ibl.mul ht.cfg
scoreboard players operation @s ht.ll.ibl /= #grow.div ht.cfg
execute if score @s ht.ll.ibl matches 101.. run scoreboard players set @s ht.ll.ibl 100

## 右腿
execute if score @s ht.lr.ibl matches 1.. run scoreboard players operation @s ht.lr.ibl *= #grow.ibl.mul ht.cfg
scoreboard players operation @s ht.lr.ibl /= #grow.div ht.cfg
execute if score @s ht.lr.ibl matches 101.. run scoreboard players set @s ht.lr.ibl 100

## ---- 感染：×1.1 ----
## 头
execute if score @s ht.hd.inf matches 1.. run scoreboard players operation @s ht.hd.inf *= #grow.inf.mul ht.cfg
scoreboard players operation @s ht.hd.inf /= #grow.div ht.cfg
execute if score @s ht.hd.inf matches 101.. run scoreboard players set @s ht.hd.inf 100

## 躯干
execute if score @s ht.ts.inf matches 1.. run scoreboard players operation @s ht.ts.inf *= #grow.inf.mul ht.cfg
scoreboard players operation @s ht.ts.inf /= #grow.div ht.cfg
execute if score @s ht.ts.inf matches 101.. run scoreboard players set @s ht.ts.inf 100

## 左臂
execute if score @s ht.al.inf matches 1.. run scoreboard players operation @s ht.al.inf *= #grow.inf.mul ht.cfg
scoreboard players operation @s ht.al.inf /= #grow.div ht.cfg
execute if score @s ht.al.inf matches 101.. run scoreboard players set @s ht.al.inf 100

## 右臂
execute if score @s ht.ar.inf matches 1.. run scoreboard players operation @s ht.ar.inf *= #grow.inf.mul ht.cfg
scoreboard players operation @s ht.ar.inf /= #grow.div ht.cfg
execute if score @s ht.ar.inf matches 101.. run scoreboard players set @s ht.ar.inf 100

## 左腿
execute if score @s ht.ll.inf matches 1.. run scoreboard players operation @s ht.ll.inf *= #grow.inf.mul ht.cfg
scoreboard players operation @s ht.ll.inf /= #grow.div ht.cfg
execute if score @s ht.ll.inf matches 101.. run scoreboard players set @s ht.ll.inf 100

## 右腿
execute if score @s ht.lr.inf matches 1.. run scoreboard players operation @s ht.lr.inf *= #grow.inf.mul ht.cfg
scoreboard players operation @s ht.lr.inf /= #grow.div ht.cfg
execute if score @s ht.lr.inf matches 101.. run scoreboard players set @s ht.lr.inf 100
