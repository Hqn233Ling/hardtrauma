## 每刻：玩家初始化、死亡检测、1 秒分频

execute as @a unless score @s ht.init matches 1 run function hardtrauma:core/player/init
execute as @a run function hardtrauma:core/player/check_death

## 绷带部位选择：dialog 按钮只能跑权限 0 的 /trigger，真正的分数结算在这里
execute as @a[tag=hqn.active,scores={ht.bandage.pick=1..}] run function hardtrauma:action/item/bandage/apply

## 手术剪刀部位选择：同样由 dialog 按钮写 /trigger
execute as @a[tag=hqn.active,scores={ht.scissors.pick=1..}] run function hardtrauma:action/item/scissors/apply

## 手术剪刀·切割部位选择：下蹲分支的另一套窗口，同样由 /trigger 写分数
execute as @a[tag=hqn.active,scores={ht.scissors.cut=1..}] run function hardtrauma:action/item/scissors/apply_cut

## 止血钳部位选择：同样由 dialog 按钮写 /trigger
execute as @a[tag=hqn.active,scores={ht.hemostat.pick=1..}] run function hardtrauma:action/item/hemostat/apply

## 止血钳夹持：每刻比对位置，一动就解除全部夹持
execute as @a[tag=ht.hemo,tag=hqn.active] run function hardtrauma:state/hemostat/check

## 止血带部位选择：同样由 dialog 按钮写 /trigger
execute as @a[tag=hqn.active,scores={ht.tq.pick=1..}] run function hardtrauma:action/item/tourniquet/apply

## 消毒剂部位选择：同样由 dialog 按钮写 /trigger
execute as @a[tag=hqn.active,scores={ht.antiseptic.pick=1..}] run function hardtrauma:action/item/antiseptic/apply

## 夹板部位选择：同样由 dialog 按钮写 /trigger
execute as @a[tag=hqn.active,scores={ht.splint.pick=1..}] run function hardtrauma:action/item/splint/apply

## 操作中守卫：窗口开着时，人一动就强制关窗并摘标记
execute as @a[tag=ht.busy] run function hardtrauma:state/busy/check

## 逐字显示：只有真的有人在「说话」时才推进（单实例，归属由 start 把关）
scoreboard players add #tw.t ht.timer 1
execute if score #tw.t ht.timer >= #tw.speed ht.cfg if entity @e[tag=ht.tw.show] run function hardtrauma:state/typewriter/step
execute if score #tw.t ht.timer >= #tw.speed ht.cfg run scoreboard players set #tw.t ht.timer 0

## 听觉反馈：世界时间取模定拍（只有自己听得到）
execute store result score #gt ht.const run time query gametime
## 注意：必须 at @s —— execute as 只换执行者、不换位置，声音会留在服务器坐标（原点）而听不见
execute as @a[tag=ht.fb.pulse] at @s run function hardtrauma:state/fb/beat
execute as @a[tag=ht.fb.breathe] at @s run function hardtrauma:state/fb/breath

scoreboard players add #tick ht.timer 1
execute if score #tick ht.timer >= #sec.ticks ht.cfg run function hardtrauma:core/second

