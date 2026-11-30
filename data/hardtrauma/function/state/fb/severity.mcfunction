## 听觉反馈 · 严重度（每玩家每秒一次，由 core/second 调用）
##
## 只读现有分数，当场合成一个 0–5 的档位，决定这一秒的心跳周期与是否呼吸。
## **不写任何持久健康读数**：档位只活在这个函数里（#fb.* 都在 ht.const 上），
## 唯一落盘的是 ht.fb.period（每名玩家的心跳周期，属于节流参数，不是指标）。
##
## 输入：Σ 失血速率、Σ(内出血+感染)、疼痛、当前生命值、成瘾戒断。
## 输出：ht.fb.period + 两个临时标签 ht.fb.pulse / ht.fb.breathe。
##
## 总开关关闭时不发声，并摘掉两个标签。

## 总开关：静音（先摘标签再退出）
execute unless entity @s[tag=hqn.active] run tag @s remove ht.fb.pulse
execute unless entity @s[tag=hqn.active] run tag @s remove ht.fb.breathe
execute unless entity @s[tag=hqn.active] run scoreboard players set @s ht.fb.period 0
execute unless entity @s[tag=hqn.active] run return fail

## ---- 1. 六个部位的失血速率合计 ----
scoreboard players set #fb.bleed ht.const 0
scoreboard players operation #fb.bleed ht.const += @s ht.hd.bleed
scoreboard players operation #fb.bleed ht.const += @s ht.ts.bleed
scoreboard players operation #fb.bleed ht.const += @s ht.al.bleed
scoreboard players operation #fb.bleed ht.const += @s ht.ar.bleed
scoreboard players operation #fb.bleed ht.const += @s ht.ll.bleed
scoreboard players operation #fb.bleed ht.const += @s ht.lr.bleed

## ---- 2. 体内总量：六部位内出血 + 六部位感染 ----
scoreboard players set #fb.body ht.const 0
scoreboard players operation #fb.body ht.const += @s ht.hd.ibl
scoreboard players operation #fb.body ht.const += @s ht.ts.ibl
scoreboard players operation #fb.body ht.const += @s ht.al.ibl
scoreboard players operation #fb.body ht.const += @s ht.ar.ibl
scoreboard players operation #fb.body ht.const += @s ht.ll.ibl
scoreboard players operation #fb.body ht.const += @s ht.lr.ibl
scoreboard players operation #fb.body ht.const += @s ht.hd.inf
scoreboard players operation #fb.body ht.const += @s ht.ts.inf
scoreboard players operation #fb.body ht.const += @s ht.al.inf
scoreboard players operation #fb.body ht.const += @s ht.ar.inf
scoreboard players operation #fb.body ht.const += @s ht.ll.inf
scoreboard players operation #fb.body ht.const += @s ht.lr.inf

## ---- 3. 档位：0–5（失血权重最高，因为它是当场在死的原因）----
scoreboard players set #fb.sev ht.const 0
execute if score #fb.bleed ht.const >= #fb.bleed.h1 ht.cfg run scoreboard players add #fb.sev ht.const 1
execute if score #fb.bleed ht.const >= #fb.bleed.h2 ht.cfg run scoreboard players add #fb.sev ht.const 1
execute if score #fb.bleed ht.const >= #fb.bleed.h3 ht.cfg run scoreboard players add #fb.sev ht.const 1
execute if score #fb.body ht.const >= #fb.body.h1 ht.cfg run scoreboard players add #fb.sev ht.const 1
execute if score #fb.body ht.const >= #fb.body.h2 ht.cfg run scoreboard players add #fb.sev ht.const 1
execute if score @s ht.pain >= #fb.pain.h ht.cfg run scoreboard players add #fb.sev ht.const 1
execute store result score #fb.hp ht.const run data get entity @s Health 1
execute if score #fb.hp ht.const <= #fb.hp.h1 ht.cfg run scoreboard players add #fb.sev ht.const 1
execute if score #fb.hp ht.const <= #fb.hp.h2 ht.cfg run scoreboard players add #fb.sev ht.const 1
## 戒断：addict 的 -100 是「干净」的稳定点，只有落在 (-100, -20] 才算戒断
execute if score @s ht.addict <= #fb.withdraw.h ht.cfg if score @s ht.addict > #addict.min ht.cfg run scoreboard players add #fb.sev ht.const 1

## ---- 4. 档位 → 心跳周期（tick）----
scoreboard players set @s ht.fb.period 0
execute if score #fb.sev ht.const matches 1 run scoreboard players operation @s ht.fb.period = #fb.beat.p1 ht.cfg
execute if score #fb.sev ht.const matches 2 run scoreboard players operation @s ht.fb.period = #fb.beat.p2 ht.cfg
execute if score #fb.sev ht.const matches 3 run scoreboard players operation @s ht.fb.period = #fb.beat.p3 ht.cfg
execute if score #fb.sev ht.const matches 4 run scoreboard players operation @s ht.fb.period = #fb.beat.p4 ht.cfg
execute if score #fb.sev ht.const matches 5.. run scoreboard players operation @s ht.fb.period = #fb.beat.p5 ht.cfg

## ---- 5. 打标签：有周期 = 有心跳；档位 ≥3 才呼吸 ----
execute if score @s ht.fb.period matches 1.. run tag @s add ht.fb.pulse
execute if score @s ht.fb.period matches ..0 run tag @s remove ht.fb.pulse
execute if score #fb.sev ht.const matches 3.. run tag @s add ht.fb.breathe
execute if score #fb.sev ht.const matches ..2 run tag @s remove ht.fb.breathe
