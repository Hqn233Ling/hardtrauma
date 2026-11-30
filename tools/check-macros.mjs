// mcfunction 宏行规则检查
//
// 1.21 的宏规则只有两条，但违反任何一条都是「整函数加载失败」，而且报错信息很绕：
//   ① 以 `$` 开头的行是宏行，**必须**至少含一个 `$(变量)`；
//   ② 含 `$(变量)` 的行**必须**以 `$` 开头。
// 表注：`$` 行里的 `$(...)` 没被调用方传参，游戏会静默失败（本脚本查不出来）。
//
// 用法：
//   node tools/check-macros.mjs              # 检查整个 data/ 树
//   node tools/check-macros.mjs --selftest   # 只跑自测
// 退出码 0 = 全部通过，1 = 有问题。

import { readFileSync, readdirSync, statSync } from 'node:fs';
import { join, dirname, relative } from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
const DATA = join(HERE, '..', 'data');
const VAR = /\$\(([^)]*)\)/g;

/**
 * 检查一段 mcfunction 文本，返回问题列表。
 * @param {string} text 文件内容
 * @param {string} label 报告用的文件名
 * @returns {string[]}
 */
export function lintMacros(text, label = '<mem>') {
  const problems = [];
  const lines = text.split(/\r?\n/);
  lines.forEach((raw, index) => {
    const line = index === 0 ? raw.replace(/^\uFEFF/, '') : raw;
    const at = `${label}:${index + 1}`;
    if (line.length === 0) return;
    if (line.startsWith('#')) return; // 注释不受宏规则约束
    const startsDollar = line.startsWith('$');
    const vars = [...line.matchAll(VAR)];
    // 先判未闭合：不闭合时正则匹配不到，别再把「无变量」重复报一遍
    const opens = (line.match(/\$\(/g) ?? []).length;
    if (opens !== vars.length) {
      problems.push(`${at} 有未闭合的 $(：${trim(line)}`);
      return;
    }
    if (startsDollar) {
      if (vars.length === 0) {
        problems.push(`${at} 以 $ 开头的宏行里没有 $(变量)：${trim(line)}`);
      }
      for (const m of vars) {
        if (m[1].trim() === '') {
          problems.push(`${at} 空的宏变量 $()：${trim(line)}`);
        }
      }
    } else if (vars.length > 0) {
      problems.push(`${at} 含 $(变量) 但不是以 $ 开头：${trim(line)}`);
    }

  });
  return problems;
}

const trim = (s) => (s.length <= 90 ? s : `${s.slice(0, 90)}…`);

function walk(dir, out = []) {
  for (const name of readdirSync(dir)) {
    const p = join(dir, name);
    if (statSync(p).isDirectory()) walk(p, out);
    else if (name.endsWith('.mcfunction')) out.push(p);
  }
  return out;
}

function selftest() {
  const cases = [
    { name: '合法宏行', text: '$give @s $(item) 1', expect: 0 },
    { name: '宏行无变量', text: '$say hello', expect: 1 },
    { name: '有变量无 $', text: 'give @s $(item) 1', expect: 1 },
    { name: '注释里的 $ 不算', text: '## $say hi 与 $(x)', expect: 0 },
    { name: '普通命令无 $', text: 'say hello', expect: 0 },
    { name: '空宏变量', text: '$say $()', expect: 1 },
    { name: '两个变量正常', text: '$say $(a) $(b)', expect: 0 },
    { name: '未闭合', text: '$say $(a', expect: 1 },
    { name: '多行混合', text: 'say a\n$say $(x)\nsay $(y)', expect: 1 },
    { name: '带 BOM 的文件开头', text: '\uFEFF$say $(x)', expect: 0 },
  ];
  let bad = 0;
  for (const c of cases) {
    const got = lintMacros(c.text, c.name).length;
    const ok = got === c.expect;
    if (!ok) bad++;
    console.log(`${ok ? 'OK  ' : 'FAIL'}  ${c.name}：期望 ${c.expect} 个问题，实际 ${got}`);
  }
  console.log(`\n自测 ${cases.length} 例，失败 ${bad}`);
  return bad;
}

if (process.argv.includes('--selftest')) {
  process.exit(selftest() === 0 ? 0 : 1);
}

const files = walk(DATA);
let problems = 0;
let macroLines = 0;
for (const file of files) {
  const text = readFileSync(file, 'utf8');
  macroLines += text.split(/\r?\n/).filter((l) => l.startsWith('$')).length;
  const label = relative(join(HERE, '..'), file).replaceAll('\\', '/');
  const found = lintMacros(text, label);
  for (const p of found) console.log(`  ! ${p}`);
  problems += found.length;
}
console.log(`扫描 mcfunction ${files.length} 个，宏行 ${macroLines} 条，问题 ${problems} 个`);
process.exit(problems === 0 ? 0 : 1);
