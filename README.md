# sci_ppt_craft (`ppt-craft`)

> Academic & technical presentation skill for AI coding agents — high-density Chinese/English `.pptx` generation, native PowerPoint OMML equations, real-PowerPoint overflow checking, and opt-in oral speaking scripts.
>
> 面向学术会议、组会、论文/项目答辩及技术汇报的中文/英文 PPT（`.pptx`）制作与迭代 Agent Skill。

---

## 核心特性 / Highlights

- **开工前主动需求对齐（Proactive Discovery）**：动笔前主动确认汇报场合、听众基础、时长、语言、汇报侧重、品牌规范与配图偏好，不靠猜盲做；局部微调时直接执行不反复打扰。
- **三档分层工作流（Lite / Standard / Full）**：
  - `Lite`：单篇已知论文 / 单一成熟材料汇报（含论文内部口径自检，轻快闭环）；
  - `Standard`：参考模板 / 常规组会与项目汇报；
  - `Full`：跨多源调研 / 重大答辩（并行研究 + 4 类独立评审）。
- **双轨高质量配图策略**：
  - **方法与结果页**：论文高分原图（400 DPI 提取，不截图、不重绘数据）+ 严谨原创科研矢量图（TikZ / Matplotlib）；
  - **背景与研究现状页**：主动联网检索官方高清任务渲染图、观测实拍或开放许可科学分布图，告别纯文字墙和 AI 信息图拼贴。
- **中英文 16:9 学术排版基线**：纠偏“AI 极简空洞白卡”，提供中文高密度（210–270 字符，20–24 pt）与英文防溢出（75–135 词，13.5–15 pt）实测参考值。
- **零依赖原生可编辑公式（OMML）**：内置 Windows 零 Python 第三方依赖脚本 `scripts/native_math.ps1`（基于 `.NET XslCompiledTransform` + Office `MML2OMML.XSL`），并沉淀 `<mover accent="true">` 与嵌套 `<mrow>` 防 `sepChr` 错乱避坑。
- **实机渲染 + COM 自动溢出检测**：`scripts/render_pptx.ps1` 在调用 PowerPoint COM 导出 1600×900 PNG 与 PDF 的同时，基于 `TextFrame2.TextRange` 自动标红 `[OVERFLOW]` 文本框溢出与 `[FOOTER]` 页脚侵入告警。
- **讲稿与备注严格按需加载（Opt-in）**：常规做 PPT 时**不加载** `references/speaking-script.md`、**PPT 备注栏默认留空**；仅在用户明确要求写讲稿、备注或 Q&A 速查卡时才按需激活，先确认骨架卡/逐字稿与单双语偏好，并坚持与 PPT 解耦、每页数字限额、去导游词与中英文独立成稿。

---

## 目录结构 / Repository Layout

```text
sci_ppt_craft/
├── SKILL.md                           # 主控技能规范（主动对齐 + 三档工作流 + 按需触发）
├── README.md                          # 仓库说明文档
├── references/
│   ├── reporting-and-density.md       # 中/英 16:9 场景密度与排版基线
│   ├── visual-assets.md               # 论文原图、背景高清公开图检索与反 AI 拼贴规范
│   ├── deck-copy.md                   # 页面结构、标题写法、事实状态与论文自洽检查
│   ├── ai-flavor-patterns.md          # 精简版跨模型 AI 味结构指纹与删除清单
│   ├── equations.md                   # 原生 OMML 公式排版与 MML2OMML.XSL 实测避坑
│   ├── template-analysis.md           # 参考模板拆解与设计 token 提取
│   ├── build-and-qa.md                # pptxgenjs/OOXML 构建坑、TikZ 提取与质检清单
│   ├── review-prompts.md              # 四类独立评审提示词（Standard / Full 按需）
│   └── speaking-script.md             # [按需加载] 学术口头讲稿、备注与 Q&A 速查卡规范
└── scripts/
    ├── native_math.ps1                # Windows 零依赖原生 OMML 公式注入脚本（首选）
    ├── native_math.py                 # Python + lxml 版原生 OMML 公式注入脚本（备选）
    ├── render_pptx.ps1                # Windows PowerPoint COM 导出 PNG/PDF + 自动溢出告警
    ├── inspect_pptx.py                # 零依赖读取 .pptx 尺寸、主题、正文、表格与备注
    └── validate_pptx.py               # 零依赖校验 .pptx 结构、页数、备注与零尺寸形状
```

---

## 环境依赖 / Prerequisites

| 组件 | 用途 | 必需程度 |
|---|---|---|
| **Node.js + `pptxgenjs` (v4)** | 从零构建与风格复刻 `.pptx` | 推荐（核心构建） |
| **Python 3（标准库即可）** | 运行 `inspect_pptx.py` / `validate_pptx.py` | 推荐（零第三方依赖） |
| **Windows + Microsoft PowerPoint** | 原生 OMML 注入（`native_math.ps1`）与实机渲染/溢出检测（`render_pptx.ps1`） | 强烈推荐（非 Windows 可用 LibreOffice 替代渲染） |
| **TeX Live / Poppler（可选）** | `pdftocairo -r 400` 提取论文原图、`pdflatex` 编译 TikZ 矢量示意图 | 论文/科研绘图按需 |

---

## 安装与使用 / Installation & Usage

将本仓库克隆或复制到 Agent 技能目录（以 Antigravity 为例，目录名为 `ppt-craft`）：

```powershell
git clone https://github.com/Axsye/sci_ppt_craft.git "$env:USERPROFILE\.gemini\config\skills\ppt-craft"
```

随后在对话中直接触发，例如：

- `用 ppt-craft 把这篇论文做成 12 分钟英文会议汇报，套用学校配色，背景页配高质量官方图`
- `用 ppt-craft 参考 template.pptx，把这份项目材料做成 15 分钟中文组会汇报`
- `用 ppt-craft 把这篇论文做成组会汇报，并另附英文口语骨架提示卡和 Q&A 速查卡`

### 工具脚本速查

```powershell
# 1. 注入原生 PowerPoint OMML 公式（Windows 零依赖）
powershell -ExecutionPolicy Bypass -File scripts/native_math.ps1 `
  -InputPath base.pptx -OutputPath final.pptx -SpecPath equations.json -FontSize 16.5

# 2. 导出 1600x900 PNG + PDF，并自动输出 COM 文本溢出与页脚侵入告警
powershell -ExecutionPolicy Bypass -File scripts/render_pptx.ps1 `
  -InputPath final.pptx -OutDir renders/v1 -PdfPath final.pdf -FooterLimitIn 7.0

# 3. 校验 OOXML 结构、页数、媒体与零尺寸形状
python scripts/validate_pptx.py final.pptx
```

---

## 版本演进 / Changelog

### `v2.0`
- **按需讲稿模块**：新增 `references/speaking-script.md`，仅在用户明确要求时加载；常规任务 PPT 备注栏默认留空；总结学术口头表达 6 条硬约束（双轨解耦、每页数字限额、去左右导游词、防破折号卡嘴、禁用 `/` 斜杠、中英文独立成稿）。
- **主动需求对齐**：升级 `SKILL.md` 开工前与讲稿前双节点主动提问机制。
- **背景高清配图**：在 `SKILL.md` 与 `references/visual-assets.md` 明确“背景/现状页主动检索官方高清渲染图与开放许可实图，方法/结果页坚持论文原图与原创科研矢量图”。
- **工作流与文档精简**：新增 `Lite / Standard / Full` 三档工作流与论文内部自洽核查；`ai-flavor-patterns.md` 瘦身约 82% 并完成跨文件去重；补齐英文 16:9 学术排版基线。
- **工程工具链闭环**：新增零依赖 `scripts/native_math.ps1`、补齐 Office `MML2OMML.XSL` 渲染坑，并升级 `scripts/render_pptx.ps1` 增加 PowerPoint COM 自动溢出与页脚侵入检测。

### `v1.0`
- 初始基线版本：建立场景化高密度中文学术 PPT 规范、模板 token 拆解、论文原图与反 AI 拼贴规范、`native_math.py`、`render_pptx.ps1` 及 4 类独立评审提示词。

---

## 许可协议 / License

本项目采用 [Apache License 2.0](LICENSE) 开源许可协议。

