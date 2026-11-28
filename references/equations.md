# 专业公式与原生可编辑排版（OMML）

有数学公式的学术/项目稿先统一一套公式样式：字体（`Cambria Math`）、名义字号、颜色、行内/独立公式规则。上下标与分式的自然缩放属于正常数学排版；论文原图内的公式保持原图。

---

## 一、表达规则

- 变量斜体、单位正体、描述性下标正体；数字与单位之间用数学薄空格（`U+2009`）。
- 正确使用分式、上下标、矢量帽、希腊字母和乘号；禁止用普通文本 `L = 2pi / k` 或 Unicode 上标硬拼复杂公式。
- 行内可用斜分式控制行高，独立公式用上下分式；多项分母必须分组清晰。
- 短区间、等式和数值例子作为整体换行（可对局部短式启用 `nowrap`）；过长公式在合理运算符处拆行，不撑出文本框。
- 区分普通字母与物理变量（如“L 波段”中的 L 不是变量）。
- 首次出现的物理量在正文给出含义与单位。

---

## 二、生成原生 PowerPoint 公式（推荐双脚本）

优先注入 PowerPoint 原生可编辑公式（`a14:m` 包裹 OMML），支持行内与独立公式并保留周围段落样式。提供两个等价脚本：

1. **首选（Windows + 本地 Office，零第三方依赖）**：`scripts/native_math.ps1`
   - 基于 Windows 自带 `.NET XslCompiledTransform` + Office `MML2OMML.XSL`，**无需 Python `lxml`**，自动探测常见 Office 安装路径，也支持 `-XsltPath`。
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts/native_math.ps1 `
     -InputPath base.pptx -OutputPath final.pptx -SpecPath equations.json -FontSize 16.5
   ```
2. **备选（已装 Python + `lxml`）**：`scripts/native_math.py`
   ```powershell
   python scripts/native_math.py base.pptx final.pptx equations.json --font-size 16.5
   ```

若环境缺少 Office `MML2OMML.XSL` 且用户允许不可编辑公式，可退回矢量公式；绝不能悄悄改成纯文本。

### 占位符与 JSON 规范
1. 构建 PPT 时，在文本框内放唯一占位符（如 `{{EQ_EOM}}`），保持占位符在同一个 `run` 内。
2. 准备 UTF-8 JSON（支持 MathML 片段或完整 `<math>`）：

```json
{
  "{{EQ1}}": {
    "mathml": "<mi>v</mi><mo>=</mo><mfrac><mi>d</mi><mi>t</mi></mfrac>",
    "display": true,
    "math_align": "center"
  },
  "{{EQ2}}": {
    "mathml": "<mn>0</mn><mo>&lt;</mo><mi>x</mi><mo>&lt;</mo><mn>1</mn>",
    "display": false,
    "nowrap": true
  }
}
```

可选字段：`font_size`（局部覆盖默认字号）、`display`（占位符独占段落时默认 `true`，否则 `false`）、`fraction_type`（`bar` / `skw` / `lin` / `noBar`）、`color`（六位 hex）、`math_align`（`left` / `center` / `right`）、`nowrap`（用 `m:box/m:noBreak` 禁断行，仅用于短表达式）。

---

## 三、Office `MML2OMML.XSL` 实测避坑（必看）

以下 3 个坑均为 PowerPoint 实机渲染踩出的高频故障，写 MathML 时务必遵守：

1. **单位帽 / 二阶导重音符号**：`<mover>` **必须加 `accent="true"` 且配合组合重音字符**（如单位向量帽 `&#x0302;`、二阶导双点 `&#x0308;`），否则 `MML2OMML.XSL` 会退化成上下限 `<m:limUpp>` 导致符号偏大、漂移：
   - ✅ 正确：`<mover accent="true"><mi mathvariant="bold">b</mi><mo>&#x0302;</mo></mover>`、`<mover accent="true"><mi mathvariant="bold">r</mi><mo>&#x0308;</mo></mover>`
   - ❌ 错误：`<mover><mi>b</mi><mo>^</mo></mover>`
2. **方括号 / 绝对值内含运算符防 `sepChr` 错乱**：`[A − B]` 或 `|A − B|` 如果把 `<mo>−</mo>` 直接放在与 `<mo>[</mo>` 同层的 `<mrow>` 内，Office XSLT 会把减号误解析成定界符分隔符 `m:sepChr="−"`，渲染出畸形括号或丢减号。**必须在括号内部再包一层 `<mrow>`**：
   - ✅ 正确：`<mrow><mo>[</mo><mrow><mi>A</mi><mo>&#x2212;</mo><mi>B</mi></mrow><mo>]</mo></mrow>`
   - ❌ 错误：`<mrow><mo>[</mo><mi>A</mi><mo>&#x2212;</mo><mi>B</mi><mo>]</mo></mrow>`
3. **数字与单位间距**：Office XSLT 常忽略 `<mspace>`；需薄空格时写 `<mtext>&#x2009;</mtext>`，正体单位写 `<mi mathvariant="normal">AU</mi>`。

---

## 四、生成后必检

- 确认所有占位符替换计数均 > 0 且无残留文本。
- 必须用 PowerPoint 实机渲染并查看 PNG：核对斜体/正体、向量帽/导数点位置、括号与减号、分式、颜色与行高。
- 行内 OMML 会略微撑高所在行，开启公式后须重新跑 `render_pptx.ps1` 检查整段是否溢出或逼近页脚。
