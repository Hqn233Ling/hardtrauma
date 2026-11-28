## 监守者声波攻击：声波贯穿 —— 全身内出血 +20
##
## 声波不带伤口却能把人打穿，所以它给的是内出血而不是钝器/撕裂：
## 六处一起 +20，也就是加权内出血 +20 —— 生命上限当秒就掉两成，之后还会按 ×1.5 每 5 秒自增长，
## 不切开引流会在半分钟内顶到 100。这是全包最重的一条触发。
advancement revoke @s only hardtrauma:global/ibl/warden_sonic
function hardtrauma:event/global/add {kind:"ibl",amt:"#g.ibl.sonic",label:"声波贯穿",stat:"内出血"}
