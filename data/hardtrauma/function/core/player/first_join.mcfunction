## 玩家首次加入：发放《伤情手册》+ 一本诊断手册
##
## 由 advancement/first_join.json 的 tick 触发器驱动。进度一经完成就不会再次触发，
## 所以这里不需要额外的去重标记；重装数据包也不会重发。
## 与 player/init 相互独立：那边只负责数值初始化，这边只管发书。

loot give @s loot hardtrauma:items/intro_book

tellraw @s [{"text":"[伤情手册]","color":"aqua"},{"text":" 已放入背包，右键翻开。","color":"gray"}]

loot give @s loot hardtrauma:items/diagnostic

tellraw @s [{"text":"[诊断手册]","color":"aqua"},{"text":" 已放入背包，右键翻开。","color":"gray"}]