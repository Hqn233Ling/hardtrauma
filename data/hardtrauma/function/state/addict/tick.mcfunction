## 成瘾值 ht.addict：范围 -100（干净）~ 100（重度依赖）
##
## 每秒结算一次，由 second.mcfunction 调用：
##   > 0   每秒 +2（依赖加深）
##   <= 0  每秒 -1（朝 -100 回落）
## 出界即钳回，所以只有 -100 与 100 两个稳定点。
##
## 后果只看正值：
##   > 0    每秒视角随机小幅偏移（左右 ±2°、上下 ±1°，见 addict/sway）
##   > 40   反胃
##   > 80   凋零 I
## 效果一律给 2 秒：条件消失后最多 1 秒自然过期，不需要额外的清除逻辑。
##
## 目前没有提高成瘾值的来源（计划中的吗啡等药物才会用），
## 所以正常流程里它会稳定停在 -100；调数值用 /scoreboard players set。

execute if score @s ht.addict matches 1.. run scoreboard players operation @s ht.addict += #addict.up ht.cfg
execute if score @s ht.addict matches ..0 run scoreboard players operation @s ht.addict -= #addict.down ht.cfg
execute if score @s ht.addict > #addict.max ht.cfg run scoreboard players operation @s ht.addict = #addict.max ht.cfg
execute if score @s ht.addict < #addict.min ht.cfg run scoreboard players operation @s ht.addict = #addict.min ht.cfg

## 视角抖动：每秒只抖一次，正值才抖
execute if score @s ht.addict matches 1.. run function hardtrauma:state/addict/sway

## 反胃 / 凋零
execute if score @s ht.addict >= #addict.nausea ht.cfg run effect give @s minecraft:nausea 2 0 true
execute if score @s ht.addict >= #addict.wither ht.cfg run effect give @s minecraft:wither 2 0 true
