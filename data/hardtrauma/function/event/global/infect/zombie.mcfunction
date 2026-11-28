## 僵尸类生物命中玩家：尸群撕咬 —— 全身感染 +4
##
## 不分部位的理由：僵尸咬的是「一口」，菌落跟着血走遍全身；
## 部位那一套（烧伤 ÷10、撕裂 ÷20 的累积）表达的是「这处伤口在烂」，两种不是一回事。
## 命中一次就结算一次，不掷点也不分档 —— 咬得越多感得越深，这就是被尸群围住可怕的地方。
advancement revoke @s only hardtrauma:global/infect/zombie
function hardtrauma:event/global/add {kind:"inf",amt:"#g.inf.zombie",label:"尸群撕咬",stat:"感染"}
