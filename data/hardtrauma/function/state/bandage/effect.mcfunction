## 绷带 · 效果层（纯状态操作，**不许出现任何 tellraw / title / playsound**）
##
## @s = 被包扎的那名玩家（自用时就是执行者；以后对他人施治时就是目标）。
## 参数：part = 部位键（hd/ts/al/ar/ll/lr），name = 中文部位名（给 hemostat/release 用）
##
## 失血是派生量（lac ÷ 5），所以「止血」不是写分数，而是打 ht.stop 让该部位速率归零；
## 绷带不再一次削掉撕裂伤，改由 bandage/mend 每秒 −1 把伤口合上。不回血，对钝器与内出血无效。
## 处理该部位前先取下这一处的夹钳（只解这一处，其余部位照旧夹着）。
##
## 这条函数的形状就是「可换人」的关键：它只认 @s，谁被当作 @s 就治谁。

$function hardtrauma:state/hemostat/release {part:"$(part)",name:"$(name)"}
$scoreboard players operation @s ht.$(part).burn -= #bandage.burn ht.cfg
$execute if score @s ht.$(part).burn matches ..0 run scoreboard players set @s ht.$(part).burn 0
$tag @s add ht.stop.$(part)

## 包扎即刻生效：顺手对账一次减益，不用等下一秒的定时对账
function hardtrauma:core/recalc/bandage
function hardtrauma:state/bleed/derive
