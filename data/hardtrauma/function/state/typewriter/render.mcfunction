## 逐字显示 · 渲染（宏：$(shown)）
##
## 为什么不用 {"nbt":"shown"} 组件：实测它在 actionbar 里会把字符串当成「带引号的绿色值」显示
## （灰色引号 + 绿色正文），颜色不受组件样式控制。改成把文本**直接拼进命令**，
## 就是一个普通 text 组件，color / italic 一定生效。
##
## 代价：文本里不能出现 ASCII 双引号或反斜杠（会破坏命令 JSON），
## 台词库的检查规则（check-balance B14）会拦这类字符。

$execute as @e[tag=ht.tw.show,type=minecraft:player] run title @s actionbar {"text":"$(shown)","color":"gray","italic":true}
