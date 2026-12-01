## 测试面板 · 打开入口
##
## 用法（需要 op）：/function hardtrauma:core/debug/panel
## 给的是「全道具 + 一键切换健康状态」，只给自己，不影响其他玩家。

execute unless entity @s[tag=hqn.active] run tag @s add hqn.active

dialog show @s hardtrauma:debug
