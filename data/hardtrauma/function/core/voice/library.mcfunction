## 台词库（唯一编辑点）
##
## 每个分组是一个字符串列表；改台词只改这里，一句一行，加一句直接加一行。
## 长度是运行时用 `data get` 读出来的，所以**改完不需要同步任何数字**。
##
## 分组含义：
##   bleed    失血（撕裂伤在流）
##   blood    内出血（钝器/爆炸造成，压生命上限）
##   inf      感染
##   pain     疼痛（钝器/撕裂/烧伤的综合读数）
##   withdraw 戒断（成瘾为负）
##   dying    濒死（生命很低）
##   recover  好转（从病着回到干净的那一秒）
##
## 语气约定：第一人称内心、短句、少用感叹号；不要出现数值与游戏术语。

data modify storage hardtrauma:voice lib.bleed set value ["……脚下有点飘。", "手怎么这么凉。", "血还在走……", "眼前发灰。", "得先按住它。"]

data modify storage hardtrauma:voice lib.blood set value ["喘不上气……", "里面像有什么在压着。", "肋下那块儿发闷。", "别让我跑……", "深吸一口气，疼。"]

data modify storage hardtrauma:voice lib.inf set value ["伤口在烧。", "牙关一直在抖。", "嗓子干得厉害。", "这颜色不对……", "浑身发烫，又发冷。"]

data modify storage hardtrauma:voice lib.pain set value ["握不住东西了。", "别碰那儿。", "疼得眼前发白。", "……缓一下。", "咬着牙也得动。"]

data modify storage hardtrauma:voice lib.withdraw set value ["手抖得厉害。", "……得再来一针。", "心里发慌。", "不是疼，是空。", "别管我，让我缓会儿。"]

data modify storage hardtrauma:voice lib.dying set value ["听得见自己的心跳。", "……是不是快到点了。", "眼前黑了一半。", "别管别的了，先按住。", "冷。"]

data modify storage hardtrauma:voice lib.recover set value ["总算不那么腥了。", "能喘匀了。", "血止住了……", "手稳一点了。", "还行，还站得住。"]
