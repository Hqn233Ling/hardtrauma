## 每秒结算

scoreboard players set #tick ht.timer 0

## 失血速率：速率型，每秒由各部位撕裂伤重算覆盖（先派生再扣血，同一秒内生效）
execute as @a[tag=hqn.active] run function hardtrauma:state/bleed/derive

## 出血扣血：5 秒间隔结算
scoreboard players add #bleed ht.timer 1
execute if score #bleed ht.timer >= #bleed.interval ht.cfg as @a[tag=hqn.active,scores={ht.bleed=1..}] run function hardtrauma:state/bleed/damage
execute if score #bleed ht.timer >= #bleed.interval ht.cfg run scoreboard players set #bleed ht.timer 0

## 内出血 / 感染自增长：每 5 秒一次，> 0 的分数 ×1.5 / ×1.1（先结算，下面重算读到的是新数值）
scoreboard players add #grow ht.timer 1
execute if score #grow ht.timer >= #grow.interval ht.cfg as @a[tag=hqn.active] run function hardtrauma:state/progress/grow
execute if score #grow ht.timer >= #grow.interval ht.cfg run scoreboard players set #grow ht.timer 0

## 止血带：生效部位每秒内出血 +1（放在 grow 之后，避免被 ×1.5 复利放大）
execute as @a[tag=hqn.active] run function hardtrauma:state/tq/grow

## 骨折愈合计时：只有「骨折 + 夹板固定」同时成立的部位才会走表（先结算，下面重算才读到最新标签）
function hardtrauma:state/frac/heal

## 夹板固定中的肢体继续退钝器伤：每秒 −1（同样先结算，重算读到的是新数值）
execute as @a[tag=hqn.active] run function hardtrauma:state/splint/mend

## 绷带收口：包扎中的部位每秒撕裂伤 −1（伤口归零的同一秒撤掉止血标记）
execute as @a[tag=hqn.active] run function hardtrauma:state/bandage/mend

## 原版药水联动：生命恢复退内出血与撕裂，抗性提升退钝器，抗火退烧伤
execute as @a[tag=hqn.active] run function hardtrauma:state/effect/mend

## 疼痛值：每秒由 18 个伤情单元重算覆盖（放在各条退化之后，读到的是这一秒结算完的伤情）
execute as @a[tag=hqn.active] run function hardtrauma:state/pain/recalc

## 药物带来的疼痛减免：每秒向 0 靠拢 #med.pain.decay（正负方向都收）
execute as @a[tag=hqn.active,scores={ht.pain.relief=1..}] run scoreboard players operation @s ht.pain.relief -= #med.pain.decay ht.cfg
execute as @a[tag=hqn.active,scores={ht.pain.relief=..-1}] run scoreboard players operation @s ht.pain.relief += #med.pain.decay ht.cfg

## 成瘾值：每秒 >0 则 +2、<=0 则 -1，并结算抖视角与反胃 / 凋零
execute as @a[tag=hqn.active] run function hardtrauma:state/addict/tick

## 两条系统后果：每秒刷新伴随效果与上限（数值未变时不会重复写属性）
execute as @a[tag=hqn.active] run function hardtrauma:core/recalc/effect

## 受伤连锁深度：每 1 秒窗口清零，所以「额外施加」最多叠 4 次
execute as @a[tag=hqn.active] run scoreboard players set @s ht.chain 0

## 总开关：没带 hqn.active 的玩家摘掉全部属性修饰器（关掉只跑一次，缓存 −1 作标记）
execute as @a[tag=!hqn.active,tag=!hqn.stop] run function hardtrauma:core/player/off

## 自言自语冷却递减
execute as @a[scores={ht.cd.voice=1..}] run scoreboard players operation @s ht.cd.voice -= #cd.step ht.cfg

## 诊断道具冷却递减
execute as @a[scores={ht.diag.cd=1..}] run scoreboard players operation @s ht.diag.cd -= #cd.step ht.cfg

## 止血钳右键冷却递减
execute as @a[scores={ht.hemostat.cd=1..}] run scoreboard players operation @s ht.hemostat.cd -= #cd.step ht.cfg

## 操作中守卫超时（手滑按 Esc 又站着不动时兜底）
execute as @a[tag=ht.busy,scores={ht.busy.t=1..}] run scoreboard players operation @s ht.busy.t -= #cd.step ht.cfg
execute as @a[tag=ht.busy,scores={ht.busy.t=..0}] run function hardtrauma:state/busy/clear

## 手术剪刀右键冷却递减
execute as @a[scores={ht.scissors.cd=1..}] run scoreboard players operation @s ht.scissors.cd -= #cd.step ht.cfg

## 自言自语：按状态挑一句，掷点命中才说（打字机负责显示）
execute as @a run function hardtrauma:state/voice/tick

## 听觉反馈：把这一秒的伤情合成档位，决定心跳周期与呼吸（不写持久读数）
execute as @a run function hardtrauma:state/fb/severity

## 自然生成：流浪商人出现时替换成随军药剂师（附近 64 格无药剂师才换）
function hardtrauma:core/villager/trader_watch

## 伤口自愈：每 30 秒一次
scoreboard players add #regen ht.timer 1
execute if score #regen ht.timer >= #regen.interval ht.cfg run function hardtrauma:core/regen
