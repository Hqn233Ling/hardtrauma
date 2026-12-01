## 绷带 · 表现层（只有播报与音效，**不许改任何状态**）
##
## @s = 被包扎的人。以后对他人施治时，这里要改成「双方各说一句」，
## 所以文案里不要出现「你」这种把人称写死的说法。

$tellraw @s [{"text":"[绷带]","color":"gold"},{"text":" $(name)：失血已停止、烧伤 −10，撕裂伤开始收口","color":"gray"}]

playsound minecraft:block.wool.place player @s ~ ~ ~ 0.8 1.0
