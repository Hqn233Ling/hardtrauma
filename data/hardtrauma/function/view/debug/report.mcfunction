## 诊断 HUD：六部位读数（钝器 / 撕裂 / 烧伤 / 内出血 / 感染）
##
## 用法： /function hardtrauma:view/debug/report
##       必须由玩家本人执行 —— 读的是执行者 @s 的分数。
##       诊断手册（item/use_diagnostic）也是直接调这里，只有一份读数实现。
##
## 只读：不写任何分数、不施加效果、不改上限；不显示修饰器、阈值与减益推演。
##
## 版式：一行一个部位，六个部位各自列出钝器 / 撕裂 / 烧伤 / 内出血 / 感染五个读数，
##       图下一段只列出当前存在的出血与骨折·夹板状态。
##       不做人形图：原版是比例字体，图形只能靠字宽凑格，容易错位，
##       而这张 HUD 要的是读数，不是示意图。
tellraw @s [{"text":"【诊断】","color":"aqua"},{"text":" 六部位伤情","color":"gray"}]
tellraw @s [{"text":"头部","color":"yellow"},{"text":"    钝器 ","color":"gray"},{"score":{"name":"@s","objective":"ht.hd.blunt"},"color":"white"},{"text":"    撕裂 ","color":"gray"},{"score":{"name":"@s","objective":"ht.hd.lac"},"color":"white"},{"text":"    烧伤 ","color":"gray"},{"score":{"name":"@s","objective":"ht.hd.burn"},"color":"white"},{"text":"    内出血 ","color":"gray"},{"score":{"name":"@s","objective":"ht.hd.ibl"},"color":"white"},{"text":"    感染 ","color":"gray"},{"score":{"name":"@s","objective":"ht.hd.inf"},"color":"white"}]
execute if entity @s[tag=ht.tq.hd] run tellraw @s [{"text":"  止血带：","color":"red"},{"text":"头部","color":"yellow"},{"text":" 绑着（内出血每秒 +1）","color":"gray"}]
tellraw @s [{"text":"躯干","color":"yellow"},{"text":"    钝器 ","color":"gray"},{"score":{"name":"@s","objective":"ht.ts.blunt"},"color":"white"},{"text":"    撕裂 ","color":"gray"},{"score":{"name":"@s","objective":"ht.ts.lac"},"color":"white"},{"text":"    烧伤 ","color":"gray"},{"score":{"name":"@s","objective":"ht.ts.burn"},"color":"white"},{"text":"    内出血 ","color":"gray"},{"score":{"name":"@s","objective":"ht.ts.ibl"},"color":"white"},{"text":"    感染 ","color":"gray"},{"score":{"name":"@s","objective":"ht.ts.inf"},"color":"white"}]
execute if entity @s[tag=ht.tq.ts] run tellraw @s [{"text":"  止血带：","color":"red"},{"text":"躯干","color":"yellow"},{"text":" 绑着（内出血每秒 +1）","color":"gray"}]
tellraw @s [{"text":"左臂","color":"yellow"},{"text":"    钝器 ","color":"gray"},{"score":{"name":"@s","objective":"ht.al.blunt"},"color":"white"},{"text":"    撕裂 ","color":"gray"},{"score":{"name":"@s","objective":"ht.al.lac"},"color":"white"},{"text":"    烧伤 ","color":"gray"},{"score":{"name":"@s","objective":"ht.al.burn"},"color":"white"},{"text":"    内出血 ","color":"gray"},{"score":{"name":"@s","objective":"ht.al.ibl"},"color":"white"},{"text":"    感染 ","color":"gray"},{"score":{"name":"@s","objective":"ht.al.inf"},"color":"white"}]
execute if entity @s[tag=ht.tq.al] run tellraw @s [{"text":"  止血带：","color":"red"},{"text":"左臂","color":"yellow"},{"text":" 绑着（内出血每秒 +1）","color":"gray"}]
tellraw @s [{"text":"右臂","color":"yellow"},{"text":"    钝器 ","color":"gray"},{"score":{"name":"@s","objective":"ht.ar.blunt"},"color":"white"},{"text":"    撕裂 ","color":"gray"},{"score":{"name":"@s","objective":"ht.ar.lac"},"color":"white"},{"text":"    烧伤 ","color":"gray"},{"score":{"name":"@s","objective":"ht.ar.burn"},"color":"white"},{"text":"    内出血 ","color":"gray"},{"score":{"name":"@s","objective":"ht.ar.ibl"},"color":"white"},{"text":"    感染 ","color":"gray"},{"score":{"name":"@s","objective":"ht.ar.inf"},"color":"white"}]
execute if entity @s[tag=ht.tq.ar] run tellraw @s [{"text":"  止血带：","color":"red"},{"text":"右臂","color":"yellow"},{"text":" 绑着（内出血每秒 +1）","color":"gray"}]
tellraw @s [{"text":"左腿","color":"yellow"},{"text":"    钝器 ","color":"gray"},{"score":{"name":"@s","objective":"ht.ll.blunt"},"color":"white"},{"text":"    撕裂 ","color":"gray"},{"score":{"name":"@s","objective":"ht.ll.lac"},"color":"white"},{"text":"    烧伤 ","color":"gray"},{"score":{"name":"@s","objective":"ht.ll.burn"},"color":"white"},{"text":"    内出血 ","color":"gray"},{"score":{"name":"@s","objective":"ht.ll.ibl"},"color":"white"},{"text":"    感染 ","color":"gray"},{"score":{"name":"@s","objective":"ht.ll.inf"},"color":"white"}]
execute if entity @s[tag=ht.tq.ll] run tellraw @s [{"text":"  止血带：","color":"red"},{"text":"左腿","color":"yellow"},{"text":" 绑着（内出血每秒 +1）","color":"gray"}]
tellraw @s [{"text":"右腿","color":"yellow"},{"text":"    钝器 ","color":"gray"},{"score":{"name":"@s","objective":"ht.lr.blunt"},"color":"white"},{"text":"    撕裂 ","color":"gray"},{"score":{"name":"@s","objective":"ht.lr.lac"},"color":"white"},{"text":"    烧伤 ","color":"gray"},{"score":{"name":"@s","objective":"ht.lr.burn"},"color":"white"},{"text":"    内出血 ","color":"gray"},{"score":{"name":"@s","objective":"ht.lr.ibl"},"color":"white"},{"text":"    感染 ","color":"gray"},{"score":{"name":"@s","objective":"ht.lr.inf"},"color":"white"}]
execute if entity @s[tag=ht.tq.lr] run tellraw @s [{"text":"  止血带：","color":"red"},{"text":"右腿","color":"yellow"},{"text":" 绑着（内出血每秒 +1）","color":"gray"}]

## ---- 视图下方：出血与骨折/夹板状态 ----
tellraw @s [{"text":"── 状态 ──","color":"dark_aqua"}]
execute if score @s ht.hd.bleed matches 1.. run tellraw @s [{"text":"头部","color":"yellow"},{"text":" 出血 ","color":"red"},{"score":{"name":"@s","objective":"ht.hd.bleed"},"color":"white"}]
execute if score @s ht.ts.bleed matches 1.. run tellraw @s [{"text":"躯干","color":"yellow"},{"text":" 出血 ","color":"red"},{"score":{"name":"@s","objective":"ht.ts.bleed"},"color":"white"}]
execute if score @s ht.al.bleed matches 1.. run tellraw @s [{"text":"左臂","color":"yellow"},{"text":" 出血 ","color":"red"},{"score":{"name":"@s","objective":"ht.al.bleed"},"color":"white"}]
execute if score @s ht.ar.bleed matches 1.. run tellraw @s [{"text":"右臂","color":"yellow"},{"text":" 出血 ","color":"red"},{"score":{"name":"@s","objective":"ht.ar.bleed"},"color":"white"}]
execute if score @s ht.ll.bleed matches 1.. run tellraw @s [{"text":"左腿","color":"yellow"},{"text":" 出血 ","color":"red"},{"score":{"name":"@s","objective":"ht.ll.bleed"},"color":"white"}]
execute if score @s ht.lr.bleed matches 1.. run tellraw @s [{"text":"右腿","color":"yellow"},{"text":" 出血 ","color":"red"},{"score":{"name":"@s","objective":"ht.lr.bleed"},"color":"white"}]
execute if score @s ht.bleed matches ..0 run tellraw @s [{"text":"无活动性出血","color":"gray"}]

## 止血钳夹持：位置一变就全部解除，所以只报「夹持中」不逐部位列
execute if entity @s[tag=ht.hemo] run tellraw @s [{"text":"止血钳 ","color":"dark_red"},{"text":"夹持中（移动即解除）","color":"dark_gray"}]

## 疼痛值：全部位全伤型加权派生，越高越容易让需要动手的操作失手
tellraw @s [{"text":"疼痛 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.pain"},"color":"white"},{"text":" / 100（越高越容易手抖）","color":"dark_gray"}]

## 成瘾值：只有正值才有后果（>40 反胃、>80 凋零）
execute if score @s ht.addict matches 1.. run tellraw @s [{"text":"成瘾 ","color":"dark_red"},{"score":{"name":"@s","objective":"ht.addict"},"color":"white"},{"text":" 依赖中","color":"gray"}]
execute if score @s ht.addict matches -100 run tellraw @s [{"text":"成瘾 干净","color":"green"}]
execute if score @s ht.addict matches -99..-1 run tellraw @s [{"text":"成瘾 ","color":"yellow"},{"score":{"name":"@s","objective":"ht.addict"},"color":"white"},{"text":" 戒断中","color":"yellow"}]
execute if score @s ht.addict matches 0 run tellraw @s [{"text":"成瘾 0","color":"gray"}]
execute if entity @s[tag=ht.frac.ll,tag=!ht.splint.ll] run tellraw @s [{"text":"左腿 骨折（未固定）","color":"red"}]
execute if entity @s[tag=ht.frac.ll,tag=ht.splint.ll] run tellraw @s [{"text":"左腿 骨折（已固定 ","color":"yellow"},{"score":{"name":"@s","objective":"ht.ll.frac"},"color":"white"},{"text":" / 120 秒）","color":"yellow"}]
execute if entity @s[tag=ht.splint.ll,tag=!ht.frac.ll] run tellraw @s [{"text":"左腿 夹板（无骨折）","color":"aqua"}]
execute if entity @s[tag=ht.frac.lr,tag=!ht.splint.lr] run tellraw @s [{"text":"右腿 骨折（未固定）","color":"red"}]
execute if entity @s[tag=ht.frac.lr,tag=ht.splint.lr] run tellraw @s [{"text":"右腿 骨折（已固定 ","color":"yellow"},{"score":{"name":"@s","objective":"ht.lr.frac"},"color":"white"},{"text":" / 120 秒）","color":"yellow"}]
execute if entity @s[tag=ht.splint.lr,tag=!ht.frac.lr] run tellraw @s [{"text":"右腿 夹板（无骨折）","color":"aqua"}]
execute if entity @s[tag=ht.frac.al,tag=!ht.splint.al] run tellraw @s [{"text":"左臂 骨折（未固定）","color":"red"}]
execute if entity @s[tag=ht.frac.al,tag=ht.splint.al] run tellraw @s [{"text":"左臂 骨折（已固定 ","color":"yellow"},{"score":{"name":"@s","objective":"ht.al.frac"},"color":"white"},{"text":" / 120 秒）","color":"yellow"}]
execute if entity @s[tag=ht.splint.al,tag=!ht.frac.al] run tellraw @s [{"text":"左臂 夹板（无骨折）","color":"aqua"}]
execute if entity @s[tag=ht.frac.ar,tag=!ht.splint.ar] run tellraw @s [{"text":"右臂 骨折（未固定）","color":"red"}]
execute if entity @s[tag=ht.frac.ar,tag=ht.splint.ar] run tellraw @s [{"text":"右臂 骨折（已固定 ","color":"yellow"},{"score":{"name":"@s","objective":"ht.ar.frac"},"color":"white"},{"text":" / 120 秒）","color":"yellow"}]
execute if entity @s[tag=ht.splint.ar,tag=!ht.frac.ar] run tellraw @s [{"text":"右臂 夹板（无骨折）","color":"aqua"}]
execute if score @s ht.fb.period matches 1.. run tellraw @s [{"text":"心跳 ","color":"dark_gray"},{"score":{"name":"@s","objective":"ht.fb.period"},"color":"gray"},{"text":" tick/拍（越短越急）","color":"dark_gray"}]
execute if score @s ht.fb.period matches ..0 run tellraw @s [{"text":"心跳 平稳","color":"dark_gray"}]

execute unless entity @s[tag=ht.frac.ll] unless entity @s[tag=ht.splint.ll] unless entity @s[tag=ht.frac.lr] unless entity @s[tag=ht.splint.lr] unless entity @s[tag=ht.frac.al] unless entity @s[tag=ht.splint.al] unless entity @s[tag=ht.frac.ar] unless entity @s[tag=ht.splint.ar] run tellraw @s [{"text":"四肢无骨折与夹板","color":"gray"}]
