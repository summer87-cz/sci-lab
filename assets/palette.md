# 四学科配色速查

直接复制到课件的 `:root`，改 `--hot`、`--deep` 即可切换学科气质。

## 数学 · 方格纸

```css
:root{
  --bg:#faf8f3; --card:#ffffff; --ink:#1f2430; --ink2:#5b6270;
  --line:#e2e0da; --hot:#c8933a; --deep:#2f8f7f;
}
```
- 网格：`#eeedea`，每 π/2 一条竖线
- 字体：标题与公式用 `"Cambria Math","Times New Roman",Georgia,serif`
- 参照：`examples/math-sine.html`

## 物理 · 蓝图

```css
:root{
  --bg:#eef2f7; --card:#ffffff; --ink:#1f2430; --ink2:#6b7a8c;
  --line:#d8e0ea; --hot:#d4622a; --deep:#2b4a6f;
  --vx:#2b6fa8; --vy:#d4622a; --vsum:#b03a52;
}
```
- 网格：`#e6ecf3`，坐标轴 `#9fb0c4`
- 字体：全程无衬线
- 矢量色固定：水平分量蓝 `#2b6fa8`、竖直分量橙 `#d4622a`、合矢量红 `#b03a52`
- 参照：`examples/physics-projectile.html`

## 化学 · 实验台

```css
:root{
  --bg:#fbf9f4; --card:#ffffff; --ink:#1f2430; --ink2:#5b6270;
  --line:#e6e2d8; --hot:#2f8f7f; --deep:#8a6fb0;
}
```
- 无网格，容器圆角放大到 16px，留白比数学多一倍
- 分子结构用内联 SVG `<circle>` + `<line>` 画，不用图片
- 曲线类（滴定、能量图）配竖线游标

## 生物 · 标本册

```css
:root{
  --bg:#f4f7f2; --card:#ffffff; --ink:#1f2430; --ink2:#5b6270;
  --line:#dde5d8; --hot:#3e7a4e; --deep:#b07d3a;
}
```
- 网格极淡 `#edf1e9`
- 标注一律用「引线 + 端点圆点」，不用贴边文本框
- 分层结构用 `<g data-layer="n">` 便于整层显隐

## 通用

| 变量 | 用途 | 约束 |
|---|---|---|
| `--ink` | 正文 | 固定 `#1f2430`，不要纯黑 |
| `--ink2` | 次要文字/刻度 | 亮度介于正文与背景之间 |
| `--line` | 边框与分隔 | 比网格深一档 |
| `--hot` | 主强调色 | 曲线、当前值、选中态 |
| `--deep` | 次强调色 | 轴标签、说明文字、辅助元素 |

**投影适配**：教室投影会压暗中间调，所以背景不要低于 `#eef0f2`，正文不要浅于 `#5b6270`。所有线宽在 1280 宽画布下不小于 1.4px。
