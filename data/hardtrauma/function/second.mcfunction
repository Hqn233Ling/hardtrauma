## 每秒结算

scoreboard players set #tick ht.timer 0

## 失血速率：速率型，每秒由各部位撕裂伤重算覆盖（先派生再扣血，同一秒内生效）
execute as @a run function hardtrauma:bleed/derive

## 出血扣血：5 秒间隔结算
scoreboard players add #bleed ht.timer 1
execute if score #bleed ht.timer matches 5.. as @a[scores={ht.bleed=1..}] run function hardtrauma:bleed/damage
execute if score #bleed ht.timer matches 5.. run scoreboard players set #bleed ht.timer 0

## 两条系统后果：每秒刷新伴随效果与上限（数值未变时不会重复写属性）
execute as @a run function hardtrauma:recalc/effect

## 诊断道具冷却递减
execute as @a[scores={ht.diag.cd=1..}] run scoreboard players remove @s ht.diag.cd 1

## 伤口自愈：每 30 秒一次
scoreboard players add #regen ht.timer 1
execute if score #regen ht.timer matches 30.. run function hardtrauma:regen
