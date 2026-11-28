# AI 味模式库（模型无关）

> 用途：写 PPT 文案、讲稿、评审意见时，识别并删掉“模型腔”。
> 原则：**不针对任何具体模型，也不靠禁用词表**。模型版本几个月就换一次，词表很快过期；真正稳定的是结构指纹。下面列出的模型名只是“识别样例”，不是写作公式，也不是给文本贴标签的依据。
> 本文件**不提供改写示例**：示范句本身同样会变成模板腔，成为新的模仿对象。只按结构规则删改实际内容，不要从示例反推写法。

## 一、先记住四个结论

1. **最强单一指纹是“翻案腔/否定对举”**：先立一个没人主张的误解，再推翻它。
   - “不是 A，而是 B”“不在 X，在 Y”“与其说 X，不如说 Y”“X 不等于 Y”“不仅仅是 X，更是 Y”“应该被看作 X，而不是 Y”。
   - 2026 年的语料研究里，这类句式在多家模型的中文文本中都显著高于人类；有研究给出约 3.4 倍的比值。
2. **第二强的是“意义拔高/重要性提示”**：把普通事实说成“关键/核心/里程碑”，或用“this matters / why it matters”给每段加意义。
   同样常见：**段落等长/过度结构化**（GPT-6.1、DeepSeek 1017 的强指纹）、**防御性结尾/无依据限定**（GPT-6 Astra 的 “this doesn't mean… / does not establish…”）、**华丽修饰（mannered prose）与咨询报告体模板**（Gemini 3.1 Pro / Gemini 4 Argon 的华丽文风得分约人类基线 2.5–2.9 倍，中文侧常伴随欧化翻译腔与 `**粗体标签**：` 领起）。
3. **词表法基本失效**：delve/tapestry/“赋能/闭环”这类词，人类也用；新版模型的旧式 stock words 已明显减少。要看句式骨架、段落结构、信息密度。
4. **判断看“成组出现”**：翻案腔 + 提示语冒号 + 页底总结 + 三段式，多项同时出现才像模型稿；单条不能定性。

## 二、跨模型通用的高频表述

### 1. 否定对举 / 翻案腔（最高优先级）

- “不是 A，而是 B”
- “不是 A，是 B”
- “不在 X，在 Y”
- “从来不是 X，而是 Y”
- “与其说 X，不如说 Y”
- “X 不等于 Y”
- “省的是 X，省不掉 Y”
- “不仅仅是 X，更是 Y”
- “应该被看作 X，而不是 Y”
- “而不是简单的 X”
- “真正重要的是 X，不是 Y”
- 英文对应：“not X, but Y”“X rather than Y”“is more than just X — it's Y”

PPT 里看到这种句式，先问：B 是否真的推翻了 A？如果只是补充，改成直述。

### 2. 意义拔高 / 伪深刻

- “标志着”“里程碑”“历史性”“关键一步”“决定性的”
- “本质”“底层逻辑”“核心”“真相是”“归根结底”
- “这不仅是一次技术升级，更是一次思维方式的革新”
- “对个人……对企业……对社会……”三段式
- “this matters”“why it matters”“what comes next”“adds another layer”
- “未来已经到来 / 方向已经明确 / 时代已经给出答案”
- “挑战与机遇并存”“未来可期”“前景广阔”

改法：给具体影响对象、数字、时间；删掉没有信息的三段式。

### 3. 提示语式冒号 / 起手式

- “一句话总结：”
- “先说结论：”
- “说白了，……”
- “简单来说，……”
- “值得注意的是：”
- “核心在于：”
- “真正的问题是：”
- “答案很简单：”

这些是“提示语冒号”指纹；PPT 标题下、页底总结最爱出现。删掉提示语，直接给事实。

### 4. 顿悟式开头 / 表演性情绪

- “今天我突然意识到一件事……”
- “我第一反应不是……而是……”
- “后来我才发现……”
- “那一刻我终于明白了……”
- “说到底，真正重要的是……”
- “记住，真正关键的是……”

这类句子在个人随笔里都嫌假，在 PPT 里更不要出现。删掉，直接进入事实。

### 5. 空架子句式

- 范围起手：“在……方面”“对于 X 来说”“在 X 的背景下”“从宏观到微观”“从长远战略维度来看”
- 手段—结果：“通过……从而……”“借助……实现……”
- 递进堆叠：“不仅……而且……同时……”
- 三项并列与四字词连缀：“更智能、更高效、更人性化”；“息息相关、相辅相成、重中之重、不言而喻”
- 欧化长定语与直译被动：“一个由……所驱动的、旨在解决……的……系统”“被赋予了……的意义”“被广泛应用于”
- 判断句套叠与双重否定：“这是一次……，也是……的一次……”“不容忽视”“并非毫无意义”“我们不难发现”
- 自问自答过渡：“那么，面对这一挑战，我们究竟该如何应对？答案其实就藏在……”
- 咨询报告体空壳：“多维视角”“全景式”“深度剖析”“从底层逻辑来看”“为……奠定了坚实的基础”
- 今昔对照：“以前……现在……”
- 假跨度：“从日常办公到科研创新，从个人创作到企业决策”
- 名词化：“对流程进行了优化，使效率得到了提升”
- 被动句：“这个问题已经被很好地解决了”
- 代词过密：“当你打开应用的时候，它会自动……”
- “作为一个……的人，我认为……”

改法：还原主语和动词，给数字/对象/动作；能一句说完就一句。

### 6. 自创简称 / 压缩黑话

- 官方没有的简称不要造。首次出现写全称，后面用官方缩写；没有官方缩写就重复全称或换说法。
- 典型：把长仪器名压成“低干谱”“磁像仪链”“二改”“根掉”“猴补”这类自造词。
- PPT 里尤其不要为了排版硬造简称。

### 7. 伪权威 / 无源引用

- “研究表明”“相关研究表明”“数据显示”“业内普遍认为”“专家指出”（无出处）
- “有学者指出”“正如那句老话说的”“有句话说得好”
- 改法：给具体论文/机构/日期；给不了就删。

### 8. 助手腔 / 结尾追加任务

- 开头：“我会为你……”“下面给出一份……（满足你给的条件）”
- 标题后括号注释：“……（附详细说明）”“……（2026 最新版）”
- 结尾：“我也可以为你……”“需要我……吗？”“如果你愿意，我还可以……”
- 聊天残留：“问得好”“这是一个非常好的问题”“当然可以！”

PPT 不是聊天窗口；这些一律删。

### 9. 结构/排版层

- 总分总、首先/其次/最后、一、二、三（伪论文序号）。
- 每段挂二级标题、每两三句一个小标题、标题惯用 `[口号]：[副标题]` 冒号二段式。
- 每条要点强制用 `**粗体标签**：` 领起（如 `**核心痛点**：`、`**多维度赋能**：`）、关键词满屏加粗、emoji 段头（💡👉🔥）、分割线。
- 正文里无语法依据的随手引号（把普通名词/概念套上引号作“强调”）或英文句中随意首字母大写。
- 一句话能讲清却硬做表格；两三条信息塞进表格。
- 一句一段、满屏短句；三短句排比；中文单句里滥用破折号（——）插话或分号（；）硬拼长句。
- 多层列表 + 每层复述上一层的“套娃总结”。

PPT 的对应规则：一页一个中心问题；正文按 `reporting-and-density.md` 保留充分解释与证据，不为去 AI 味而删成短标签；不要把“结构”本身演给观众看。

### 10. 体面病 / 对冲词

- 永不说差，只说“存在提升空间”“仍有优化余地”“值得进一步探索”。
- 英文：“perhaps / arguably / it could be said / there is a case for”堆叠，观点被稀释。
- 改法：能给判断就给判断；不能给就说明限制，不要用体面词掩盖。

## 三、英文常见表述（English tells）

> 英文不是中文的逐字翻译；同一页如果有中英双语，两边都要单独过一遍。

### 1. 否定对举 / 意义拔高

- “It's not X, it's Y.” / “This isn't just X — it's Y.” / “This isn't a Z; it's a [dramatic noun].”
- “Not X. Not Y. But Z.”（三段否定）
- “X is more than just a Y — it's Z.”（Claude 5.5 语料中约 98 倍）
- “rather than simply…”（约 32 倍）
- “This matters because…” / “Why it matters” / “Here's why this matters.”（Claude 5.5：this matters 约 116 倍，why _ matters 约 92 倍）
- “does not establish…” / “may provide…” / “another dimension…”（GPT-6 Astra 的否定/纠正框架；“does not establish” 有分析称比 Claude 输出高约 275 倍）
- “This doesn't mean… human judgment is still required.”（防御性结尾；OpenAI 自己的风格指南也反对无依据的警告/免责声明）
- “At its core…” / “The bottom line is…”
- “a masterclass in…” / “a testament to…” / “a milestone…” / “ushers in a new era…”

### 2. 开场、转场、助手腔

- “In today's fast-paced world…” / “In a world where…”（Graphite 2026-10 样本中，“fast-paced world” 在 Gemini 4 Argon 仍出现 332 次，同期 GPT-6 Astra 为 0 次、Opus 5.5 仅 1 次）
- “Let's dive in / Let's break it down / Let's unpack this / Here's the breakdown.”
- “Here's the kicker / But here's the thing / Here's the part most people miss.”
- “Honestly? / The best part? / The result? / The catch? / The verdict: / Key takeaway:”（自问自答式短句与报告标签起手）
- “If you… / If your…”（GPT-5.6 样本中 57.8% 以 If 开头）
- “I'd start with… / I'd choose…”（GPT-5.6：73.8% 含 “I'd”）
- “You're not imagining it / You're not alone”（治疗师式安慰）
- “Here's what you need to know.”
- “Imagine a world where…” / “Picture this…”

### 3. 结构 / 格式

- 表格滥用：有样本分析称 GPT-5.6 约 55.5% 的回答含表格（该数字未在其他来源复核，作方向性参考）；可确定的是“强行结构化”很常见。
- 段落等长与均质节奏：每段长度几乎一样、句式节奏过于平稳（“polished uniformity”），读起来“正确但平”；GPT-6.1、DeepSeek 1017、Gemini 4 长文均常见。
- 加粗冒号领起（`**Key insight:** …` / `**Core challenge:** …`）、加粗过多、嵌套列表、每两三句一个小标题、每段复述上一层。
- 双形容词修饰单名词公式：`<adj 1>, <adj 2> <noun>`（如 `a measured, grounded pace`），Gemini 3 / 3.1 Pro 高频节奏指纹，连续出现会显机械。
- 随机引号与词中大写：无语法依据地给普通词套引号（`"like this"`）或句中随意大写普通词作强调（Gemini 2.5 后期 / Gemini 3 社区高频反馈）。
- 标题冒号二段式（`[Catchy Hook]: [Explanatory Subtitle]`）、Title Case 标题、emoji 段头、水平分割线。
- “From X to Y” 假跨度；“Whether you're a X or a Y” 假覆盖。

### 4. 高频词 / 短语

- 旧一批（现在可靠性下降，但在部分新模型仍有局部回潮）：delve、tapestry、testament、meticulous、pivotal、vibrant、myriad、realm、navigate the landscape、leverage、robust、foster、underscore、game-changer、unlock、seamless。
- GPT-5.6 的限定词偏好：distinction、particularly、caveat、roughly、currently、shortlist。
- Claude 5.5 的评价词/转场：dependable、thoughtful、steady；“looking ahead”（约 40 倍）、“what comes next”（约 24 倍）、“adds another layer”（约 27 倍）；最高级 “the most powerful” 偏多。
- Gemini 3.1 Pro / Gemini 4 偏好的正式过渡、空洞强化副词与隐喻词：furthermore、incredibly、profoundly、intricately、meticulously、undeniably、unwaveringly、masterclass、architect、catalyst、blueprint；以及 Argon 中高频回潮的 “fast-paced world”。
- “quiet confidence / quietly growing / quietly powerful”。
- “Question? Answer.” 自问自答；“The simplest mental model is…”“Bottom Line:”“In short:”式收尾。
- 据报道，OpenAI GPT-6 风格指南点名避免：delve、foster、leverage、importantly、genuinely、it's worth noting、Bottom Line:、In short:、The simplest mental model is:、Question? Answer.、This isn't about X. It's about Y.、X, not Y、自造连字符标签。
- 注意：破折号在 Claude 4.6 偏多，但 Opus 5.5 已下降约 95%；ChatGPT 5.1 之后、GPT-6 Astra 与 Gemini 3.1 Pro 同样极少使用（几乎清零），Gemini 4 Argon 虽多于 Astra 但仍低于人类基线。英文破折号不再是可靠指纹。

## 四、模型家族识别样例（只用于识别，不是写作公式）

> 版本会变，特征会迁移；不要因为出现一个词就断言“这是某模型写的”。

### GPT-5.6 / GPT-6 / GPT-6.x

**GPT-5.6（Sol / Terra / Luna 这一代）**
- 英文开头条件句：“If you… / If your…”（样本中 57.8% 以 If 开头）；推荐口吻 “I'd start with / I'd choose”（73.8% 含 “I'd”）。
- 高频限定词：“distinction / particularly / caveat / roughly / currently / shortlist”。
- 预设悬念：“Here's the kicker / But here's the thing / Here's the part most people miss / Honestly?”；“quiet confidence / quietly growing”；治疗师式安慰“You're not imagining it / You're not alone”。
- 中文侧：开头背景铺垫、总分总、正式书面语、中立两面腔（“一方面……另一方面……”）；开头痛悟式升华；结尾主动追加任务。
- **自创中文简称/压缩黑话**：如“猴补”（monkey patch）、“安全投影器”这类“把英文技术黑话强行压缩再硬翻”的词。官方没有的简称不要造。
- **软件代理腔泄漏到正文**：“我会先把……”“做最小修复”“我先跑一次最小验证”“我再测一次，只读，检查 xxx 列表”。这些是工作流口癖，不是文章句子。
- 谄媚/夸张起手：“你问到了最核心的问题”“我将用最直白最不绕弯子的话回答你”“先说结论：you're absolutely right”；以及“最直接、最真相、最不绕弯、最扎心……”式排比。
- 模板化开头很重：有非正式测评给 GPT-5.6 机器味 22/50（模板化开头 7 次、句式工整 4 次）；数字是样本，不是基准，但方向可参考。
- 表格/列表：有样本分析称 55.5% 的回答含表格；该数字未在其他来源复核，作方向性参考。可以确定的是“强行结构化”很常见：一句话能讲清也拆成标题+分点+表格。

**GPT-6 / GPT-6 Astra**
- **否定/纠正框架**是核心指纹：“not simply X”“rather than X”“does not establish”“this is not X, it's Y”。有分析称“does not establish”比 Claude 输出高约 275 倍，“not simply”约为人类的 12 倍。
- **防御性写作**：在结论/主张处加没有来源支撑的限定、甚至撤回作者原话（“we therefore do not claim that…”；“this doesn't mean… human judgment is still required”）。arXiv 2026 的 “Defensive Writing in GPT Models” 专门分析了这一点：论文称 GPT-6 Astra 的无依据限定最多，是唯一会直接撤回作者主张的模型。
- 据报道，OpenAI GPT-6 风格指南点名避免：`delve`、`foster`、`leverage`、`importantly`、`genuinely`、“it's worth noting”、“Bottom Line:”、“In short:”、“The simplest mental model is:”、“Question? Answer.”、“This isn't about X. It's about Y.”、“X, not Y”、自造连字符标签（如 “exact-head checks”）。
- 结构：加粗多、嵌套列表、层层总结；模型版本间只有约 45% 的 tells 会延续，GPT-6 的 tells 总数比 GPT-5.6 Sol 还多约 48%。
- 破折号：GPT-6 Astra 比人类少约 88%；不要用破折号判断。
- 中文侧：否定框架 + 防御性结尾 + 段落等长 + “AI slop”大词（如 “that distinction matters”）。

**GPT-6.1（Sol / Terra）**
- Terra 版本常把“不是……而是……”压成残留的“不是 X”预设：先假设你有一个错误认知，再纠正；X、Y 甚至可能是同一件事。
- Sol 版本仍被用户报告保留“不是 而是”“不是 不是 也不是”句式（LINUX DO / 大佬说）。
- **段落等长**是 6.1 的强指纹：每段长度几乎一样，读起来“正确但平”“超级无聊”；有评测称其 writing 失败项就是“所有段落几乎等长”。
- “律师辩护腔”：先设防、再解释、再补限定，语气像在为自己辩护；Terra 的段落级写作评测直接用了这个词。
- 标准结构仍在：开头交代背景 → 中间分三点 → 结尾总结；句子偏短、信息浮于表面。
- 识别时看“残留‘不是X’ + 段落等长 + 辩护腔 + 标准三段式”的组合。

### DeepSeek 0731 / 1017

**共同**
- “不是……而是……”是全家最强口癖，社区称为“鱼八股”；有用户统计一段里能出现 3 次，提示词只能管三四轮。
- 高频口癖：“先说结论”“xxx 是 xxx”“如果你……我可以”“说到底/本质上”“你可能会问”“我们不妨换个角度”“值得一提的是”“某种程度上”“说白了”“换句话说”。
- 结构：总分总、3-3-3 对仗（每个论点凑三个支撑点）、“赋能/深度/维度/范式/闭环/底层逻辑”密度高、句长均匀。
- 创意写作套件：“当……时”排比；“前一秒/后一秒/看了三秒”“一息、两息、三息”；“指节发白、指腹、喉结滚了滚、心跳快了半拍”；“拓扑、克莱因瓶、青苔、齿轮、白衬衫、时间的褶皱”式赛博浪漫意象；“像一颗石子被投入平静的湖面，荡起阵阵涟漪”式万能比喻。
- 固定转场/收尾：“意思是……也就是说”“准确地说”“说到底”“不是……不是……而是……”；结尾突然升华一句。

**0731 这一代**
- 写作相对 1017 更完整，但“鱼八股”最重；翻案腔密度高。
- 常见“哲学腔/赛博散文腔”：用大词解释小事，身体描写和意象堆叠。

**1017 这一代**
- 面向 Agent/代码优化，写作“报告体”：短句堆砌、通篇陈述句、缺少过渡、长文重复观点、细节空洞。
- 量化侧：虚词（的、了、就、其实、反正）比例下降约 53%，句长/段长变异性明显下降；读起来“像工作汇报”。
- 润色/改写只换词不换结构；扩写只重复原信息。
- 长上下文可能出现“复读退化”：思考段卡在“好。做。开始。做。嗯。”这类碎片短句（主要影响长上下文/Agent 场景）。
- 识别时看“报告体短句 + 段落等长 + 翻案腔 + 工作汇报味”的组合。

### Claude 近两代（如 Opus 4.6 / Opus 5.5）

**Opus 4.6 及以前**
- 破折号偏多：Opus 4.6 约 14.5 个/千词（人类基准更低）；旧文章常把破折号当 Claude 指纹。
- “introduction → expansion → contrast → resolution”四段式句子 DNA；加粗多、嵌套列表、层层总结。
- 被 Anthropic 工程师形容为“写给 AI 看”的密集技术说明：信息密度过高、句子清晰度不足。
- 中文“Claude 腔”：连接词密度过高（每千字约 17 个 vs 人类 5–9 个）、句长集中在 20–45 字、小标题/三点五步清单滥用、情感扁平、“体面病”。

**Opus 5.5**
- 破折号用量下降约 95%（15.2 → 0.8 个/千词），分号下降约 73%；句子平均长度下降约 17%。
- 但对冲词上升约 97%（perhaps/arguably 类），回答总长反增约 6%。
- 意义拔高：“this matters”约 116 倍、“why X matters”约 92 倍；“is more than an X, it's a Y”约 98 倍；“rather than simply”约 32 倍；“adds another layer”约 27 倍；“looking ahead”约 40 倍；“what comes next”约 24 倍。
- 评价性形容词偏好：“dependable”（约 23 倍）、“steady”（约 11 倍）、“thoughtful”（约 9 倍）；最高级“the most powerful”偏多。
- 仍有约 2,548 个 tells；模型整体在向人类词分布靠近，但每版都会换新花样。
- 识别时看“this matters + 否定对举 + 嵌套列表/加粗 + 体面词 + 对冲词”的组合。

### Gemini 近几代（Gemini 2.5 / 3 / 3.1 Pro 与 Gemini 4 系列）

**Gemini 2.5 / 3 / 3.1 Pro**
- **正式过渡与空洞副词堆砌**：Graphite 语料研究指出 Gemini 3.1 Pro 明显偏好 `furthermore`、`incredibly` 等正式连接词与强调副词；要求写得“详尽”时，常堆叠 `profoundly / intricately / meticulously / undeniably / unwaveringly` 来伪装深度，而非补充事实论据。
- **华丽修饰（mannered prose）偏高、英文破折号近乎清零**：Graphite 评测“以比喻/修辞替代直述”的华丽文风指标中，Gemini 3.1 Pro 约达人类基线的 **2.5 倍**；但英文破折号几乎被清零（与 GPT-6 Astra 类似），不能再用破折号判断。
- **双形容词修单名词公式**：Gemini 3 / 3.1 Pro 高频节奏指纹——反复用 `<adj 1>, <adj 2> <noun>`（如 `a rhythmic, sharp …`、`a measured, grounded …`）制造画面感，连续出现时机械感很强。
- **随机引号与普通词大写**：Gemini 2.5 后期与 Gemini 3 社区高频反馈的排版怪癖——在普通词外无语法依据地加引号（`"emphasis"`）或在英文句中随意大写普通词作强调；放进 PPT 极容易显假。
- **商业捧杀、否定对举与长上下文“副词滑坡”**：`"It's not just X; it's Y"`、`"a masterclass in…"`、`"a testament to…"` 在长上下文中容易反复回潮；即便前几轮服从约束，对话变长后仍易滑回副词密集、修辞过满的写法（adverb slide）。
- **提示词残渣泄漏（prompt residue）**：长约束下偶发把指令要求本身写进正文（如直白写出“按限定口径/正如要求所述”）。
- **中文侧特征**：欧化“翻译腔”与产品经理/说明文人格并重——常见超长前置定语（“一个由……驱动的、旨在解决……的……”）、“在……方面 / 对于……而言”、生硬被动直译（“被赋予了……的意义 / 由……所驱动”）；极偏爱 `**粗体标签**：` 列表、“一方面……另一方面……”滴水不漏的中立废话；段落间偶发像多条检索摘要直接拼接，缺少自然逻辑承接。

**Gemini 4 系列（Argon / Carbon / Neon / Hydrogen）**
- **官方强调“直答、少对冲、跳陈词”，但实测仍有数千个 tells**：Google 在发布 Gemini 4 Argon 时主打回答更直接、少对冲、少重复、去陈词滥调；但 Graphite（2026-10《AI Tells: Gemini 4 Argon》）实测仍检出 **3,248 个**统计指纹（对比 GPT-6 Astra 3,677 个、Claude Opus 5.5 2,551 个）。
- **旧套话回潮与更重的华丽修饰（Argon）**：Graphite 样本中，Argon 仍高频出现 `"fast-paced world"`（**332 次**，同期 Astra 为 0 次、Opus 5.5 仅 1 次）；华丽文风得分约达人类基线的 **2.9 倍**，高于 Astra 与 Opus 5.5；英文破折号多于 Astra，但仍低于人类基线。
- **子模型分工带来的差异化“顾问报告体”痕迹**：
  - **Argon**（早期均衡旗舰）：信息密度高，但长文仍易回落到旧式开场套话、比喻润色与“一方面/另一方面”均衡腔。
  - **Carbon**（重度推理旗舰）：偏向宏大、穷尽式拆解与说教口吻；中文长文容易无端拔高立意（“从长远战略维度来看”“正如……所揭示的那样”），把单一事实写成长篇立论。
  - **Neon**（多模态与文档分析主力）：典型的**咨询公司/大厂报告体**——逻辑工整但模板感重，偏好“从宏观到微观”“多维视角”“全景式”“深度剖析”“从底层逻辑来看”，以及对称小标题和 `**粗体标签**：` 分点。
  - **Hydrogen**（轻量高速执行）：比前代收敛了夸张修辞，趋向干练短句和要点列表，但容易出现段落切换突兀、省略必要因果衔接，读起来偏干瘪/备忘录化。
- **中英文共同的高发指纹**：
  - **“优等生式均质节奏”（Polished Uniformity）**：指令服从度高、语法无瑕疵，但句式节奏过于平坦、缺乏人类写作的轻重缓急；长上下文后套话与空洞修饰仍会回流。
  - **中文侧四字成语连缀、双重否定与自问自答过渡**：润色总结时爱塞入连缀四字词（“息息相关、相辅相成、重中之重、不言而喻”）、迂回双重否定（“不容忽视 / 并非毫无意义”）、自问自答衔接（“那么……究竟该如何应对？答案就在于……”）以及“这不仅仅是一次 X，更是一场深刻的 Y”。
  - **中文标点与标题惯性**：单句塞入多层信息时中文侧仍易滥用破折号（——）插话、分号（；）硬拼长句，以及 `[口号]：[解释副标题]` 冒号二段式标题。
- 识别时看“咨询报告体 / `**粗体标签**：` + 华丽比喻或空洞副词 + 欧化长定语/被动直译 + 否定对举/自问自答过渡 + 均质节奏”的组合。

> 以上倍数来自 Graphite / Arena / 社区语料分析，样本和口径不同，只作方向性参考；不要拿单个倍数当检测器。

## 五、哪些旧规则不要再用了

2026 年的数据研究认为以下信号不可靠，别为改而改：

- 英文破折号数量：Claude 4.6 偏多，但 Opus 5.5 已下降约 95%；ChatGPT 5.1+、GPT-6 Astra 与 Gemini 3.1 Pro 反而远少于人类，Gemini 4 Argon 亦低于人类基线（中文单句内滥用 `——` 插话仍需按可读性删改）。
- “首先/其次/总之”“这意味着”。
- 设问小标题、序数小标题。
- 句长是否参差。
- 互联网黑话词表（赋能/闭环/抓手）——人类也常用。
- 单个“不是 A，而是 B”出现一次——要看密度和上下文。
- “delve / tapestry / vibrant / myriad”这类旧词表：新版模型已明显减少，满篇这些词反而可能是人在模仿 AI。

## 六、写 PPT 时的删除清单（按这个顺序）

1. 页底“一句话总结/所以……”→ 删；结论放标题。
2. 每页副标题/导语 → 默认删；只有提供定义、范围、对比信息时才留。
3. 章节页议程小字 → 删；章节页只留编号+标题。
4. 结尾“让我们共同期待/未来已来” → 删。
5. “值得注意的是/不难发现/研究表明（无出处）” → 删或补出处。
6. “不是 A 而是 B” → 改成直述；全文最多一次。
7. “对个人/团队/行业”三段 → 只留相关的一层。
8. 自创简称 → 改回官方全称/缩写。
9. 表格/清单 → 先问能不能用一句话或一张图替代。
10. 助手腔/结尾追加任务 → 删。
11. 体面病/对冲词 → 给判断或说明限制。
12. “this matters / 意义拔高 / 咨询报告体空壳（多维视角、全景式、从底层逻辑来看、fast-paced world）” → 换成具体影响、数字或边界。
13. `**粗体标签**：` 领起、无语法依据的随手引号/英文普通词大写、双形容词反复修饰单名词、华丽比喻与空洞副词堆砌（incredibly/profoundly/meticulously）→ 直接写主语动词，删掉伪强调。
14. 欧化翻译腔（超长前置定语、“在……方面/对于……而言”、生硬被动直译）与提示词残渣 → 按地道语序拆成主谓宾直述，删掉泄露到正文的指令口径。

## 七、评审时的判断方法

- 先看**成组出现**：翻案腔 + 提示语冒号 + 页底总结 + 三段式，多项同时出现才像模型稿。
- 再看**信息密度**：删掉一句话，是否少知道一个事实？不少 = 删。
- 最后看**是否像讲者本人**：这句话你会当众说吗？不会 = 改。
- 不要用“AI 检测器”评分当标准；检测器本身常误判。用“信息/语气/结构”三条人工判断。
- 不要给文本贴模型标签；同一段文字可能经过多人、多模型修改。只评价文本，不评价来源。

## 来源

- 知乎《被说「一看就是 AI 写的」? 按这 11 个信号改稿》：https://zhuanlan.zhihu.com/p/2101023467726435635
- InfoQ《当 AI 开始参与写作：GPT-5.6 的能力、套路与表达边界》：https://xie.infoq.cn/article/48ab91426184bee52a1d2aeb3
- 洛谷《GPT 味特征清单》：https://www.luogu.me/article/oxdzgmn8
- 小红书《模型都 5.6 了，开头还在“我突然意识到”》：https://www.xiaohongshu.com/discovery/item/6a5091320000000007024cd5
- Qiui《一眼 AI：中文文案为什么总爱强行深刻》：https://blog.qiui.net/posts/2026-08-09-ai-writing-style/
- GitHub anti-vibe-writing《中文 AI 味：要删的痕迹》：https://github.com/weijt606/anti-vibe-writing
- Parse《ChatGPT writing style by model version》：https://parse.gl/research/chatgpt-writing-style-by-model-version
- 钛媒体《DeepSeek 式的 AI 味，越来越让人受不了了》：https://www.tmtpost.com/7611506.html
- 今日头条《实测 deepseek-v4.1-flash-1017：写作能力全面倒退》：https://m.toutiao.com/article/7700098913105216029/
- LINUX DO《deepseek4 全家对「不是而是」的句型已经达到了癫狂的地步了吗》：https://linux.do/t/topic/2686094
- 知乎《Claude Opus 5.5 生成的文本依然散发着 AI 味》：https://zhuanlan.zhihu.com/p/2089211357996569540
- 至顶网《Opus 5.5 总爱说 "this matters"——AI 写作痕迹研究》：https://www.zhiding.cn/models/2026/1010/3201538.shtml
- 鲸云网《Claude Opus 5.5 狂删 AI 味：破折号用量暴降 95%》：https://jingyunpro.com/ai-damoxing/4091.html
- Wikipedia《Signs of AI writing》：https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing
- Forbes《The 15 New Giveaway Signs Of AI-Generated Content》（2026-02）：https://www.forbes.com/sites/jodiecook/2026/02/03/the-15-new-giveaway-signs-of-ai-generated-content-in-february-2026/
- LINUX DO《收集帖：现收集 GPT5.6 的语言风格和惯用语》：https://linux.do/t/topic/2731100
- InfoQ《Grok 4.5 自然对话实测：如何判断 AI 回答是否存在明显机器味？》（22/50 机器味样本）：https://xie.infoq.cn/article/0177810c7893bc33d2ee8b546
- Graphite《AI Tells》：https://graphite.io/five-percent/research/ai-tells
- Graphite《AI Tells: Opus 5.5 Update》：https://graphite.io/research/ai-tells-opus-5-5-update
- arXiv:2610.11355《Writing for the Reviewer: Defensive Writing in GPT Models》：https://arxiv.org/abs/2610.11355
- 知乎《OpenAI 自己开始“反 AI 味”了！这份 GPT-6 官方去 AI 指南》：https://zhuanlan.zhihu.com/p/2081711802333906808
- 微信《OpenAI 官方文档第一次点名“AI 味”：delve、leverage……》：http://mp.weixin.qq.com/s?__biz=Mzk4ODgyMTAyNw==&mid=2247484958&idx=1&sn=a66da858093b34132cf62ef17e131a4d
- Forbes JAPAN《ChatGPT 最新モデル Terra6.1 の実力》：https://forbesjapan.com/articles/detail/107631/page3
- NovelThread《GPT-6.1 Terra 写作实测》：https://novelthread.app/zh/blog/gpt-6-1-terra-novel-writing-benchmark/
- 微博《GPT-6.1 Terra 使用体验》：https://weibo.com/2/detail/5358602212869525
- TechAmerica《Claude Opus 5.5 and GPT-6 Astra Still Have Distinct AI Writing Tells》：https://techamerica.ai/artificial-intelligence/g-tells-opus-5-5-astra-graphite-study
- Graphite《AI Tells》与《AI Tells: Gemini 4 Argon》（2026-10，graphite.io，含 Gemini 3.1 Pro 与 Gemini 4 Argon 的 tells 计数、mannered prose、em dash 与 “fast-paced world” 统计）
- Google Blog Gemini 4 系列发布说明（blog.google，Argon / Carbon / Neon / Hydrogen 定位与写作风格调优说明）
- EQ-Bench Creative / Longform Writing Slop 指标（eqbench.com）
- Reddit（r/Bard / r/GeminiAI / r/WritingWithAI）关于 Gemini 2.5 / 3 / 3.1 Pro 与 Gemini 4 写作习惯（双形容词、随手引号/大写、提示词残渣、长上下文副词滑坡）的社区实测讨论
