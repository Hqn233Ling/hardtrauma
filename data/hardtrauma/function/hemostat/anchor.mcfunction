## 夹持锚点：记下此刻的位置（厘米整数 = 坐标 ×100）并挂上汇总标签 ht.hemo
##
## 只有第一个部位被夹住时会调用一次；之后再加第二个部位不重记锚点，
## 这样「同一站姿下夹住多处」不会因为记录时刻不同而误判移动。

execute store result score @s ht.pos.x run data get entity @s Pos[0] 100
execute store result score @s ht.pos.y run data get entity @s Pos[1] 100
execute store result score @s ht.pos.z run data get entity @s Pos[2] 100
tag @s add ht.hemo