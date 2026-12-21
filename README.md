# 头顶的数字

单文件互动小说：高二「恋爱观察」题材，约 8 分钟流程，单一结局。

## 玩法

- **头顶数字**：点击角色头顶的数字可触发对应台词，数字随剧情推进依次变为 12 → 21 → 167 → 1314
- **五幕结构**：序章、灭建国事件、摸着石头过河、阴沟里的火箭、手机没锁屏
- **选项影响**：不同选择改变「心动」「傲娇」等数值与数字走向
- **交互形式**：连点 QTE、微信聊天界面、备忘录揭示、结局统计

## 技术栈

原生 HTML / CSS / JavaScript，零依赖；图片以 base64 内联进 HTML。

## 构建

仓库内的 `index.html` 与 `头顶的数字.html` 是构建产物，源文件为 `game.template.html`。重建流程：

1. `game.template.html` 中的 `%%key%%` 为图片占位符
2. `build_game.ps1` 读取模板，将 `assets3/` 中 22 张 jpg 压缩到宽 1000、质量 72，转 base64 后替换占位符
3. 同时输出 `index.html` 与 `头顶的数字.html`

```powershell
# 在仓库根目录执行
.\build_game.ps1
```

依赖 Windows PowerShell 与 .NET `System.Drawing`，无需 Node.js。

## 目录结构

```text
head-numbers-game/
├── game.template.html    # 源模板（含 %%key%% 占位）
├── assets3/              # 22 张 jpg 素材（_packed 产物被 .gitignore 忽略）
├── build_game.ps1        # 打包脚本
├── index.html            # 构建产物（约 2.8 MB）
└── 头顶的数字.html        # 同一份构建产物（别名）
```

## 运行

直接打开 `index.html` 即可游玩。

## 说明

- `index.html` 与 `头顶的数字.html` 的 blob SHA 完全相同，是同一文件的两份拷贝；修改后建议只保留一份，避免仓库里长期存着两份 2.8 MB 的文件。
- 图片内联为 base64，产物无法 diff，改动只能通过重新构建生成。

## 许可

仓库未声明 License。
