## 每 30 秒：伤口自愈 + 两条进度演变 + 后果重算

scoreboard players set #regen ht.timer 0

execute as @a[tag=hqn.active] run function hardtrauma:state/progress/tick

execute as @a[tag=hqn.active] run function hardtrauma:state/regen/wounds

execute as @a[tag=hqn.active] run function hardtrauma:core/recalc/effect
