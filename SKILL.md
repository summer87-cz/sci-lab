---
name: sci-lab
description: "初高中理科交互课件生成器。把一个知识点/一道题做成单文件 HTML 可交互仿真：参数滑块、时间轴、分层结构、坐标图、自测判分。覆盖数学、物理、化学、生物。零依赖、可离线、支持触屏与教室大屏。Use when 用户要求做互动课件、交互动画、可视化讲解、仿真演示，或要把某个理科知识点/题目做成能在浏览器里动手操作的页面。"
description_zh: "理科交互课件：数理化生，单文件 HTML，参数联动、离线可跑、大屏可点"
description_en: "Interactive science courseware generator: math/physics/chemistry/biology, single-file HTML, parameter-driven, offline, touch-ready"
version: 1.0.0
license: MIT
platforms: [windows, macos, linux]
allowed-tools: Read,Write,Bash
---

# 理科交互课件（sci-lab）

把一个理科知识点变成**学生能动手拖、老师能投屏讲**的单文件网页。不是做 PPT，不是做视频，是做「参数一变、图形立刻跟着变」的仿真。

## 何时使用

**用**：
- 「把 XX 做成能拖动/能点的动画」「做个仿真演示」「交互式讲解页」
- 「这道题讲不明白，做成能看过程的」
- 数学：函数图象、解析几何、立体几何截面、导数切线、概率分布
- 物理：运动学、受力分析、电路、光学、波的干涉、电磁感应
- 化学：分子结构、反应进程、滴定曲线、晶体堆积、平衡移动
- 生物：细胞结构、遗传系谱、光合/呼吸流程、生态系统能量流

**不用**：
- 纯文字讲解、纯记忆卡片 → 直接写文档或用闪卡 skill
- 需要真实实验数据的 → 明确说明这是示意，不冒充实验结果
- 要配音视频 → 转 video 类 skill；本 skill 只做交互页（可在页面里嵌视频）

## 三条铁律

1. **参数驱动，不是动画驱动。**
   写死的一条 `requestAnimationFrame` 播放曲线，学生只能看；滑块控制的状态机，学生能试错。凡是题目里有「若 A 变化，则…」的，一律做成滑块。

2. **单文件、零外部依赖。**
   禁止 CDN、禁止外链字体、禁止外链图片、禁止引入 npm 包。所有图形用 Canvas 2D 或内联 SVG 画。产出必须能双击打开、断网可用、U 盘拷走就能上课。

3. **鼠标和手指同等重要。**
   教室是触控一体机，学生用平板。控件最小点击区 44×44 px，滑块要能用手指拖，不要只写 `mouseover`。

## 四学科皮肤

配色写进 `:root` CSS 变量，同一套外壳换变量即可换学科。

| 学科 | 底色 | 主色 | 网格气质 |
|---|---|---|---|
| 数学 | `#faf8f3` 方格纸 | `#c8933a` 琥珀 + `#2f8f7f` 青绿 | 细方格，衬线字体（Cambria Math） |
| 物理 | `#eef2f7` 蓝图 | `#d4622a` 橙红 + `#2b4a6f` 深蓝 | 点阵或细密直线，无衬线 |
| 化学 | `#fbf9f4` 实验台 | `#2f8f7f` 青绿 + `#8a6fb0` 紫 | 无网格，留白多，圆角容器 |
| 生物 | `#f4f7f2` 标本册 | `#3e7a4e` 墨绿 + `#b07d3a` 土黄 | 极淡网格，标注线用引线形式 |

文字色统一 `#1f2430`，次要文字 `#5b6270`。**不要用纯黑纯白**，投影仪上刺眼。

## 五种交互模式（先选模式，再写代码）

| 模式 | 触发条件 | 实现要点 |
|---|---|---|
| **参数联动** | 有可调参数（A、ω、φ、m、v、浓度…） | 滑块 `<input type=range>` + `input` 事件实时重绘，配「当前值」数值显示 |
| **时间演化** | 有先后过程（运动、反应、分裂） | 播放/暂停/单步 + 进度条；`requestAnimationFrame` 里用时间戳算状态，不用帧计数 |
| **结构分层** | 有组成/剖面（细胞、晶体、装置） | 内联 SVG 分层 `<g>`，点击某层高亮 + 右侧说明；层可单独显隐 |
| **数据探查** | 有曲线/图表（滴定、分布、频谱） | Canvas 画曲线 + 竖线游标，游标位置同步显示坐标值 |
| **自测判分** | 需要练习巩固 | 选择题/判断题，选完立即对绿错红，附一句「错在哪」的提示 |

复杂知识点可组合：主体用「参数联动」，右侧挂「自测判分」。

## 工程规范（写代码前先读）

```
canvas 高 DPI：
  const dpr = window.devicePixelRatio || 1;
  cv.width = w*dpr; cv.height = h*dpr;
  ctx.setTransform(dpr,0,0,dpr,0,0);

防重绘死循环：
  ResizeObserver 回调里先比较尺寸，相同就 return，再设 canvas 尺寸。

自适应布局：
  .stage { height: min(58vh, 560px); min-height: 320px; }
  断点 760px（手机竖排控件）、420px（统计卡单列）。

滑块：
  监听 'input' 不是 'change'（change 要松手才触发，拖的时候没反馈）。
  步长用能取到整齐值的数（0.1 / 0.5 / π/12），否则刻度标签会出现 ≈2.86π 这种脏值。

存档：
  localStorage 一律包 try/catch —— file:// 协议和 iframe 里可能被禁。

音效（可选）：
  Web Audio OscillatorNode 实时合成，不引入音频文件。
  speechSynthesis 做朗读要 try/catch 静默降级。
```

## π 与特殊值的显示

理科课件最容易翻车的地方是数值排版。

- 弧度值优先渲染成 `nπ/m`：`piStr(v)` 先试 `v/π` 是否为整数，再试分母 2…12 的有理数
- 无法化简约值时加 `≈` 前缀，**不要**直接输出 `2.86π` 装作精确
- 数学符号用 Unicode：`π ω φ θ Δ √ ≥ ≤ ≠ ≈ ∵ ∴`，不要用图片
- 下标用 `<sub>`，上标用 `<sup>`，不要用 `_` 和 `^`

## 输出约定

```
<输出目录>/<学科>-<知识点>-<YYYYMMDD>/index.html
```

- 主文件固定叫 `index.html`，整个目录拷走即可用
- 可选附带 `README.txt`（一句话说明怎么用、适配什么设备）
- 不生成教案、不生成习题册、不做学情分析——那些是别的 skill 的事

## 验收（必须做，不能只看代码）

1. **实跑截图**：用 Chrome headless 渲染，至少两个状态（默认参数 + 参数改到极端值）
   ```bash
   "/c/Program Files/Google/Chrome/Application/chrome.exe" --headless=new --disable-gpu \
     --hide-scrollbars --virtual-time-budget=3000 --window-size=1280,900 \
     --screenshot="%TEMP%/shot.png" "file:///<路径>"
   ```
   ⚠️ 截图输出必须是**英文绝对路径**；中文路径或 `/tmp` 会静默失败。
2. **数值自查**：把页面上的统计值手算一遍核对（周期、相位、极值、浓度…）。算错比做丑严重得多。
3. **极端参数**：滑块拉到两端，确认不溢出、不除零、不出现 `NaN`。
4. **手机视口**：`--window-size=390,844` 再截一张，确认控件不重叠。

## 常见翻车点

| 现象 | 原因 | 处理 |
|---|---|---|
| 两条曲线重合时看不见底层那条 | 上层描边覆盖 | 底层加粗（3.6px）用灰虚线，上层细一点（2.6px） |
| x 轴刻度被曲线压住 | 标签画在轴旁 | 标签下移或用白色描边 `strokeText` |
| 滑块拖不动 | 监听 `change` | 改 `input` |
| 手机上控件挤成一坨 | 没设断点 | 760px 以下改单列，label 加 `min-width` |
| 数值显示 `NaN` | 参数到 0 时除零 | 分母加 `Math.max(1e-6, x)` |
| 打开是白屏 | 用了 CDN 而教室断网 | 全内联，禁用外部引用 |

## 参考实现

`examples/math-sine.html` —— 正弦型函数 y = A sin(ωx + φ) 图象变换。
`examples/physics-projectile.html` —— 平抛运动，双方向独立性 + 速度矢量分解。

两个都已验收，可作为骨架和风格基准直接改写：含高 DPI canvas、参数联动、关键点标注、统计卡、教学预设、响应式断点。

新做课件时：**先复制其中一个，改数学逻辑和配色，不要从零写 HTML**。
配色查 `assets/palette.md`（数学方格纸 / 物理蓝图 / 化学实验台 / 生物标本册）。

## 部署与共享

本 skill 以**一个源目录 + 多个目录联接**的方式挂到各智能体，避免多份副本互相不同步。

```
源目录（唯一真源）
  <你的 skill 源目录>，例如 ~/skills/sci-lab

目录联接（junction，改源目录即全端生效）
  %USERPROFILE%\.workbuddy\skills\sci-lab     WorkBuddy
  %USERPROFILE%\.claude\skills\sci-lab        Claude Code
  %USERPROFILE%\.codex\skills\sci-lab         Codex
  %USERPROFILE%\AppData\Local\hermes\skills\sci-lab   Hermes
```

新增一个智能体时的挂载命令（Windows）：

```powershell
New-Item -ItemType Junction -Path "$env:USERPROFILE\.<agent>\skills\sci-lab" `
  -Target "$env:USERPROFILE\skills\sci-lab"
```

⚠️ 不要在联接目录里直接改文件再另存——它指向源目录，任何写入都会同时影响所有端（这是预期行为，但误删也会全端消失）。备份源目录即可。

⚠️ 删联接用 `Remove-Item <联接路径>`（只删链接，不动源）。**不要**用递归删除命令，某些工具会穿透联接把源目录也清空。

豆包专业版支持「安装自己的专属技能」，SKILL.md 格式可直接复用；导入路径与权限范围以豆包实际界面为准，首次接入需实测确认。

