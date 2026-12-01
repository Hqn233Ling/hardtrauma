## 操作中 · 结案：关窗 + 摘标记
##
## 三个入口共用：选完部位（各 apply）、位置变动（check）、超时（second）。
## 没开着窗时调用也无害：dialog clear 对没窗口的玩家是空操作。

dialog clear @s
tag @s remove ht.busy
scoreboard players set @s ht.busy.t 0
