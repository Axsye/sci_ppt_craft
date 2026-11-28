# 构建、渲染、溢出检测与质检清单

## 一、工具选择

| 场景 | 推荐工具 | 说明 |
|---|---|---|
| 从零搭建 / 风格复刻 / 自由版式 | `pptxgenjs`（Node） | 坐标、富文本、图片、表格控制精细 |
| 读取/批量修改现有模板 | `python-pptx` | 适合文本与图片替换，不适合复杂从零排版 |
| 严格母版克隆 | 直接改 OOXML | 先改页面结构（增删/排序），再改内容 |
| 原生公式注入（Windows + Office） | `scripts/native_math.ps1` | 零 Python 第三方依赖；备选 `scripts/native_math.py` |
| 实机渲染 + 自动溢出检测 | `scripts/render_pptx.ps1` | PowerPoint COM 导出 PNG/PDF 并标红溢出框 |

---

## 二、`pptxgenjs`（v4）高频踩坑

- `pres.layout = "LAYOUT_WIDE"` 必须在添加第一页前设置（13.333×7.5 in）。
- 颜色写六位 hex，不带 `#` 和 alpha；透明度用 `transparency: 0-100`。
- **零宽/零高形状会让 PowerPoint 报“文件损坏”**：细分割线用矩形并保底厚度 `≥0.015 in`，勿传 `h: 0` 或 `w: 0`。
- `shadow.offset` 必须 `≥0`；与线条精确对齐的文本框设 `margin: 0`。
- 图片先读原始像素宽高，按 `contain` 或 `cover` 等比计算尺寸，绝不直接拉伸填框。
- 渐变填充不支持原生属性，需用渐变 PNG 做背景或面板。
- `ShapeType` 在 v4 挂在实例上，也可直接传字符串 `"rect"` / `"roundRect"` / `"ellipse"`。
- **严禁复用同一个 options 对象**：库会原地改写；富文本每个 run 独立创建对象，段末显式设置 `breakLine: true`。
- **备注栏默认留空**：未收到用户写讲稿请求时不调用 `slide.addNotes()`；仅在用户明确要求时按 `speaking-script.md` 单源写入。
- 可编辑统计图优先用原生 `addChart()`，不拿截图冒充。

---

## 三、论文原图提取、TikZ 绘图与 Windows 环境坑

- **论文原图高分提取**：优先用 `pdftocairo -png -r 400 paper.pdf page` 按 400 DPI 整页渲染，再按精确坐标裁切并做白边自动修剪（保留坐标轴与刻度）；若论文内嵌独立大图也可用 `pdfimages -png`。
- **TeX Live 缺 `standalone.cls` 时编译 TikZ**：改用 `\documentclass{article}` + `\usepackage[paperwidth=...,paperheight=...,margin=2mm]{geometry}` + `\pagestyle{empty}` 编译 PDF，再用 `pdftocairo -png -r 400` 转 PNG 并自动裁白边。
- **Windows 环境常见陷阱**：
  - `python` 在 PATH 上可能指向 WindowsApps 空壳 stub，必要时显式调用真实解释器（如 MSYS2 / Conda / 系统 Python 路径）；
  - **OneDrive 云端占位大文件（如几百 MB 未下载的 PDF 手册）** 直接跑 `pdfinfo`/`pdftocairo` 可能长时间挂起，需先检查文件状态或避免阻塞读取；
  - PowerPoint COM 渲染（`render_pptx.ps1`）在沙箱内会遇 `E_ACCESSDENIED`，需将构建/公式/校验留沙箱内，仅渲染一步单独放行；
  - PowerShell 调 .NET 三参数 `XmlElement.SetAttribute(localName, ns, val)` 会返回值进管道，必须加 `[void]`。

---

## 四、模板克隆（OOXML）要点

- 结构改动（增删页、调顺序）先做，再替换文字与图片；删页后同步清理孤立 slide/media/rels。
- 回写 XML 用 `defusedxml.minidom` 或 .NET `XmlDocument`，不要用 Python `xml.etree` 直接回写（易改乱命名空间前缀）。
- 修改渐变字（仅模板需要时）：占位色打标 → 解压将标题 run 的 `solidFill` 替换为 `gradFill` → PowerPoint 实机验证。

---

## 五、字体、断行与公式排布

- 中文用系统可用字体（微软雅黑 / 等线 / 思源黑体），英文数字用 Segoe UI / Arial。
- 中文防拆词：在 `；` `。` `？` 后适当断行、微调框宽或字号（参考 `reporting-and-density.md`），不压成脚注字号。
- 实机渲染必须用 PowerPoint（或目标播放器）看真实断行；LibreOffice 的字体替换常与 PowerPoint 有差异。
- 行内 OMML 公式会抬高行高；改完字号、框宽或公式后必须重跑渲染与溢出检测。

---

## 六、渲染与 COM 自动溢出检测

```powershell
powershell -ExecutionPolicy Bypass -File scripts/render_pptx.ps1 `
  -InputPath deck.pptx -OutDir renders/deck -PdfPath deck.pdf -FooterLimitIn 7.0
```

- 脚本默认开启 **COM 文本溢出与页脚侵入检测**（基于 `TextFrame2.TextRange.BoundTop + BoundHeight`），终端会逐条标红：
  - `[OVERFLOW]`：文本渲染高度超出自身文本框底部；
  - `[FOOTER]`：文本渲染下边界越过页脚安全线（默认 `7.0 in`，可通过 `-FooterLimitIn` 调整，或传 `-SkipOverflowCheck` 关闭）。
- 脚本仅关闭本次打开的文稿；启动前用户若已打开其他 PPT，绝不调用全局 `Quit`。
- 非 Windows 环境退回 LibreOffice headless 转 PDF + `pdftoppm -png -r 150`。

---

## 七、逐页质检清单

先看 `render_pptx.ps1` 自动告警和 `validate_pptx.py` 结果，再逐页看 PNG：

- [ ] COM 自动溢出检测 0 告警（无 `[OVERFLOW]` / `[FOOTER]`）。
- [ ] 无文字截断、中文拆词、孤字/孤标点、元素重叠或标题压图。
- [ ] 页边距 ≥0.4 in，卡片/图片间距呼吸自然，对比度清晰（无浅字配浅底）。
- [ ] 图片无拉伸、无模糊、无水印；论文图坐标轴与图例可读；背景与现状页配图直观且有来源。
- [ ] 原生公式字号统一、向量帽/上下标/括号/减号渲染正常、单位间距清晰。
- [ ] 页码、页脚文献引用、Logo 统一；删改页后静态页码与统计数字前后一致。
- [ ] 已认可正文未被误改；封面与简洁尾页完整；备注栏符合约定（默认留空，或已按需求单源同步）。
- [ ] `validate_pptx.py` 返回 `RESULT: OK`，PDF 页数与 PPTX 一致。

## 八、版本管理

- 每次构建保留版本号（`v1`、`v2`…），不覆盖上一版；保留 `assets/` 与 `MANIFEST.md`。
- 最终交付物放会话根目录：`主题_场合_vN.pptx` + `.pdf`。
