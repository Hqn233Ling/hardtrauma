## 蜘蛛 / 洞穴蜘蛛命中玩家：毒牙 —— 全身感染 +3
##
## 比僵尸轻一档：毒牙的菌量少，但蜘蛛出手快、次数多，累计起来不比僵尸慢。
advancement revoke @s only hardtrauma:global/infect/venom
function hardtrauma:event/global/add {kind:"inf",amt:"#g.inf.venom",label:"毒牙",stat:"感染"}
