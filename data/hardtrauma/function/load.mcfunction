## HardTrauma · P1 加载
## 血量上限不再由单一组织完整度决定，而是由两条系统后果派生：
## 内出血按比例压低上限，感染按绝对值压低上限
## max_health = 20 × (100 − 加权内出血) / 100 − 加权感染 / 10，下限 1

## ── 失血 ──
## 失血速率 0-20，每秒按档扣血（档位见 bleed/damage.mcfunction）
## 速率型：由 bleed/derive 每秒用各部位撕裂伤严重度重算覆盖（lac ÷5），可被 ht.stop.<部位> 压制
## 只有撕裂伤参与；钝器与烧伤走内出血/感染两条进度，不产生失血
scoreboard objectives add ht.bleed dummy

## ── 伤型严重度：6 部位 × 3 伤型 = 18 ──
## 部位键位：hd 头 / ts 躯干 / al 左臂 / ar 右臂 / ll 左腿 / lr 右腿
## 伤型键位：blunt 钝器 / lac 撕裂 / burn 烧伤
## 每个组合只记一个严重度（0 无伤，100 完全毁损），三种伤型互不覆盖
## 钝器伤驱动内出血累加，撕裂与烧伤驱动感染累加
scoreboard objectives add ht.hd.blunt dummy
scoreboard objectives add ht.hd.lac dummy
scoreboard objectives add ht.hd.burn dummy
scoreboard objectives add ht.ts.blunt dummy
scoreboard objectives add ht.ts.lac dummy
scoreboard objectives add ht.ts.burn dummy
scoreboard objectives add ht.al.blunt dummy
scoreboard objectives add ht.al.lac dummy
scoreboard objectives add ht.al.burn dummy
scoreboard objectives add ht.ar.blunt dummy
scoreboard objectives add ht.ar.lac dummy
scoreboard objectives add ht.ar.burn dummy
scoreboard objectives add ht.ll.blunt dummy
scoreboard objectives add ht.ll.lac dummy
scoreboard objectives add ht.ll.burn dummy
scoreboard objectives add ht.lr.blunt dummy
scoreboard objectives add ht.lr.lac dummy
scoreboard objectives add ht.lr.burn dummy

## ── 部位速率与进度：6 部位 × 3 = 18 ──
## bleed 失血速率 0-20：速率型，每次结算由该部位撕裂伤重算覆盖，不累积、不记历史
## ibl   内出血进度 0-100：进度型，只增不减（除非自行吸收），按比例压低上限
## inf   感染进度 0-100：进度型，只增不减（除非抗生素），按绝对值压低上限
scoreboard objectives add ht.hd.bleed dummy
scoreboard objectives add ht.hd.ibl dummy
scoreboard objectives add ht.hd.inf dummy
scoreboard objectives add ht.ts.bleed dummy
scoreboard objectives add ht.ts.ibl dummy
scoreboard objectives add ht.ts.inf dummy
scoreboard objectives add ht.al.bleed dummy
scoreboard objectives add ht.al.ibl dummy
scoreboard objectives add ht.al.inf dummy
scoreboard objectives add ht.ar.bleed dummy
scoreboard objectives add ht.ar.ibl dummy
scoreboard objectives add ht.ar.inf dummy
scoreboard objectives add ht.ll.bleed dummy
scoreboard objectives add ht.ll.ibl dummy
scoreboard objectives add ht.ll.inf dummy
scoreboard objectives add ht.lr.bleed dummy
scoreboard objectives add ht.lr.ibl dummy
scoreboard objectives add ht.lr.inf dummy

## ── 血量上限派生 ──
## 上限本身由属性修饰器实现（hardtrauma:ibl 总乘型 / hardtrauma:inf 加型）
## 这三个只是比对与展示用的缓存，不参与真实计算
## 最近一次生效的加权内出血 / 加权感染，用于判断是否需要重挂修饰器
scoreboard objectives add ht.cache.ibl dummy
scoreboard objectives add ht.cache.inf dummy
## 上限的整数展示值（HP），仅供诊断书播报
scoreboard objectives add ht.max.cache dummy

## ── 受伤连锁 ──
## 一次受伤事件（1 秒窗口）内已经额外施加过几次；second 每秒清零
scoreboard objectives add ht.chain dummy

## ── 计时 ──
## 全局计时器：假玩家 #tick 计刻（满 20 触发 second），#regen 计秒（满 30 触发 regen）
scoreboard objectives add ht.timer dummy

## ── 玩家生命周期 ──
## 初始化标记，1 = 已初始化（首次进入时由 player/init 写入）
scoreboard objectives add ht.init dummy
## 原版死亡计数，只读统计，由游戏自增
scoreboard objectives add ht.deaths deathCount

## ── 假玩家容器 ──
## 所有固定假玩家都住在这里：#p/#q/#sum 汇总临时值（疼痛重算也用 #p/#q/#sum）、#max 重算临时值、#roll 致伤部位掷点、#pain.need/#pain.roll 疼痛检定
## 常量 #100 #c2 #c5 #c10 #c20 #c200 #c249 #c250 #c1000 #w20 #w30 #w10 #w15
## 临时存量不单独建 objective（计分板运算的右操作数必须是分数，常量也只能这样存）
scoreboard objectives add ht.const dummy
## 诊断手册冷却剩余秒数，每秒由 second 递减
scoreboard objectives add ht.diag.cd dummy

## ── 成瘾值 ──
## ht.addict：-100（干净）~ 100（重度依赖），每秒由 addict/tick 结算
## 没有分数时会一条分支都不匹配，所以下面顺手给在线玩家建出 0 分
scoreboard objectives add ht.addict dummy
scoreboard players add @a ht.addict 0

## ── 疼痛值 ──
## ht.pain：0-100，由 18 个伤情单元加权求和派生（pain/recalc，每秒覆写，不是累积量）
## 越高越容易让需要动手的操作失手（pain/check），目前用于手术剪刀
## 没有分数时会一条分支都不匹配，所以下面顺手给在线玩家建出 0 分
scoreboard objectives add ht.pain dummy
scoreboard players add @a ht.pain 0

## ── 绷带部位选择 ──
## ht.bandage.pick 是 trigger 型：dialog 按钮执行 /trigger（权限 0），普通玩家也能点
## 值 1-6 对应 头/躯干/左臂/右臂/左腿/右腿，tick 发现非零后交给 item/bandage/apply 结算
## 名字带物品前缀：将来再加"选部位"类物品时各用各的 objective，不会和绷带互相串台
scoreboard objectives add ht.bandage.pick trigger

## ── 骨折与夹板 ──
## ht.<部位>.frac：该部位骨折愈合的已计时秒数（0-120），只有「骨折 + 夹板」同时成立时才走表
## ht.splint.pick：夹板弹窗的部位选择，trigger 型，和绷带/剪刀各用各的
scoreboard objectives add ht.ll.frac dummy
scoreboard objectives add ht.lr.frac dummy
scoreboard objectives add ht.al.frac dummy
scoreboard objectives add ht.ar.frac dummy
scoreboard objectives add ht.splint.pick trigger

## ── 手术剪刀：部位选择与右键冷却 ──
## ht.scissors.pick 拆包扎窗口、ht.scissors.cut 下蹲切割窗口：两套 trigger 各用各的
## ht.scissors.cd 只挡「一直按着右键」：using_item 在 using 期间每刻都触发，不挡会每刻重开窗口
scoreboard objectives add ht.scissors.pick trigger
scoreboard objectives add ht.scissors.cut trigger
scoreboard objectives add ht.scissors.cd dummy

## ── 止血钳：部位选择、右键冷却、夹持锚点 ──
## ht.hemostat.pick 是 trigger 型（和绷带/剪刀各用各的），ht.hemostat.cd 挡「一直按着右键」
## ht.pos.x/y/z 记夹持瞬间的位置（厘米 = 坐标 ×100），每刻与当前位置比对，一动就解除全部夹持
scoreboard objectives add ht.hemostat.pick trigger
scoreboard objectives add ht.hemostat.cd dummy
scoreboard objectives add ht.pos.x dummy
scoreboard objectives add ht.pos.y dummy
scoreboard objectives add ht.pos.z dummy

scoreboard players set #tick ht.timer 0
scoreboard players set #regen ht.timer 0
scoreboard players set #grow ht.timer 0

## 部位权重（合计 100）与换算常量
scoreboard players set #100 ht.const 100
scoreboard players set #w20 ht.const 20
scoreboard players set #w30 ht.const 30
scoreboard players set #w10 ht.const 10
scoreboard players set #w15 ht.const 15
scoreboard players set #w50 ht.const 50
## 累积速率：钝器/10、烧伤/10、撕裂/20
scoreboard players set #c10 ht.const 10
scoreboard players set #c20 ht.const 20
## 自增长换算：内出血 ×1.5 用 ×15 ÷ 10，感染 ×1.1 用 ×11 ÷ 10（见 progress/grow）
scoreboard players set #c15 ht.const 15
scoreboard players set #c11 ht.const 11
## 失血派生：该部位撕裂伤 ÷5 即失血速率（lac 100 → bleed 20）
scoreboard players set #c5 ht.const 5
## 上限展示值换算：基数 200，除数 1000（即 max = (200 − 感染) × (100 − 内出血) / 1000）
scoreboard players set #c200 ht.const 200
scoreboard players set #c1000 ht.const 1000
## 疼痛换算：18 单元加权和 ÷ 250（上取整先 +249），检定失败率 = 疼痛 ÷ 2
scoreboard players set #c250 ht.const 250
scoreboard players set #c249 ht.const 249
scoreboard players set #c2 ht.const 2

## 清理可能残留的内部标记（例如上次异常中断）
tag @a remove ht.internal
