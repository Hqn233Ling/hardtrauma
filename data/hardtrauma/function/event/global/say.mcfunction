## 全身伤型 · 播报（宏：n / label / stat，来自 event/global/add 写的 storage）
##
## 数值用字面量拼进文本，因此改配置后提示会跟着变；不要在这里写死 +4。
$tellraw @s [{"text":"[全身]","color":"dark_red"},{"text":" $(label)","color":"gray"},{"text":"：六处","color":"gray"},{"text":"$(stat)","color":"red"},{"text":" +$(n)","color":"red"}]
