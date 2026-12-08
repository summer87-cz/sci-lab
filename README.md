# sci-lab · 理科交互课件生成器

把一个知识点、一道题，做成**学生能动手拖、老师能投屏讲**的单文件网页。

不是 PPT，不是视频，是「参数一变、图形立刻跟着变」的仿真。

## 和普通课件有什么不同

**参数驱动，不是动画驱动。**
写死的一条 `requestAnimationFrame` 播放曲线，学生只能看；滑块控制的状态机，学生能试错。凡是题目里有「若 A 变化，则…」的，一律做成滑块。

**单文件、零外部依赖。**
禁止 CDN、禁止外链字体、禁止外链图片。所有图形用 Canvas 2D 或内联 SVG 画。产出双击就能打开，断网可用，U 盘拷走就能上课。

**鼠标和手指同等重要。**
教室是触控一体机，学生用平板。控件最小点击区 44×44 px，滑块要能用手指拖。

## 覆盖范围

| 学科 | 典型内容 |
|---|---|
| 数学 | 函数图象、解析几何、立体几何截面、导数切线、概率分布 |
| 物理 | 运动学、受力分析、电路、光学、波的干涉、电磁感应 |
| 化学 | 分子结构、反应进程、滴定曲线、晶体堆积、平衡移动 |
| 生物 | 细胞结构、遗传系谱、光合/呼吸流程、生态系统能量流 |

## 三种交互模式

1. **参数滑块** —— 拖 A、ω、φ 看图象怎么变
2. **分层结构** —— 点击展开，逐层深入
3. **自测判分** —— 学生作答，页面即时反馈

## 安装

把本仓库放到你的 Agent Skills 目录即可：

```bash
git clone https://github.com/summer87-cz/sci-lab.git ~/skills/sci-lab
```

支持任意能读取 `SKILL.md` 的 Agent 框架（WorkBuddy、Claude Code、Codex、Cursor 等）。

## 用法

装好后直接说：

> 把「函数 y = A sin(ωx + φ) 图象变换」做成能拖滑块的交互页面

Agent 会按 SKILL.md 的流程生成 `index.html`。

## 示例

| 文件 | 内容 |
|---|---|
| `examples/math-sine.html` | 正弦型函数图象变换，三滑块联动 + 五点法 + 统计卡 |
| `examples/physics-projectile.html` | 平抛运动，双方向独立性 + 速度矢量分解 |

两个都已验收通过，可直接作为骨架改写。**新做课件时先复制其中一个，改数学逻辑和配色，不要从零写 HTML。**

## 验收

`scripts/verify.sh` 提供双视口验收：

```bash
bash scripts/verify.sh examples/math-sine.html
```

含窄屏越界数值断言（iframe 真 390 视口），比肉眼看图可靠。

## 踩过的坑

- **Chrome headless 最小视口约 504px**：`--window-size=390,844` 实际布局按 504 走，截图裁成 390 会误判横向溢出。用 iframe 探针在真 390 视口量 `scrollWidth` 才是正解。
- **canvas 回写 `style.width` 会撑宽父容器并自锁**，窄屏越改越宽。只设 `cv.width/height`，显示尺寸交给 CSS `width:100%`。

---

## 维护者

本项目由 **AI-Brain** 独立开发与维护（ima 知识号同名）。
GitHub 账号：[@summer87-cz](https://github.com/summer87-cz)

## 许可

MIT
