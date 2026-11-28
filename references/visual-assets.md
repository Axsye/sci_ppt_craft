# 高质量图像与学术图形规范

## 一句话原则

**要么用高质量的原创科研绘图，要么用资料原文中的高质量原图。**
不要用低质图标、AI 信息图、SmartArt、emoji、拼贴图去“凑一个示意图”。

这条在学术/答辩/讨论会场景尤其重要：老师和技术听众一眼能看出“似是而非的图”，而且会直接质疑报告的可信度。

## 一、绝对不要用

- AI 生成的“科技感”信息图、等距 3D 插画、玻璃拟态卡片、渐变球体。
- 图标拼贴：一页放 5–10 个不同风格的 icon，用箭头连成“流程”。
- PowerPoint SmartArt 默认箭头图、自带剪贴画、emoji 段头。
- 低分辨率截图：论文 PDF 截图、网页截图、微信压缩图、带 UI/水印的图。
- 为了“好看”把不相干的图片拼在一起，暗示不存在的因果关系。
- 把数据图重画成“更好看”的版本，改动坐标轴、比例、误差线。
- 用 AI 生成“显微镜图/遥感图/仪器图”冒充真实数据。

## 二、质量门槛

按**最终放置尺寸**算，不是按原图尺寸算：

| 用途 | 最低 | 推荐 |
|---|---|---|
| 屏幕投影（16:9，1600×900 渲染） | 半幅 ≥900 px 宽；全幅 ≥1600 px 宽 | 全幅 ≥2000 px 宽，或矢量 |
| 学术海报/打印 | 300 dpi @ 最终尺寸 | 照片/混合图 600 dpi；线图 1000 dpi |
| 小插图（角落/对比） | ≥600 px 宽 | ≥900 px 宽 |

换算：`像素宽 = 放置宽度(inch) × dpi`。例如 4 in 宽、300 dpi → 1200 px；8 in 宽 → 2400 px。
**低分辨率原图放大不会增加细节**；宁可换图、裁图、减少一页，也不要用模糊图。

优先格式：
1. 矢量：PDF / SVG / EPS（论文图、示意图、地图）。
2. 无损：PNG（界面、线条图、带透明）。
3. 高质量 JPEG（照片）；避免二次压缩。

## 三、图源优先级

用户若限定论文/对应新闻/官网原图，严格按该来源边界找图，不用原创示意或 AI 图绕过要求。

1. **论文原图**（首选）
   - 从论文 PDF/出版社 HTML/arXiv source 取原始图，不要截图。
   - 保留坐标轴、单位、图例、误差线；原图注完整记录在研究资料，片上按读图需要翻译/精简，不必照搬整段；不要重绘数据。
   - 记录 arXiv/DOI、图号、许可；需要时标“Adapted from …”。
2. **官方任务图/新闻图**
   - 官方渲染、发射照、载荷实物/剖面图；记录机构与摄影者。
   - 新闻图通常仅内部讨论使用；公开发布要确认许可。
3. **开放许可图**
   - NASA/ESA/CC BY/CC BY-SA 等；按许可署名（如 ESA/Science Office，CC BY-SA 3.0 IGO）。
4. **自己画的图**（没有合适原图时）
   - 用 matplotlib / ggplot2 / TikZ / Inkscape / draw.io 做矢量图；
   - 有坐标轴、单位、图例、比例尺；数据必须真实；
   - 概念图标注“schematic, not to scale”；
   - 配色与整套 deck 一致，不靠渐变/阴影撑“高级感”。

## 四、常见图的正确做法

### 论文图
- 优先取原始 PDF 图（`pdftocairo -svg` 或 `pdfimages -png`），不要从屏幕截图。
- 保持原图比例；不要拉伸；不要裁掉坐标轴标签/图例。
- 一张图只表达一个结论；如果原图信息太多，裁到关键面板，并在图注说明“adapted”。
- 图注写读图必需的信息与图号：颜色/曲线对应、坐标、平均或裁切方式。长 URL、图片署名及许可集中到来源页与备注，许可要求就地署名时保留必要署名。

### 任务渲染/照片
- 用官方最高分辨率版本；不要从新闻网页抓缩略图。
- 保持主体比例；全出血时用 `cover` 裁切，不要拉伸。
- 合成图要克制：一张主图 + 一张小图；不要四张不同风格的照片拼成“拼贴画”。

### 示意图/原理图
- 能引用论文里的原理图就引用；不能引用就自己画。
- 自己画：少元素、粗线、清楚标注；不要用 3D、阴影、渐变、图标堆叠。
- 不要画“看起来像卫星”的方块+太阳能板来冒充示意图；要么用官方渲染，要么用干净的几何标注图，并在图注说明“schematic”。

### 图表
- 数据图用 Excel/Matplotlib/ggplot/Datawrapper 等真实图表工具；不要用 AI 生成信息图。
- 坐标轴、单位、图例、误差线齐全；不要为了好看改比例。
- 一页最多 1–2 张图；多图对比必须同尺度、同风格、同标注。

## 五、图标与装饰

- 图标只在能帮助理解时使用；一套 deck 只用一套线性图标。
- 图标里不要嵌文字（AI 生成的文字常糊）；不要 emoji。
- 不要用图标拼“流程”；流程用真实步骤文字/时间线。
- 宁可不放图标，也不要放“似是而非”的图标。

## 六、用户明确要求 AI 插图时的例外

默认采用论文/官网原图或原创科研绘图。只有用户明确要求非证据性的 AI 插图时才考虑以下例外；用户限定必须用原图时不能使用。

- 只用于**概念性、非证据性**的插图（如“空间天气影响链”的氛围图），并在一页注明“AI 生成，仅作示意”。
- 不用于：数据图、显微镜图、遥感图、仪器结构图、任务渲染图、任何会被当成观测证据的图。
- 不让 AI 在图里写文字；文字后期加。
- 生成图要与 deck 配色一致，不要默认蓝紫渐变/玻璃拟态。

## 七、素材清单（MANIFEST）

每个图记录：

| 文件 | 内容 | 尺寸 | 来源 URL | 署名 | 许可 | 备注 |
|---|---|---|---|---|---|---|

检查：
- 能打开、无损坏；
- 宽高比与放置框一致；
- 100% 缩放下不糊；
- 图注与图内容匹配（不要 A 图画成 B 载荷）；
- 公开使用前确认许可。

## 八、视觉质检的“三问”

1. **这张图在最终尺寸下清晰吗？**（不是“原图看起来清楚”）
2. **这张图是证据还是装饰？** 装饰图不超过一页一张；证据图必须可追溯。
3. **这张图经得起专业听众追问吗？** 如果会被问“这图哪来的/坐标轴是什么/为什么这样画”，就换图或补图注。

## 九、AI PPT 的“一眼假”特征

来自 2026 年多个评测/社区总结，出现 2 项以上就要警惕：

- 蓝紫/青紫渐变背景、玻璃拟态卡片、柔光阴影。
- 满页图标：一页 5–10 个线性 icon，icon 下面两行字。
- 每页“1 大标题 + 3 要点 + 1 图标”的机械重复。
- 全篇 Inter/系统默认字体，标题和正文只差字号。
- 统一圆角卡片 + 统一间距 + 零视觉层次（“过度整洁”）。
- SmartArt 箭头流程、emoji 段头、装饰性分割线。
- 库存占位图、AI 生成的“科技感”人物/城市/火箭。
- 一页塞进所有内容，没有主次。

修复顺序：先删图标、装饰和重复旁白，再换真实图/原创科研图，随后调版式；必要背景、证据和读图说明不能为追求极简而删除。

## 十、反例清单（一眼 AI 拼贴）

- 蓝色渐变背景 + 白色圆角卡片 + 线性图标排成 3 列。
- 一页 6 个 icon，每个 icon 下面两行字。
- 用 SmartArt 箭头把“数据→模型→结论”连成彩虹流程。
- 论文图被拉成统一高度，坐标轴变形。
- 一张页面上同时出现卫星渲染、地球、齿轮、灯泡、握手 icon。
- “AI 科技感”人物/城市/火箭插画，和主题没有直接关系。

出现以上任意两项，回到“原图/原创图”的路线重做。

## 来源

- Ohio State《Scientific Posters: A Learner's Guide — Figures & Tables》：https://ohiostate.pressbooks.pub/scientificposterguide/chapter/figures-tables/
- Rockefeller University Press《Figure and Video Guidelines》：https://rupress.org/jhi/pages/fig-vid-guidelines
- DevOWorm《Figures and Graphs for Public Documents and Publications》：https://github.com/devoworm/devoworm.github.io/blob/master/Figure-and-Graphs-for-Publications.md
- code-to-ppt《02_visual_design.md》（AI PPT 反模式）：https://github.com/ColorsOutofSpace/code-to-ppt/blob/main/references/02_visual_design.md
- 2slides《为什么 AI 生成的幻灯片在 2026 年看起来很假》：https://2slides.com/zh-CN/blog/why-ai-slides-look-fake-and-how-to-fix
- MIT Technology Review Italia《Una presentazione delegata all’AI è un viaggio che lo speaker non ha vissuto》：https://www.technologyreview.it/una-presentazione-delegata-allai-e-un-viaggio-che-lo-speaker-non-ha-vissuto/
- GitHub literature-report-ppt-builder（只用论文原图/不重绘数据）：https://github.com/fangyuanopus/literature-report-ppt-builder
- Aperivue medsci-skills《generated_illustrations.md》（AI 插图边界）：https://github.com/Aperivue/medsci-skills/blob/main/skills/present-paper/references/generated_illustrations.md
