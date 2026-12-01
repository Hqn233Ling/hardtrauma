## 右腿 · 绷带：交互适配层 —— 只负责「哪一处、交给谁」
##
## 效果在 state/bandage/effect（纯 @s 操作，可换人），
## 播报与音效在 view/bandage/say。这一层保持薄，将来加「对他人施治」只改这里的目标。

function hardtrauma:state/bandage/effect {part:"lr",name:"右腿"}
function hardtrauma:view/bandage/say {name:"右腿"}
