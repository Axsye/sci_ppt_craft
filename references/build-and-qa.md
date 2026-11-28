# 构建、渲染与质检

## 工具选择

| 场景 | 工具 | 说明 |
|---|---|---|
| 从零搭建、版式自由 | pptxgenjs（Node） | 形状/文本/图片/备注控制细；适合风格复刻 |
| 读/改现有模板、批量替换 | python-pptx | 适合替换文字/图片，不适合复杂版式 |
| 精确套模板、复制版式 | 直接改 OOXML | 先做结构（增删页/顺序），再改内容 |
| 渲染质检 | PowerPoint COM（Windows） | `scripts/render_pptx.ps1`；非 Windows 用 LibreOffice |

## pptxgenjs 关键坑（v4）

- `pres.layout = "LAYOUT_WIDE"` 必须在加页面前设置；默认是 10×5.625 in，不是 13.333×7.5。
- 颜色写六位 hex，不带 `#`、不带 alpha；透明度用 `transparency: 0-100`。
- **零宽/零高形状会让 PowerPoint 报“文件损坏”**：线条 `h=0` 要改成 0.01 in 或细矩形；斜线给最小厚度。
- `shadow.offset` 必须 ≥0；要向上投影用 `angle: 270` + 正 offset。
- 文本盒有内边距；与形状/线条对齐时设 `margin: 0`。
- 图片先读原始尺寸，等比缩放或裁切；先确认实际安装版本的 API。若没有 `imageSizingCrop` 等便捷方法，计算 contain 边界或用 OOXML `a:srcRect` 裁切，不能直接拉伸成目标框。
- 渐变填充不支持；用渐变 PNG 做背景/面板。
- pptxgenjs v4 的 `ShapeType` 在实例上，不在静态类；也可以直接用字符串 `"rect"`、`"roundRect"`、`"ellipse"`。
- 不要复用同一个 options 对象；库会原地改写。富文本每个 run 创建独立 options。
- 富文本段落的 bullet 放在首 run；段末 run 显式设置 `breakLine`，不要混用含换行的字符串和共享 options。渲染后检查第二段方块、公式前后是否多断一段。
- 用户认可正文后先导出逐页文本基线；修版式后做差异核对，允许修改的页面单独列出。
- 备注用 `slide.addNotes("...")`；不要放在文本框里。
- 图表用原生 `addChart()`；不要用图片代替可编辑图表。

## 模板克隆（OOXML）

- 先解压：`python -c "import zipfile; zipfile.ZipFile('deck.pptx').extractall('unpacked')"`。
- 复制页/版式：用模板自带的 duplicate 逻辑或 `add_slide` 脚本；不要手工复制 slide XML（缺 rels/content types）。
- 结构改动（增删页、改顺序）先做，再做文字/图片替换。
- 删页后清理 orphan slides/media/rels；zip 时从目录内部打包，先删旧输出。
- 改 XML 用 `defusedxml.minidom`；不要用 `xml.etree` 回写（会改 namespace 前缀）。
- 验证：`scripts/validate_pptx.py out.pptx --original template.pptx` 或至少用 PowerPoint 打开并导出。

## 中文字体与断行

- 字体用系统可用字体：微软雅黑、等线、思源黑体、黑体；英文/数字用 Arial/Segoe UI。
- 中文字符可在任意位置换行，容易出现“磁像仪”被拆成“磁/像仪”。处理：
  - 在 `；` `。` `？` 后手动断行；
  - 缩短句子；
  - 加宽文本框；
  - 在用户允许范围内微调字号；投影正文通常从 20–24 pt 开始，复杂结果页可约 19–21 pt。不要为塞字压到 10–12 pt。
- 渲染质检必须用 PowerPoint（或目标播放器）看真实断行；LibreOffice 的字体替代会骗你。

## 数学、正文边界与可读性

- 有公式时读 `equations.md`，使用 `scripts/native_math.py` 或等价原生公式方案。
- 数字与单位采用不换行空格或数学薄空格；短范围和数值等式可启用 `nowrap`，但先确认整式能放进文本框。
- 公式保持完整可能增加正文行数。调整列宽/框高后重新测量，不仅检查公式本身，还要检查最后一行与页脚。
- 同一套公式使用统一名义字号；上下标和分式的自然缩放不算字号不统一。论文原图中的公式保持原图。
- 字号缩小一号与增加固定行距分别设置；不要用整体缩放代替。
- `TextFrame2.TextRange` 的 BoundTop/BoundHeight 可辅助发现溢出；公式行高与实际投影仍需查看渲染图。

## 渐变字（可选）

仅当模板标题是渐变字时：
1. 生成时把标题 run 的颜色设为一个占位色（如 `FF00FF`）。
2. 生成后用 Python 解压 pptx，把 `solidFill` 占位色替换成 `gradFill`（`gsLst` + `lin`）。
3. 只对标题 run 用占位色；正文不要用。
4. 改完必须用 PowerPoint 打开验证；不同版本对渐变字支持略有差异。

## 渲染

Windows（推荐）：

```powershell
powershell -File scripts/render_pptx.ps1 -InputPath deck.pptx -OutDir renders/deck -PdfPath renders/deck.pdf
```

非 Windows：LibreOffice headless 转 PDF，再 `pdftoppm -jpeg -r 150` 转 PNG。

只关闭本次打开的演示文稿；启动前已有 PowerPoint 文稿时不调用全局 Quit。不要关闭用户正在编辑的其他文件。

## 图像质量

见 `visual-assets.md`。核心：半幅 ≥900 px、全幅 ≥1600 px 或矢量；禁止截图/缩略图/AI 信息图/图标拼贴/SmartArt/emoji；论文图保持原比例与坐标轴；没有好图就删图或做原创图表。

## 质检清单

逐页看 PNG，不要只看代码：

- [ ] 文字溢出/截断；中文拆词；孤字/孤标点（“。”单独一行）。
- [ ] 元素重叠；标题压图；卡片/图片间距 <0.2 in。
- [ ] 页边距 <0.4 in；页脚与内容碰撞。
- [ ] 图片拉伸/模糊/白框/图注缺失；论文图坐标轴是否可读。
- [ ] 对比度：浅灰字 on 浅灰底、白字 on 亮图。
- [ ] 页码/页脚/来源/logo 是否统一；深色页页码是否可见。
- [ ] 删过页后，静态页码是否还是旧数字。
- [ ] 统计数字与标签是否一致（“3 星” vs “4 星”）。
- [ ] 每页是否聚焦一个中心问题并达到选定密度；必要背景、定义、读图说明有无被误删。
- [ ] 同名义字号的原生公式、自然上下标、数字/单位间距、整式换行是否正常。
- [ ] 图下有无无意义的照片名称；页脚有无评论/制作说明/图片来源；来源页与许可记录是否完整。
- [ ] 封面与结束页是否保留；已认可正文是否只改了指定部分；备注中的页号/时长是否同步。
- [ ] 文件能打开；页数/备注数正确；PDF 页数一致。

## 文件与版本

- 每次构建一个版本（v1、v2…），不要覆盖上一版。
- 最终文件放会话根目录：`主题_场合.pptx` + `.pdf`。
- 保留 `assets/` 原图与 `MANIFEST.md`；交付时说明来源/许可。
- 图片多时文件可能 20 MB+；可压缩图片，但保留原始素材以便替换。
