## 牛奶：饮下后成瘾 -50（最低 -100）
##
## 原版牛奶同时清空全部状态效果，所以刚吃金浆果拿到的伤害吸收也会一起消失。
## 这是原版行为，本包不拦、也不补偿。
##
## 进度每次都要撤销，否则同一次登录只能生效一次。

advancement revoke @s only hardtrauma:drink_milk

## 总开关：未开启时不写数据（牛奶本身的原版清效果不受影响）
execute unless entity @s[tag=hqn.active] run return fail

scoreboard players remove @s ht.addict 50
execute if score @s ht.addict matches ..-101 run scoreboard players set @s ht.addict -100

tellraw @s [{"text":"[牛奶]","color":"white"},{"text":" 成瘾 -50","color":"green"}]
