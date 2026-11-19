## 绷带：消耗后弹出部位选择框，选中的部位清空撕裂伤与失血
##
## 为什么不在这一步直接清：dialog 的按钮只能跑权限 0 的命令（普通玩家不是 OP），
## 所以按钮只写 /trigger ht.pick，真正的分数结算交给 tick 里的 item/bandage/apply。
##
## ht.armed 记录「刚消耗过一次绷带」，结算一次后归零：
## 这样手打 /trigger ht.pick set 3 不会白嫖一次清理。

advancement revoke @s only hardtrauma:use_bandage

scoreboard players set @s ht.armed 1

scoreboard players enable @s ht.pick

dialog show @s hardtrauma:bandage
