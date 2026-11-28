# 专业公式与原生可编辑排版

有数学公式的学术/项目稿先定一套公式样式：字体（如 Cambria Math）、名义字号、颜色、行内/独立公式和对齐。全稿统一名义字号；本次 22 pt 是参考案例，不是所有演示的硬编码。上下标及分式的自然缩放属于正常数学排版，论文原图内的字号保持原图。

## 表达规则

- 变量斜体、单位正体；描述性下标通常正体，数字/单位间使用数学薄空格。
- 正确使用分式、上下标、希腊字母和乘号。不要用普通文本 `L = 2pi / k`、文字下划线或 Unicode 上标拼复杂公式冒充专业公式。
- 行内可用专业斜分式控制行高，独立公式用上下分式；含多项的分母必须保持分组，不产生歧义。
- 短区间、等式和数值例子作为整体换行；避免上一行只有 `L≈`，下一行才是数值和单位。过长公式应在数学上合理的位置拆成多行，不能强制整式撑出页外。
- 不把字母误判为变量，例如接收机的 “L 波段”不是波长变量 L。
- 正文首次解释量的意义与单位。基础听众所需定义留片上，完整推导可放备注。

## 生成原生公式

优先选择 PowerPoint 原生公式/OMML。`scripts/native_math.py` 可把文本 run 中的唯一占位符转换为 `a14:m` 包裹的原生 OMML，保留周围正文、段落与项目符号。

依赖：Python、lxml 和 Microsoft Office 安装的 `MML2OMML.XSL`。不要写死本次工作区或用户目录；脚本会找常见 Office 路径，也接受 `--xslt-path`。缺少转换器时可用其他可靠 OMML 方案，或在用户允许不可编辑公式时用矢量公式；不能悄悄把公式改成普通文本。

1. 建 PPT 时，每个公式使用唯一占位符，保持占位符在一个 run 内。
2. 准备 UTF-8 JSON，值采用 MathML 片段或完整 `<math>` 元素：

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

```powershell
python scripts/native_math.py base.pptx final.pptx equations.json --font-size 22
```

占位符独占段落时默认独立公式，否则默认行内；可以用 `display` 覆盖。可选 `fraction_type` 为 `bar` / `skw` / `lin` / `noBar`，`color` 为六位 hex，`math_align` 为 `left` / `center` / `right`。`nowrap:true` 用 OMML `m:box/m:noBreak` 禁止短表达式内部断行，不应全局应用。

Office 的该 XSLT 可能忽略 MathML `mspace`。需要数字/单位间距时用 `<mtext> </mtext>` 中的 U+2009 薄空格，不要依赖源代码中的普通空白。单位可写 `<mi mathvariant="normal">km</mi>`。

脚本仅改显式占位符；不会自动识别正文中的任意单字母或改写原论文图片。公式字号由单一 `--font-size` 控制。

## 生成后必须验证

- 检查 XML 中占位符已全部消失，公式是原生数学对象，名义字号一致。
- 用实际 PowerPoint 或最终播放器渲染，观察斜体/正体、分子分母、上下标、数学空格、颜色和 bullet。
- 测试与中文混排的行内公式、独立分式、至少一个临近行末的数值区间。
- 开启整式换行后重新检查整段正文高度及页脚距离。公式没有截断并不意味着正文未溢出。
- 修改公式或框宽后重新导出 PDF；不要以 OOXML 结构检查代替视觉复核。
