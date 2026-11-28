# 手动上传到 GitHub 的流程

本文说明如何把本地项目目录（例如本数据包）首次发布到 GitHub,以及之后如何做增量更新。

实测环境：Git 2.56.0、GitHub CLI 2.105.0、Windows + PowerShell。

---

## 0. 前置条件

| 项目 | 说明 | 检查命令 |
| --- | --- | --- |
| Git | 版本控制本体 | `git --version` |
| GitHub CLI | 可选，用于一条命令建仓 | `gh --version` |
| GitHub 账号 | 需要有一个账号并登录 | `gh auth status` |
| 凭据助手 | HTTPS 推送时负责登录 | `git config --get credential.helper` |

本机三者均具备：Git 与 GitHub CLI 已安装并写入系统 PATH（**新开**终端可直接调用），凭据助手为 Git Credential Manager（`manager`），账号已登录（`gh auth status` 可确认）。

> 在已经打开、且早于安装动作的终端窗口里，`git` 可能仍报「不是内部或外部命令」。关掉重开即可，不必重装。

---

## 1. 方式一：网页建仓 + 命令行推送（推荐）

最通用,平台无关。

### 1.1 在网页上创建空仓库

打开 <https://github.com/new>，填写：

- **Repository name**：`hardtrauma`
- **Visibility**：Private（或 Public）
- **不要** 勾选 "Add a README file"、".gitignore"、"Choose a license"

之所以强调不勾：网页仓库一旦自带提交，本地首次推送会被拒绝并报 `rejected ... (fetch first)`，必须先 `git pull --rebase` 才能推。空仓库最省事。

### 1.2 打开终端并进入项目目录

```powershell
cd "D:\Minecraft\.minecraft\versions\26.3-Fabric 0.20.1\saves\hardtrauma_datapack\datapacks\hardtrauma"
```

注意目录层级：仓库根目录应当就是 `pack.mcmeta` 所在的那一层，这样别人 `clone` 下来可以直接丢进存档的 `datapacks/`。

### 1.3 初始化仓库并配置提交身份

```powershell
git init -b main
git config user.name  "<你的 GitHub 用户名>"
git config user.email "<你的 GitHub noreply 邮箱>"   # 形如 12345678+<用户名>@users.noreply.github.com
git config core.autocrlf false
```

逐项说明：

- `-b main`：直接以 `main` 作为初始分支，避免默认 `master` 与远程不一致。
- 这里用 `git config`（不加 `--global`）只对当前仓库生效，不会污染其他项目。
- 邮箱使用 GitHub 的 `noreply` 形式 `<数字ID>+<用户名>@users.noreply.github.com`，GitHub 能识别为你本人，但提交记录里不暴露真实邮箱。数字 ID 可由 `gh api user --jq .id` 查到。
- `core.autocrlf false` 对本项目很重要：`.mcfunction` 与 `.json` 被 Windows 自动改成 CRLF 后，游戏解析可能出现意外行为，保持 LF。

### 1.4 准备 `.gitignore`，然后暂存

先确认目录里有 `.gitignore`（排除打包产物与编辑器/系统垃圾），再执行：

```powershell
git add -A
git status --short
```

`git status --short` 这一步不要省。`A` 开头的条目是被暂存的新增文件；如果发现不该提交的内容（临时文件、`.zip`、存档备份），立刻撤回：

```powershell
git rm --cached <文件路径>
```

### 1.5 首次提交

```powershell
git commit -m "chore: initial datapack skeleton"
```

提交信息建议遵循 Conventional Commits 之类的前缀习惯（`feat:` / `fix:` / `chore:` / `docs:`），便于日后回溯。

### 1.6 关联远程仓库并推送

```powershell
git remote add origin https://github.com/Hqn233Ling/hardtrauma.git
git push -u origin main
```

`-u` 的作用是建立本地 `main` 与 `origin/main` 的跟踪关系，之后只敲 `git push` 即可,无需重复写远程和分支名。

### 1.7 首次推送的授权

HTTPS 方式第一次推送会触发 Git Credential Manager 的登录窗口（或自动打开浏览器），登录 GitHub 并授权即可。成功后凭据存入 Windows 凭据管理器，**后续推送不再要求登录**。

如果希望全程在命令行完成，不弹独立窗口，可用设备码流程：

```powershell
gh auth login --hostname github.com --git-protocol https --web
```

终端会给出一次性验证码（形如 `7817-58DB`），并提示打开 <https://github.com/login/device> 粘贴。输入的是设备码，不是账号密码。

---

## 2. 方式二：`gh` 一条命令建仓并推送

前提：已执行过 `gh auth login`。在项目目录内：

```powershell
gh repo create hardtrauma --private --source=. --remote=origin --push `
  --description "面向 Minecraft Java 版的数据包：较真实的医疗系统与损伤管理"
```

这一条同时完成「创建远程仓库 + 添加 `origin` + 推送当前分支」。把 `--private` 改为 `--public` 即为公开仓库。

> PowerShell 里的反引号是续行符；若在 `cmd` 或 bash 下需改为单行书写（bash 用 `\`）。

---

## 3. 方式三：纯网页拖拽上传（本项目不适用）

适合目标机器没装 Git、只需临时上传一次的场景，**不适合长期维护**。

1. 网页新建空仓库（同 1.1）。
2. 仓库页点击 **Add file → Upload files**。
3. 把文件与文件夹拖入，填写提交信息后 **Commit changes**。

两个硬性限制,对本项目是致命的：

- **GitHub 无法保存空文件夹**。`data/hardtrauma/function/` 这类目录如果内部文件为空，网页上传会静默忽略，最终仓库结构残缺。
- **网页无法创建空文件**。"Create new file" 至少需要输入一个字符。

本数据包的三个 `.mcfunction` 当前均为 0 字节，因此纯网页上传会丢失这些文件。**本项目请使用方式一或方式二。**

---

## 4. 日常增量更新

`git init`、`remote`、跟踪关系都已经配置好之后,每次修改完只需三步：

```powershell
cd "D:\Minecraft\.minecraft\versions\26.3-Fabric 0.20.1\saves\hardtrauma_datapack\datapacks\hardtrauma"

git add -A
git commit -m "feat: 添加出血机制"
git push
```

推送前的自检：

```powershell
git status              # 看有哪些改动待提交
git diff --staged       # 看具体改了什么
git log --oneline -5    # 看最近提交历史
```

---

## 5. 凭据管理

| 操作 | 方法 |
| --- | --- |
| 查看登录状态 | `gh auth status` |
| 退出 GitHub CLI 登录 | `gh auth logout` |
| 删除已保存的 HTTPS 凭据 | 控制面板 → 凭据管理器 → Windows 凭据 → 删除 `git:https://github.com` |
| 查看当前仓库的 remote | `git remote -v` |

GitHub CLI 的令牌保存在系统钥匙串/凭据管理器中，不会以明文出现在项目文件里。切勿把 `GITHUB_TOKEN`、`GH_TOKEN` 或个人令牌写进仓库内的任何文件。

---

## 6. 常见问题

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| `rejected — fetch first` | 网页建仓时勾选了 README/LICENSE，远程已存在提交 | `git pull --rebase origin main` 后再 `git push` |
| 提示分支 `master`，但远程是 `main` | 本地初始分支名过旧 | `git branch -m master main` |
| 每次推送都要求登录 | 凭据助手未生效 | 确认 `git config credential.helper` 输出 `manager` |
| `git` / `gh` 提示找不到命令 | 终端会话在安装前就已打开，PATH 未刷新 | 关闭终端重开；或临时执行 `$env:PATH = "C:\Program Files\Git\cmd;C:\Program Files\GitHub CLI;" + $env:PATH` |
| 误提交了不该提交的文件 | 提交前未检查 `git status` | 未推送：`git rm --cached <文件>` 后重新提交；**已推送**的必须改写历史（`git filter-repo`），仅删除文件无法从旧提交中移除 |
| 私有仓库他人无法访问 | 私有仓库默认仅作者可见 | 仓库 Settings → Collaborators → 邀请对方 GitHub 账号 |
| 中文提交信息显示乱码 | 终端编码非 UTF-8 | 执行 `chcp 65001`，或改用英文提交信息 |

---

## 7. 本项目当前状态

| 项目 | 值 |
| --- | --- |
| 仓库地址 | `https://github.com/<owner>/hardtrauma` |
| 可见性 | Private |
| 默认分支 | `main` |
| 提交身份 | 仓库内已配置（`git config user.name` / `user.email`），未写入文档 |
| 换行符策略 | `core.autocrlf = false` |
| 凭据助手 | `manager` |
