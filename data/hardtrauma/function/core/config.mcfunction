## 数值配置 —— 所有「记分板量」的可调数值只有这一处来源
##
## 规则：
##   · 逻辑层（core / event / state / action / view）只引用 `#名字 ht.cfg`，不写裸数字；
##   · 有意保留硬编码的不是记分板量：原版药水效果（effect give 的效果 / 时长 / 等级）、
##     属性修饰器的 amount、/damage 的伤害量、粒子数 n、random value 的骰面（1..100）；
##   · 改完跑 `node tools/check-balance.mjs`：两个方向都验（引用的必须有定义、定义的必须被引用）。
##
## 由 core/load 调用；objective ht.cfg 由 unload 登记清理。

## ── 严重度 / 上限 ──
scoreboard players set #sev.light ht.cfg 8
scoreboard players set #sev.medium ht.cfg 15
scoreboard players set #sev.heavy ht.cfg 25
scoreboard players set #sev.fatal ht.cfg 40
scoreboard players set #cap ht.cfg 100

## ── 连锁（额外施加）──
## 概率是百分数，骰面固定 1..100；#chain.max 是单次事件最多额外施加几次
scoreboard players set #p.chain.light ht.cfg 10
scoreboard players set #p.chain.medium ht.cfg 25
scoreboard players set #p.chain.heavy ht.cfg 50
scoreboard players set #p.chain.fatal ht.cfg 90
scoreboard players set #chain.max ht.cfg 4

## ── 部位权重（合计 #w.total）：疼痛 / 内出血 / 感染的加权和 ──
scoreboard players set #w.hd ht.cfg 20
scoreboard players set #w.ts ht.cfg 30
scoreboard players set #w.al ht.cfg 10
scoreboard players set #w.ar ht.cfg 10
scoreboard players set #w.ll ht.cfg 15
scoreboard players set #w.lr ht.cfg 15
scoreboard players set #w.total ht.cfg 100

## ── 疼痛用的部位权重（#wp.*）──
## 注意：疼痛这一套与上面的 #w.* 不是同一张表 —— 头部在疼痛里是 50（旧实现如此），
## 而 #w.hd 是 20（生命上限/内出血/感染用）。两处都保留原值，不擅自统一。
scoreboard players set #wp.hd ht.cfg 50
scoreboard players set #wp.ts ht.cfg 30
scoreboard players set #wp.al ht.cfg 10
scoreboard players set #wp.ar ht.cfg 10
scoreboard players set #wp.ll ht.cfg 15
scoreboard players set #wp.lr ht.cfg 15

## ── 落点权重：区域内部的累计边界（单位 %，必须递增到 100）──
## 上半身：头 20 / 躯干 40 / 左臂 20 / 右臂 20 → 累计 20 / 60 / 80 / 100
scoreboard players set #cu.u.hd ht.cfg 20
scoreboard players set #cu.u.ts ht.cfg 60
scoreboard players set #cu.u.al ht.cfg 80
scoreboard players set #cu.u.ar ht.cfg 100
## 腿部：左腿 50 / 右腿 50 → 累计 50 / 100
scoreboard players set #cu.l.ll ht.cfg 50
scoreboard players set #cu.l.lr ht.cfg 100
## 全身：头 16 / 躯干 28 / 臂各 10 / 腿各 18 → 累计 16 / 44 / 54 / 64 / 82 / 100
scoreboard players set #cu.f.hd ht.cfg 16
scoreboard players set #cu.f.ts ht.cfg 44
scoreboard players set #cu.f.al ht.cfg 54
scoreboard players set #cu.f.ar ht.cfg 64
scoreboard players set #cu.f.ll ht.cfg 82
scoreboard players set #cu.f.lr ht.cfg 100

## ── 阈值 ──
## 钝器 I / II 级的加权判定线
scoreboard players set #blunt.t1 ht.cfg 30
scoreboard players set #blunt.t2 ht.cfg 70
## 感染加权值的伴随效果线（反胃 + 中毒 / 中毒 II）
scoreboard players set #inf.mild ht.cfg 30
scoreboard players set #inf.severe ht.cfg 70
## 头部钝器失明的每秒掷点概率（I 级 / II 级，%）
scoreboard players set #blind.p1 ht.cfg 5
scoreboard players set #blind.p2 ht.cfg 15

## ── 疼痛 ──
## 疼痛 = 18 单元加权和 ÷ #pain.div（上取整先加 #pain.round）；检定失败率 = 疼痛 ÷ #pain.fail.div
scoreboard players set #pain.div ht.cfg 250
scoreboard players set #pain.round ht.cfg 249
scoreboard players set #pain.fail.div ht.cfg 2

## ── 骨折 / 松脱概率（%）──
scoreboard players set #p.frac.heavy ht.cfg 25
scoreboard players set #p.frac.fatal ht.cfg 50
scoreboard players set #p.loosen ht.cfg 50

## ── 失血 ──
## 部位失血速率 = 撕裂伤 ÷ #bleed.div；扣血档位边界 #bleed.t1..#bleed.t3；每 #bleed.interval 秒结算一次
scoreboard players set #bleed.interval ht.cfg 5
scoreboard players set #bleed.div ht.cfg 5
scoreboard players set #bleed.t1 ht.cfg 3
scoreboard players set #bleed.t2 ht.cfg 7
scoreboard players set #bleed.t3 ht.cfg 12

## ── 进度（内出血 / 感染）──
## 每 #regen.interval 秒结算一次：钝器 ÷ #prog.blunt.div → 内出血；烧伤 ÷ #prog.burn.div 与撕裂 ÷ #prog.lac.div → 感染
scoreboard players set #prog.blunt.div ht.cfg 10
scoreboard players set #prog.burn.div ht.cfg 10
scoreboard players set #prog.lac.div ht.cfg 20
## 自增长：内出血 ×#grow.ibl.mul、感染 ×#grow.inf.mul，再都 ÷ #grow.div
scoreboard players set #grow.ibl.mul ht.cfg 15
scoreboard players set #grow.inf.mul ht.cfg 11
scoreboard players set #grow.div ht.cfg 10
scoreboard players set #grow.interval ht.cfg 5

## ── 恢复 ──
## 每 #regen.interval 秒：六部位三伤型各 −#regen.wound
scoreboard players set #regen.interval ht.cfg 30
scoreboard players set #regen.wound ht.cfg 1
## 包扎 / 夹板的每秒收口量
scoreboard players set #mend.bandage ht.cfg 1
scoreboard players set #mend.splint ht.cfg 1

## ── 生命上限公式 ──
## max = (#max.base − 感染) × (#cap − 内出血) ÷ #max.div
scoreboard players set #max.base ht.cfg 200
scoreboard players set #max.div ht.cfg 1000

## ── 时间 ──
## 每秒多少刻（core/tick 的分频）
scoreboard players set #sec.ticks ht.cfg 20

## ── 道具 ──
scoreboard players set #cd.hemostat ht.cfg 2
scoreboard players set #cd.scissors ht.cfg 2
## 「操作中」守卫：窗口开着时不许再开新窗；超时兜底（手滑按 Esc 又不动）
scoreboard players set #busy.timeout ht.cfg 15
## 位置变动阈值（厘米，位置快照放大 100 倍）：超过它就算「人走开了」
scoreboard players set #busy.move ht.cfg 20
scoreboard players set #busy.move.neg ht.cfg -20
scoreboard players set #cd.diag ht.cfg 2
## 绷带削掉的烧伤值
scoreboard players set #bandage.burn ht.cfg 10
## 剪刀切割引流：撕裂伤 +#cut.lac、内出血 −#cut.ibl
scoreboard players set #cut.lac ht.cfg 60
scoreboard players set #cut.ibl ht.cfg 100

## ── 草药 ──
## 一次削掉六部位的感染
scoreboard players set #herb.inf ht.cfg 10

## ── 药物：吗啡 ──
## 减痛量（成瘾 ≥ #med.morphine.half 时改用 #med.morphine.pain.half）、成瘾增量、缓慢/反胃时长（秒，硬编码在 effect 里）
scoreboard players set #med.morphine.pain ht.cfg 80
scoreboard players set #med.morphine.pain.half ht.cfg 45
scoreboard players set #med.morphine.half ht.cfg 60
scoreboard players set #med.morphine.addict ht.cfg 40

## ── 药物：消毒剂 ──
## 单部位感染降幅、以及刺激性疼痛（写进 ht.pain.relief 的负值）
scoreboard players set #med.anti.inf ht.cfg 20
scoreboard players set #med.anti.pain ht.cfg 15

## ── 药物：血袋 ──
## 一袋血的治疗量（点）。缺口小于它 = 这次输血会溢出 → 补完给反胃
scoreboard players set #med.blood.heal ht.cfg 8

## ── 药物：抗生素 ──
## 六部位感染各降 N；成瘾 +M；用后虚弱 60 秒（时长硬编码在 effect 里）
scoreboard players set #med.abx.inf ht.cfg 40
scoreboard players set #med.abx.addict ht.cfg 5

## ── 药物：疼痛减免的边界与衰减 ──
## relief 上限 100（全减）、下限 -100（全加）；每秒向 0 靠拢 #med.pain.decay
scoreboard players set #med.relief.min ht.cfg -100
scoreboard players set #med.pain.decay ht.cfg 1

## ── 冷却递减步长（每秒 −#cd.step）──
scoreboard players set #cd.step ht.cfg 1

## ── 原版药水联动的每秒退伤量 ──
## 哪些药水退哪种伤是硬编码的（predicate/effect/* + state/effect/*），这里只放量
scoreboard players set #potion.blunt ht.cfg 1
scoreboard players set #potion.burn ht.cfg 1
scoreboard players set #potion.ibl ht.cfg 5
scoreboard players set #potion.lac ht.cfg 2

## ── 骨折愈合：夹板固定时每秒 +#frac.heal ──
scoreboard players set #frac.heal ht.cfg 1

## ── 止血钳 ──
## 任一轴位移超过 #hemo.tol 厘米（厘米整数）即解除全部夹持；#hemo.toln 是它的负值，用于区间比较
## 止血带：生效部位每秒内出血 +1（0 会变成「无代价的止血」，不建议）
scoreboard players set #med.tq.ibl ht.cfg 1

scoreboard players set #hemo.tol ht.cfg 2
scoreboard players set #hemo.toln ht.cfg -2

## ── 成瘾 ──
scoreboard players set #addict.up ht.cfg 2
scoreboard players set #addict.down ht.cfg 1
scoreboard players set #addict.max ht.cfg 100
scoreboard players set #addict.min ht.cfg -100
## 后果线：反胃 / 凋零
scoreboard players set #addict.nausea ht.cfg 41
scoreboard players set #addict.wither ht.cfg 81

## ── 全身性伤型（一次给六个部位加同一值）──
scoreboard players set #g.inf.zombie ht.cfg 4
scoreboard players set #g.inf.venom ht.cfg 3
scoreboard players set #g.ibl.sonic ht.cfg 20
scoreboard players set #g.ibl.melee ht.cfg 8
scoreboard players set #g.ibl.explosion ht.cfg 8

## ── 自言自语 ──
## 每秒掷点概率（%）：常规 / 濒死与戒断 / 好转
scoreboard players set #voice.chance ht.cfg 6
scoreboard players set #voice.chance.urgent ht.cfg 25
scoreboard players set #voice.chance.recover ht.cfg 100
## 两句之间最短间隔（秒）
scoreboard players set #voice.cd ht.cfg 75
## 触发阈值：失血速率 / 内出血或感染 / 疼痛 / 戒断（≤）/ 生命（≤）
scoreboard players set #voice.bleed ht.cfg 6
scoreboard players set #voice.body ht.cfg 40
scoreboard players set #voice.pain ht.cfg 60
scoreboard players set #voice.withdraw ht.cfg -20
scoreboard players set #voice.hp ht.cfg 6
## 「病着」判据：失血 + 内出血 + 感染 的合计 ≥ 这个值
scoreboard players set #voice.sick ht.cfg 12

## ── 逐字显示（actionbar 打字机）──
## 每多少 tick 出一个字：4 = 每秒 5 字（实机确认的节奏），2 = 每秒 10 字
scoreboard players set #tw.speed ht.cfg 4

## ── 听觉反馈：心跳与呼吸 ──
## 档位阈值：失血速率合计（三段）、体内总量（ibl+inf，两段）、疼痛、生命值（两段）、成瘾戒断（≤ 该值为一档）
scoreboard players set #fb.bleed.h1 ht.cfg 1
scoreboard players set #fb.bleed.h2 ht.cfg 8
scoreboard players set #fb.bleed.h3 ht.cfg 14
scoreboard players set #fb.body.h1 ht.cfg 30
scoreboard players set #fb.body.h2 ht.cfg 80
scoreboard players set #fb.pain.h ht.cfg 60
scoreboard players set #fb.hp.h1 ht.cfg 6
scoreboard players set #fb.hp.h2 ht.cfg 3
scoreboard players set #fb.withdraw.h ht.cfg -20
## 心跳周期（tick）：40 = 2 秒、24 = 1.2 秒、16 = 0.8 秒、10 = 0.5 秒、8 = 0.4 秒
scoreboard players set #fb.beat.p1 ht.cfg 40
scoreboard players set #fb.beat.p2 ht.cfg 24
scoreboard players set #fb.beat.p3 ht.cfg 16
scoreboard players set #fb.beat.p4 ht.cfg 10
scoreboard players set #fb.beat.p5 ht.cfg 8
## 呼吸间隔（tick）：60 = 3 秒一次
scoreboard players set #fb.breath.period ht.cfg 60
