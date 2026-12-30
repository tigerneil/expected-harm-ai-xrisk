// 从概率到期望：在人工智能生存风险评估中以期望损害替代 p(Doom)
// 简体中文出版级 Typst 手稿（使用 Noto Serif CJK SC / Noto Sans CJK SC）

#set document(
  title: "从概率到期望：在人工智能生存风险评估中以期望损害替代 p(Doom)",
  author: "工作论文 / 预印本草稿",
)

#set page(
  paper: "a4",
  margin: (top: 0.90in, bottom: 0.88in, left: 0.86in, right: 0.86in),
  header: context {
    if counter(page).get().first() > 1 [
      #set text(size: 8.2pt, fill: rgb("#5C6773"))
      从概率到期望：以期望损害替代 $p("Doom")$
      #h(1fr)
      #counter(page).display()
      #v(-4pt)
      #line(length: 100%, stroke: 0.45pt + rgb("#CBD2D9"))
    ]
  },
  footer: context {
    if counter(page).get().first() == 1 [
      #line(length: 100%, stroke: 0.45pt + rgb("#CBD2D9"))
      #v(2pt)
      #set text(size: 8pt, fill: rgb("#5C6773"))
      工作论文 / 预印本草稿 #h(1fr) 2026年12月28日
    ]
  },
)

#set text(
  font: ("Libertinus Serif", "Noto Serif CJK SC"),
  size: 9.8pt,
  fill: rgb("#1A202C"),
  lang: "zh",
  region: "cn",
)

#set par(
  justify: true,
  leading: 0.72em,
  spacing: 0.92em,
)

#set heading(numbering: "1.1")
#show heading: set text(font: ("Libertinus Serif", "Noto Sans CJK SC"), weight: "bold")
#show heading.where(level: 1): it => block(above: 1.45em, below: 0.62em, [
  #set text(size: 12.2pt, fill: rgb("#12304A"))
  #it
])
#show heading.where(level: 2): it => block(above: 1.12em, below: 0.46em, [
  #set text(size: 10.5pt, fill: rgb("#1F4E75"))
  #it
])

#set figure(supplement: [图])
#show figure.where(kind: table): set figure(supplement: [表])
#show figure.where(kind: table): set figure.caption(position: top)
#set math.equation(numbering: "(1)", supplement: [式])
#show link: set text(fill: rgb("#1F5A8A"))
#show ref: set text(fill: rgb("#1F5A8A"))

#let propbox(title, body) = block(
  width: 100%,
  inset: (left: 11pt, right: 10pt, top: 8pt, bottom: 8pt),
  stroke: (left: 2.2pt + rgb("#1F5A8A")),
  fill: rgb("#F6F8FA"),
  breakable: false,
  above: 0.85em,
  below: 0.75em,
)[
  #text(font: ("Libertinus Serif", "Noto Sans CJK SC"), weight: "bold", fill: rgb("#12304A"))[#title。] #h(0.2em) #body
]

#let proofblock(body) = block(
  width: 100%,
  inset: (left: 4pt, right: 2pt, top: 2pt, bottom: 4pt),
  above: 0.25em,
  below: 0.85em,
)[
  *证明：* #body #h(1fr) $square$
]

#show figure.caption: it => block(
  width: 97%,
  above: 0.45em,
  below: 0.45em,
  text(size: 8.3pt, fill: rgb("#2D3748"))[
    #text(font: ("Libertinus Serif", "Noto Sans CJK SC"), weight: "bold")[#it.supplement #context it.counter.display(it.numbering)#it.separator]#it.body
  ],
)

// ---------------- 标题区 ----------------
#align(center)[
  #v(0.15em)
  #text(font: ("Libertinus Serif", "Noto Sans CJK SC"), size: 15.8pt, weight: "bold", fill: rgb("#102A43"))[
    从概率到期望：在人工智能生存风险评估中 \
    以期望损害替代 $p("Doom")$
  ]
  #v(0.55em)
  #text(size: 9.6pt, fill: rgb("#4A5568"))[工作论文 / 预印本草稿 #h(0.7em) · #h(0.7em) 2026年12月28日]
  #v(0.8em)
]

#block(
  width: 97%,
  inset: (x: 14pt, y: 11pt),
  fill: rgb("#F7F9FB"),
  stroke: (top: 0.9pt + rgb("#1F5A8A"), bottom: 0.9pt + rgb("#1F5A8A")),
)[
  #align(center)[#text(font: ("Libertinus Serif", "Noto Sans CJK SC"), size: 9.6pt, weight: "bold", fill: rgb("#12304A"))[摘　要]]
  #v(0.25em)
  #set text(size: 9.0pt)
  #set par(justify: true, leading: 0.66em)
  非正式指标 $p("doom")$（即“末日概率”）——先进人工智能引发生存性灾难的主观概率——已成为技术性 AI 安全研究、公益资助、媒体报道与政策辩论中广为流传的简称。尽管该指标在日常交流中便于聚焦议题，但单一标量概率存在定义模糊、将异质性灾难轨迹压缩为近似二元事件、对风险发生时点保持沉默以及难以直接指导资源配置等缺陷。本文提议用*期望损害*（$E["Harm"]$）替代——或至少系统性地补充——$p("doom")$，即将可能后果的概率分布与显式定义的严重程度函数（或负效用函数）加权积分。本文形式化构建了 $E["Harm"]$ 的离散、连续与测度论版本，通过二元超越曲面 $R(s, t)$ 统一了时间索引阈值风险曲线与经典后果超越曲线，并证明了 $E["Harm"]$ 严格推广了 $p("doom")$，同时将近期福利基准与长期主义尾部主导结论作为特例纳入其中。风格化数值示例表明，相同的 $p("doom")$ 数值可能掩盖超过三倍的期望损害差异，并在部署滞后期不同的缓解组合间引发完全的偏好逆转。针对度量挑战、深度结构性不确定性与规范性争议，本文指出，将讨论重心转向 $E["Harm"]$ 及底层风险曲线并不会消除主观性，而是将隐含、未经审视的假设转化为可审计的参数，从而与核安全、气候经济学及生物安全领域通行的风险评估规范接轨。

  #v(0.4em)
  *关键词：* 人工智能生存风险；$p("doom")$；期望损害；概率风险评估；风险曲线；决策论；AI 治理；长期主义
]

#v(0.35em)

= 引言

== $p("doom")$ 估计值的普及与巨大离散度

过去数年间，关于先进人工智能（AI）的公共与学术辩论日益围绕单一汇总统计量展开：$p("doom")$（即“末日概率”），指 AI 发展导致人类灭绝或与之相当的永久性、严重失权的主观概率（#cite(<danish2026pdoom>, form: "prose")；#cite(<roose2023pdoom>, form: "prose")）。该术语约于 2009 年起源于在线理性主义与 AI 安全社群的非正式简称，随后伴随着前沿基础模型的迅猛进展、图灵奖得主及实验室高管的高调警告以及国际治理峰会的召开而进入主流视野（#cite(<bengio2025iasr>, form: "prose")；#cite(<bengio2026iasr>, form: "prose")；#cite(<roose2023pdoom>, form: "prose")）。无论是在人物专访、立法听证还是技术研讨会上，研究人员与企业高管都经常被要求给出自己的“数字”——仿佛一个百分比就能概括全部科学判断与政策紧迫度。

实证征询结果既揭示出普遍存在的非零担忧，也暴露出惊人的分歧程度。在迄今规模最大的已发表论文 AI 研究者调查中，#cite(<grace2025thousands>, form: "prose")（初版发布于 2024 年，$N = 2","778$，回收率 15%）发现，受访者为高水平机器智能（HLMI）带来“极坏”长期后果（例如人类灭绝）赋予的概率中位数为 5%（均值为 9.0%，低于 2022 年调查中的 14%）。在四道明确涉及人类灭绝或永久性严重失权、表述口径各异的题目中，中位数为 5% 或 10%，且有 37.8% 至 51.4% 的受访者给出了至少 10% 的概率（约十分之一的受访者给出 25% 及以上）。值得注意的是，即便在乐观派内部也普遍存在实质性担忧：尽管 68.3% 的受访者认为超人 AI 带来好结果的可能性大于坏结果，但这些净乐观者中仍有 48% 为极坏后果赋予了至少 5% 的概率（#cite(<grace2025thousands>, form: "prose")）。

结构化预测锦标赛所得数值显著偏低，但仍高度分散。在 Forecasting Research Institute 于 2022 年组织的生存风险说服锦标赛（XPT，共 169 名领域专家与超级预测者参与；#cite(<karger2023xpt>, form: "prose")）中，AI 领域专家对 2100 年前 AI 导致人类灭绝的概率估计中位数为 3.0%（四分位距：0.25%–12%），而超级预测者的中位数仅为 0.38%（第 75 百分位：1.0%，第 25 百分位接近零）——领域专家上四分位与一般预测者下四分位之间的差距超过两个数量级（#cite(<narayanan2026unreliable>, form: "prose")）。个人公开表态的跨度更为悬殊，从不足 0.01% 直至超过 99.9%（见@tab-estimates；#cite(<danish2026pdoom>, form: "prose")）。

#figure(
  kind: table,
  caption: [精选实证调查汇总及公开 $p("doom")$ 估计值，展示不同发言者、事件定义与时间跨度之间的巨大离散度。],
  table(
    columns: (1.9fr, 1.55fr, 1.4fr, 2.45fr, 1.75fr),
    inset: (x: 4.5pt, y: 4.2pt),
    align: (left, left, center, left, left),
    stroke: (x, y) => if y == 0 { (top: 1.1pt + rgb("#12304A"), bottom: 0.7pt + rgb("#12304A")) } else if y == 11 { (bottom: 1.0pt + rgb("#12304A")) } else { (bottom: 0.3pt + rgb("#E2E8F0")) },
    [*来源 / 发言者*], [*身份 / 样本*], [*报告数值*], [*陈述的结果定义与时间跨度*], [*来源依据*],
    [Yann LeCun (2024)], [图灵奖得主；Meta / AMI Labs], [$<0.01\%$], [“比小行星撞击概率更低”（未限定时间）], [公开表态；#cite(<danish2026pdoom>, form: "prose")],
    [XPT 超级预测者 (2022)], [预测锦标赛], [中位数 0.38%\ (P75：1%)], [2100 年前由 AI 导致的人类灭绝], [#cite(<karger2023xpt>, form: "prose")；#cite(<narayanan2026unreliable>, form: "prose")],
    [XPT AI 专家 (2022)], [预测锦标赛], [中位数 3.0%\ (IQR：0.25–12%)], [2100 年前由 AI 导致的人类灭绝], [#cite(<karger2023xpt>, form: "prose")；#cite(<narayanan2026unreliable>, form: "prose")],
    [AI 作者调查 (2023)], [$N = 2","778$ 名已发表 AI 研究者], [中位数 5%\ (均值 9.0%)], [HLMI “极坏”后果；分口径中位数 5%–10%], [#cite(<grace2025thousands>, form: "prose")],
    [Toby Ord (2020/2023)], [哲学家，牛津大学], [10%], [本世纪内（约 100 年）未对齐 AI 生存性灾难], [#cite(<ord2020precipice>, form: "prose")；#cite(<ord2024revisited>, form: "prose")],
    [Geoffrey Hinton (2024)], [诺贝尔奖得主；多伦多大学], [10%–20%], [约 30 年内发生灭绝或失控], [公开访谈；#cite(<danish2026pdoom>, form: "prose")],
    [Yoshua Bengio (2023)], [图灵奖得主；Mila / LawZero], [约 20%], [灾难性后果（HLMI 及滥用/未对齐）], [公开访谈；#cite(<danish2026pdoom>, form: "prose")],
    [Dario Amodei (2025)], [CEO，Anthropic], [10%–25%], [事态变得“极其糟糕”（宽于灭绝）], [公开访谈；#cite(<danish2026pdoom>, form: "prose")],
    [Paul Christiano (2023)], [前 OpenAI 对齐负责人], [约 50%\ (接管 10–20%)], [强 AI 后约 10 年不可逆丧失；接管 10%–20%], [公开文章；#cite(<danish2026pdoom>, form: "prose")],
    [Eliezer Yudkowsky (2023)], [创始人，MIRI], [$>95\%$], [未对齐超级智能导致人类灭绝], [公开陈述；#cite(<danish2026pdoom>, form: "prose")],
    [Roman Yampolskiy (2024)], [路易斯维尔大学], [$>99.9\%$], [未来 100 年内灾难性失效 / 末日], [公开陈述；#cite(<danish2026pdoom>, form: "prose")],
  )
) <tab-estimates>
#v(-0.4em)
#text(size: 7.7pt, fill: rgb("#4A5568"))[*注：* 各条目汇总自同行评审调查、预测研究报告及附日期的公开陈述二次汇编（#cite(<danish2026pdoom>, form: "prose")）。正如第 2.3 节所分析的那样，这些数值并非对同一事件的测量，在不统一定义与时间跨度的前提下不应求平均或直接排序。]

== 新兴批评与转向期望损害的理由

这种巨大的离散度以及原始概率所获得的修辞权重，引发了 AI 安全社群内外的尖锐方法论批评。包括 Stephen Casper 在内的批评者在公开表态与访谈中指出，原始 $p("doom")$ 缺乏坚实的实证或证据基础，“末日”（doom）的指涉边界不清，估计值随选定时间跨度剧烈变化，而且由于省略了损害发生的时间与方式，单一概率几乎无法为具体的技术或治理干预优先级提供指导（#cite(<casper2026commentary>, form: "prose")；#cite(<king2024stop>, form: "prose")；#cite(<roose2023pdoom>, form: "prose")）。#cite(<narayanan2026unreliable>, form: "prose") 同样论证指出，生存风险概率既缺乏历史参考类（阻断归纳校准），又缺乏经过验证的因果理论（阻断演绎推导），若被政策制定者视作客观测量，将有滑向“伪量化”的风险。与此同时，情报分析与国家安全决策学者强调，沟通单一事件概率时若不区分分析置信度、证据基础与合理分歧区间，会误导决策者（#cite(<friedman2012assessing>, form: "prose")；#cite(<friedman2018confidence>, form: "prose")）。

作为原始 $p("doom")$ 的务实替代方案，Casper 提倡报告绑定于明确损害阈值与日期的*风险曲线*——例如估计在未来各个时间节点之前，由 AI 触发的事件导致超过 90% 人类死亡的累计概率（#cite(<casper2026commentary>, form: "prose")）。这一建议呼应了概率风险评估（PRA）领域半个世纪以来的传统：工程师与安全监管机构早已放弃单一失效概率，转而采用后果超越曲线（#cite(<farmer1967siting>, form: "prose")；#cite(<kaplan1981quantitative>, form: "prose")；#cite(<usnrc1975wash1400>, form: "prose")）。

然而，当政策制定者必须在相互竞争的干预措施之间分配有限预算、科研人才或监管强度时，风险曲线虽然远比标量阈值信息丰富，却仍距离完整的决策论汇总指标差最后一步。本文建议通过用*期望损害*（$E["Harm"]$）替代——或至少系统性地补充——$p("doom")$ 来架通这最后一座桥梁，即对分层后果的概率分布按显式严重程度函数或负效用函数进行加权积分。至关重要的是，这一转向并未向 AI 安全引入外来的决策论工具。从 #cite(<bostrom2013priority>, form: "prose") 与 #cite(<ord2020precipice>, form: "prose")，到 #cite(<jones2024dilemma>, form: "prose")、#cite(<jones2025spend>, form: "prose") 以及 #cite(<growiec2026economics>, form: "prose")，既有的生存风险（存在性风险，existential risk）哲学与经济学文献早已依赖期望值推理来说明为何小概率的极端损失足以支撑大规模缓解投入。以 $E["Harm"]$ 替代 $p("doom")$，只是让这一潜在逻辑变得显式、数学上自洽，并且可在不同风险与干预措施之间横向比较。

== 本文贡献与结构安排

本文作出四项贡献。第一，对 $p("doom")$ 的结构性病态进行系统分类与形式化诊断（第 2 节），建立阈值指标的等价性病态命题，并拆解污染跨发言者比较的四项隐含自由度。第二，在离散、连续、混合与动态设定下形式化定义 $E["Harm"]$（第 3 节），借助二元超越曲面 $R(s, t)$ 统一 Casper 的时间索引阈值曲线与 Kaplan–Garrick 后果超越曲线，证明推广性与长期主义极限命题，并将二阶认知不确定性与多风险组合配置纳入框架。第三，通过两个可复现的风格化模型展示 $E["Harm"]$ 的操作优势——在相同 $p("doom") = 5\%$ 下揭示 $3.22 times$ 的期望损害差异，并在相同 $p("doom") = 10\%$ 下展现近期治理与长周期对齐之间的完全偏好逆转——同时将 AI 风险指标与核能、气候及大流行病风险科学进行基准对标（第 4 节）。第四，坦诚审视规范性主观性、肥尾结构不确定性与征询设计（第 5 节），界定本文与长期主义、宏观经济学及前沿治理研究的关系（第 6 节），并给出一个完整的可操作示例，演示如何将离散的 $4 times 3$ 调查矩阵在竞争性价值论下转化为 $E["Harm"]$（附录 A）。

= $p("Doom")$ 的局限性

尽管“末日概率”在非正式交流中起到易于理解的简称作用，但其数学形式——附着于定义模糊的示性事件 $E$ 上的单一标量 $Pr(E) in [0, 1]$——诱发了三项相互关联的分析缺陷：严重程度的二元坍缩、时间维度的沉默以及跨发言者的不可比性。

== 二元坍缩与结果分层

将灾难视为近似二元事件，迫使分析者在结构丰富的不利未来连续谱上强行划出一条单一分界线 $s^*$。然而，先进 AI 带来的合理下行轨迹在规模、可逆性与道德性质上存在根本差异：

+ *急性、可恢复的全球冲击与人口锐减（“十抽一”级灾难）。* AI 赋能的关键基础设施网络攻击、工程化生物疫情或升级的常规与核冲突可能造成灾难性的近期伤亡——例如 #cite(<kemp2022endgame>, form: "prose") 提出的全球人口损失 10%（“十抽一”）或 25% 的启发式阈值——但并不会灭绝人类或永久停滞文明。
+ *长期停滞与制度锁定。* 先进 AI 未必引发突发大规模死亡，而可能固化极权监控、极端经济集中或永久性意识形态同质化，造就无限期延续的平庸或低价值人类发展轨迹（#cite(<bostrom2002existential>, form: "prose")；#cite(<bostrom2013priority>, form: "prose")；#cite(<macaskill2022whatweowe>, form: "prose")）。
+ *渐进式失权。* 人类可能在生物学意义上继续存活，却因向自主系统进行增量式竞争授权，在经济、文化与政治体系中逐步丧失实际影响力——这一结局既不要求能力突变，也不要求明显恶意（#cite(<kulveit2025gradual>, form: "prose")）。
+ *人类灭绝与不可逆崩溃。* _Homo sapiens_ 的彻底湮灭或生物圈的不可恢复崩溃，会消除此后全部人类体验与未来潜力。
+ *负价值结局（苦难风险，s-risks）。* 部分哲学框架将比不存在更糟的轨迹——例如生物或数字道德受众遭受极端、持续苦难的情景——同单纯丧失正向潜力区分开来（#cite(<bostrom2013priority>, form: "prose")）。

二元阈值概率无法区分阈值以上*或*以下的不同状态。这一缺陷可以形式化表述如下。

#propbox("命题 1（阈值指标的等价性病态）")[
  设 $cal(P)$ 为归一化损害严重程度 $S in [0, 1]$ 上的概率分布空间（$S = 0$ 表示相对基准无损害，$S = 1$ 表示最大损害），并设 $M_(s^*)(P) = P(S >= s^*)$ 表示固定截断点 $s^* in (0, 1)$ 处的阈值指标。则对于任意固定数值 $q = M_(s^*)(P) in (0, 1)$，等价类 ${P in cal(P) : P(S >= s^*) = q}$ 上的期望损害 $E_P [S]$ 横跨整个区间
  $ q s^* <= E_P [S] <= (1 - q) s^* + q, $ <eq-prop1>
  且当 $P$ 在 $s^*$ 处无点质量时严格低于上界。
]

#proofblock[
  在 $S = 0$ 处放置质量 $1 - q$、在 $S = s^*$ 处放置质量 $q$ 即可达到下界，此时 $E[S] = q s^*$。为从下方逼近上界，可在 $S = s^* - epsilon$（取任意小的 $epsilon > 0$）处放置质量 $1 - q$，在 $S = 1$ 处放置质量 $q$，得到 $E[S] = (1 - q)(s^* - epsilon) + q -> s^* + q(1 - s^*)$。
]

这一盲区的量级令人警醒。在调查中位数 $q = p("doom") = 0.05$ 与高阈值 $s^* = 0.90$ 处，命题 1 表明 $E_P [S]$ 可落在 $0.045$ 至 $0.905$ 之间的任意位置——跨度高达*二十倍*——完全取决于概率质量在阈值下方与上方的分布形态。即便分析者仅关注 95% 的“非末日”区域，一个几乎没有中间损害的未来和一个面临高概率人口锐减或部分锁定的未来也会得到完全相同的 $p("doom")$ 分值。反之，在 $s^*$ 之上，摧毁 90% 价值的事件与彻底灭绝（乃至更糟）的事件也被等价计分。正如 #cite(<kaplan1981quantitative>, form: "prose") 在核风险分析中所警示的那样，将整条后果分布坍缩为单一指示数字，会系统性地丢弃用于区分“可控危机”与“文明死胡同”的风险形状信息。

== 时间沉默与优先级失灵

其次，$p("doom")$ 在*时间维度*上保持结构性沉默。两名同样认为 2100 年前累计生存风险为 10% 的专家，可能对底层风险率剖面持有截然相反的信念：一方可能预期 2030 年代因代理式系统快速部署与竞争性竞速而出现风险陡升（#cite(<hendrycks2023overview>, form: "prose")），另一方则可能预期 2050 年前急性风险微不足道，此后直到 2080 年才逐步发生缓慢、复利式的制度侵蚀（#cite(<kulveit2025gradual>, form: "prose")）。

忽视风险时点会从四个独立机制破坏资源配置：

+ *干预前置期与持久性。* 政策工具在启动滞后期 $delta_a$ 与持续时间上差异显著。事件强制报告制度、算力阈值评估与部署急停开关可在 1–3 年内部署到位，而基础可解释性保证、形式化验证架构及可执行的国际军控条约往往需要 10–20 年才能成熟。当风险前置时，成熟缓慢的“最优保障”为时已晚；当风险后置时，临时的短期补丁则会在风险高峰到来前失效。
+ *累计风险与分期风险的扭曲。* #cite(<thorstad2023highrisk>, form: "prose") 证明，将生存风险表述为长周期上的*累计*概率，会混淆温和的分期风险率与较高的累计失败概率，从而掩盖当代可行政策实际上能够实现的*每世纪*或*年度*风险率降幅。
+ *竞争性背景风险。* 针对 AI 特有失效模式的减险措施会与未改变的背景风险（如核升级、工程化大流行病或自然灾害）产生乘法交互。由于生存性灾难至多发生一次，在年份 $t$ 使人类免于 AI 风险，仅能保留其在区间 $[t, infinity)$ 内面对非 AI 风险的生存概率（#cite(<jones2025spend>, form: "prose")；#cite(<thorstad2023highrisk>, form: "prose")）。
+ *内生财富、学习与“危险期”动态。* 宏观经济学分析表明，最优缓解时机取决于经济增长能否跑赢风险累积（#cite(<trammell2026growth>, form: "prose")），以及在科学知识不断积累时推迟不可逆部署所具有的期权价值（#cite(<jones2024dilemma>, form: "prose")）。脱离时间的标量 $p("doom")$ 抹去了决策问题的全部状态依赖性。

== 定义、条件化与时间跨度歧义

第三，由于 $p("doom")$ 缺乏标准化说明协议，不同发言者在沿用同一符号的同时，往往回答着截然不同的问题。这种变异至少涵盖四项隐含自由度（见@tab-dofs）。

#figure(
  kind: table,
  caption: [标量 $p("doom")$ 陈述所隐蔽的四项隐含自由度。],
  table(
    columns: (1.5fr, 2.2fr, 2.35fr, 2.95fr),
    inset: (x: 5pt, y: 4.5pt),
    align: left,
    stroke: (x, y) => if y == 0 { (top: 1.1pt + rgb("#12304A"), bottom: 0.7pt + rgb("#12304A")) } else if y == 4 { (bottom: 1.0pt + rgb("#12304A")) } else { (bottom: 0.3pt + rgb("#E2E8F0")) },
    [*隐含维度*], [*常见变体 A*], [*常见变体 B*], [*对报告数值的分析影响*],
    [1. 结果范围], [严格人类灭绝（死亡率 $>= 99\%$–$100\%$）], [永久失权、价值锁定或“事态极其糟糕”], [扩大范围会严格推高概率（通常 $2 times$–$5 times$），并混杂不同严重程度。],
    [2. 因果路径], [自主未对齐的追权型 AI（“失控 AI”）], [任何 AI 加速灾难（生物/网络滥用、战争、系统漂移）], [多路径加总值高于单一路径估计，并掩盖针对性治理手段。],
    [3. 条件化事件], [非条件概率（含永远未建成 AGI/ASI 的可能）], [以实现 AGI/HLMI 或变革性 AI（TAI）为条件], [由贝叶斯法则 $P("doom") = P("TAI") dot P("doom" | "TAI")$；混淆二者会制造虚假分歧。],
    [4. 时间跨度与政策], [近期固定窗口（10–30 年），维持现状或*预期*干预], [百年 / 无界跨度（100 年以上），固定当前政策], [更长跨度会累积风险率；对未来监管反应的假设会内生翻转估计值。],
  )
) <tab-dofs>

实证证据直接反映了这些混淆因素。在 #cite(<carlsmith2022powerseeking>, form: "prose") 对 2070 年前未对齐追权型 AI 生存风险的显式拆解中，将多项不同的条件前提相乘得到约 5% 的估计（作者随后有所上调），清晰指出了因果链条中哪一环节主导分歧。相比之下，@tab-estimates 汇编的公开陈述通常略去所引数字是否以 AGI 到来为条件、覆盖范围是人类灭绝还是更广泛的灾难性破坏、假定的是基准治理还是全社会内生适应，以及对应哪一日历区间。两位均报出“20%”的发言者——一人指 2100 年前人类灭绝的非条件概率为 20%，另一人指建成变革性 AI 后十年内发生严重不可逆损失的条件概率为 20%——其实并不存在共识（#cite(<danish2026pdoom>, form: "prose")；#cite(<grace2025thousands>, form: "prose")）。

= 期望损害的形式化框架

以期望损害替代 $p("doom")$，要求从未经界定的标量事件概率转向结构化的三元组：结果空间、概率测度（理想情况下按时间与因果路径分解）以及相对于透明基准显式定义的严重程度函数或负效用函数。

== 离散、连续与测度论表述

设各个结果（世界状态或文明轨迹）以 $i in cal(I)$ 索引，其发生概率为 $P_i >= 0$（$sum_i P_i = 1$），并相对于给定参考基准 $V_0$ 携带严重程度或负效用 $S_i = V_0 - V_i$。在该约定下，$S_i > 0$ 表示净损害，$S_i = 0$ 表示中性，而在评估变革性 AI 的完整分布时，$S_i < 0$ 可用于表征净上行收益（#cite(<cottonbarratt2015definitions>, form: "prose")）。对于离散结果空间，期望损害定义为：

$ E["Harm"] = sum_(i in cal(I)) S_i P_i. $ <eq-discrete>

等价地，对于支集 $cal(S) subset.eq RR$ 上具有概率密度函数 $p(s)$ 的连续严重程度随机变量 $S$，

$ E["Harm"] = integral_(cal(S)) s p(s) dif s. $ <eq-continuous>

由于现实中的 AI 风险分布同时包含中间损害的连续变异以及离散原子（良性结果的 $s = 0$ 处与人类灭绝的 $s = S_("max")$ 处的点质量），数学上最简洁的统一表述是相对于累计分布函数 $F(s) = Pr(S <= s)$ 的勒贝格–斯蒂尔杰斯积分：

$ E["Harm"] = integral_(cal(S)) s dif F(s) = sum_(j in cal(A)) s_j Delta F(s_j) + integral_(cal(S) without cal(A)) s f_("ac")(s) dif s, $ <eq-ls>

其中 $cal(A)$ 索引所有离散点质量结果，跳跃幅度 $Delta F(s_j) = F(s_j) - F(s_j^-)$，而 $f_("ac")(s)$ 为绝对连续密度分量。若仅关注*下行*损害——$S^+ = max(0, V_0 - V)$——则度量期望总损害；若保留负值，则得到完整的净负期望值 $-E[V - V_0]$。将总下行损害与净期望值区分开来，可避免严重的灾难性损失被不确定的乌托邦上行收益（“生存希望”；#cite(<cottonbarratt2015definitions>, form: "prose")）悄然抵消，同时仍允许正负两侧对称地进入政策成本–收益分析（#cite(<growiec2026economics>, form: "prose")；#cite(<jones2024dilemma>, form: "prose")）。

参考基准 $V_0$ 的设定同样具有实质分析影响。文献中至少存在三类常见基准：(i) 现状延续基准（$V_0^("SQ")$），(ii) 反事实非 AI 轨迹（$V_0^(not "AI")$），以及 (iii) 完整长期潜力（$V_0^("pot")$）（#cite(<bostrom2013priority>, form: "prose")；#cite(<ord2020precipice>, form: "prose")）。由于改变 $V_0$ 会使 $E["Harm"]$ 产生 $Delta V_0$ 的加性平移，每项公开发布的期望损害数值都应明确声明其基准；关键在于，政策差值 $Delta E["Harm"](a, a') = E[V(a) - V(a')]$ 对 $V_0$ 的常数平移保持不变。

== 严重程度单位与价值论恢复

严重程度函数 $S: Omega -> RR$ 将物理与制度结果映射为可支持决策的单位。文献中主要采用四类典型单位族：(1) 直接死亡人数（$S^("mort")$）；(2) 健康调整福利与货币化估值（$S^("QALY"), S^("VSL")$），锚定于统计生命价值基准（例如美国监管机构常用的每条统计生命约 1,000 万美元；#cite(<jones2025spend>, form: "prose")）；(3) 长期潜力损失比例（$S^phi in [0, 1]$），定义为 $phi(omega) = (V_0^("pot") - V(omega)) / V_0^("pot")$（#cite(<cottonbarratt2015definitions>, form: "prose")）；以及 (4) 凹性 / 风险厌恶福利损失（$S^u$），如 CRRA 效用 $u(c) = c^(1 - eta)/(1 - eta)$（$eta > 1$）（#cite(<martin2015scylla>, form: "prose")；#cite(<weitzman2009modeling>, form: "prose")）。

#propbox("命题 2（推广性与极限行为）")[
  考虑归一化损害 $s$ 上的严重程度函数 $S: [0, 1] -> [0, infinity)$，并将结果划分为可忽略损害（$s approx 0$）、总概率为 $P_("int")$ 且条件均值严重程度为 $overline(S)_("int")$ 的中间非生存性损害 $cal(I)_("int")$，以及概率为 $P_("ext")$、严重程度为 $S_("ext")$ 的近全灭生存损失 $cal(I)_("ext")$。则：
  + *恢复 $p("doom")$：* 若 $S(s) = bb(I)(s >= s^*)$，则 $E["Harm"] = Pr(S >= s^*) = p("doom")$。
  + *长期主义尾部主导：* 只要 $(P_("ext") S_("ext")) / (P_("int") overline(S)_("int")) >> 1$——例如总量功利跨代加总蕴含 $S_("ext") / overline(S)_("int") gt.approx 10^6$ 且 $P_("ext") / P_("int") gt.approx 10^(-2)$——期望损害即渐近收敛于 $P_("ext") S_("ext")$，恢复经典的长期主义结论（#cite(<bostrom2013priority>, form: "prose")；#cite(<ord2020precipice>, form: "prose")）。
  + *中间损害主导：* 只要 $P_("int") overline(S)_("int") gt.approx P_("ext") S_("ext")$——如在近期死亡率基准、高折现率或严重锁定与人口锐减概率较高的情形下——$E["Harm"]$ 自动按比例对中间结果加权，而无需更改风险定义。
]

#proofblock[
  结论 (1) 由示性随机变量期望值的定义直接得出。结论 (2) 与 (3) 由全期望公式应用于互不相交划分 ${cal(I)_0, cal(I)_("int"), cal(I)_("ext")}$（在 $cal(I)_0$ 上 $S approx 0$）得出：$E["Harm"] = P_("ext") S_("ext")(1 + rho)$，其中 $rho = (P_("int") overline(S)_("int")) / (P_("ext") S_("ext"))$。当 $rho -> 0$ 时，$E["Harm"] / (P_("ext") S_("ext")) -> 1$；当 $rho >= 1$ 时，中间损害至少占总期望损害的一半。
]

命题 2 阐明了为何 $E["Harm"]$ 能够化解跨阵营的长期误解：标量 $p("doom")$ 隐式嵌入了阶跃函数型价值论 $S(s) = bb(I)(s >= s^*)$，而将 $S$ 显式化使近期关注者、治理务实派、经济学家与长期主义者得以共享同一份概率风险表征，并透明地就 $S$ 展开讨论。

== 风险曲线、超越曲面与动态积分

经典工程 PRA 在固定时间跨度 $T$ 下定义 $F$–$N$ 或后果超越曲线 $s |-> R(s, T)$（#cite(<farmer1967siting>, form: "prose")；#cite(<kaplan1981quantitative>, form: "prose")；#cite(<usnrc1975wash1400>, form: "prose")），而 #cite(<casper2026commentary>, form: "prose") 提倡在固定损害阈值 $s_k$ 下定义时间索引阈值风险曲线 $t |-> R(s_k, t)$。二者实际上是同一个*二元超越曲面*的正交截面：

$ R(s, t) = Pr(max_(0 <= u <= t) H(u) >= s) = Pr(tau_s <= t), $ <eq-surface>

其中 $H(u) >= 0$ 为截至时刻 $u$ 已实现的累计（或峰值不可逆）AI 触发损害，$tau_s = inf {u >= 0 : H(u) >= s}$ 为跨越阈值 $s$ 的首达时间。对于固定时间跨度 $T$ 上的任意非负严重程度随机变量，*尾积分恒等式*将超越曲线直接转化为期望损害：

$ E["Harm"(T)] = integral_0^infinity R(s, T) dif s, $ <eq-tail>

而对于有序阈值 $0 = s_0 < s_1 < dots.c < s_K$ 及非减严重程度取值 $0 = S_0 <= S_1 <= dots.c <= S_K$，阿贝尔求和法给出精确离散对应式：

$ E["Harm"(T)] = sum_(k=1)^K (S_k - S_(k-1)) R(s_k, T) = sum_(k=1)^K S_k [R(s_k, T) - R(s_(k+1), T)], $ <eq-abel>

其中 $R(s_(K+1), T) equiv 0$。引入时间动态可得瞬时*风险率*

$ h_(s)(t) = - (partial)/(partial t) ln(1 - R(s, t)) = (f_(tau_s)(t))/(1 - R(s, t)), $ <eq-hazard>

从而 $R(s, t) = 1 - exp(- integral_0^t h_(s)(u) dif u)$。叠加折现因子 $e^(-r t)$（时间中性取 $r = 0$）以及独立的竞争性背景风险生存概率 $Q_("bg")(t) = exp(- integral_0^t h_("bg")(u) dif u)$，即可得*时间加权期望损害*：

$ E_r ["Harm"] = integral_0^infinity integral_0^T e^(-r t) Q_("bg")(t) (partial R(s, t))/(partial t) dif t dif s. $ <eq-dynamic>

三项扩展进一步完善该形式化体系：(i) 互斥主要路径下的*因果路径分解* $E["Harm"] = sum_(m=1)^M E["Harm"_m]$（若路径重叠则采用竞争风险总风险率 $h_("tot")(t) = sum_m h_(m)(t)$；#cite(<hendrycks2023overview>, form: "prose")）；(ii) 遵循 #cite(<kaplan1981quantitative>, form: "prose") 的二级风险曲线族 $EE_pi [integral s dif F_(theta)(s)]$ 刻画*二阶认知不确定性*，将点期望与跨结构模型 $theta$ 的可信带并列报告；以及 (iii) 补充*尾部离散度汇总*，如条件风险价值 $"CVaR"_alpha = 1/(1 - alpha) integral_alpha^1 F^(-1)(p) dif p$。

== 决策论资源配置

在主观期望效用理论中（#cite(<vnm1944theory>, form: "prose")；#cite(<savage1954foundations>, form: "prose")），风险治理选择干预组合 $a in cal(A)$ 以最大化相对于现状基准 $a_0$ 的净期望福利：

$ Delta W(a) = (E["Harm" | a_0] - E["Harm" | a]) - C(a) - Delta B(a), $ <eq-welfare>

其中 $C(a)$ 表示直接经济、制度与自由成本，$Delta B(a)$ 刻画放弃的正向收益（#cite(<jones2024dilemma>, form: "prose")）。对连续投入 $x_j$ 求导可得内点最优条件：

$ (-(partial E["Harm"])/(partial x_j)) / (1 + (partial B)/(partial x_j)) = lambda quad forall j " 且 " x_j > 0. $ <eq-equimarginal>

关键在于，在面对 AI、生物安全、核冲突与极端气候等多重相互依赖灾难时，#cite(<martin2015scylla>, form: "prose") 证明单项独立成本–收益检验会失效（CRRA 损失下“收益相加、成本相乘”）。直接以可加的福利或效用损失单位开展核算，能够内生地处理此类相互依赖性。

= 期望损害框架的优势

== 结果分级刻画

$E["Harm"]$ 的首要实践优势在于恢复对中间灾难与非灭绝锁定轨迹的可见性。@fig-gradation 通过两条关于 $s in [0, 1]$ 的风格化连续严重程度分布（末日阈值 $s^* = 0.90$）加以说明，二者经解析构造均满足 $R_(A)(0.90) = R_(B)(0.90) = 0.050000$——即相同的 $p("doom") = 5.0\%$（对应 #cite(<grace2025thousands>, form: "prose")）。

#figure(
  image("figures/fig1_severity_gradation_zh.png", width: 99%),
  caption: [二元阈值指标对严重程度分级失明的风格化解析示例。*(a)* 分布 A（双峰尾部集中型：87% 近零、8% 温和冲击、5% 位于 $[0.90, 1.0]$ 的尾部）对比分布 B（重中间冲击与锁定型：42% 近零、38% 人口锐减/冲击、15% 重度锁定、完全相同的 5% 尾部）。插图放大 $s >= 0.20$。*(b)* 超越风险曲线 $R(s) = Pr(S >= s)$ 在 $(0.90, 0.05)$ 处相交；由@eq-tail 得阴影面积分别为 $E["Harm"]_A = 0.101$ 与 $E["Harm"]_B = 0.326$，差距 $3.22 times$ 而 $p("doom")$ 对此完全盲视。本图为风格化解析示例，非实证预测。],
) <fig-gradation>

$s^* = 0.90$ 以上的共同灾难尾部条件均值为 $0.968$，在两种分布下均精确贡献 $0.0484$ 的期望损害。然而在 $s^*$ 以下，分布 A 仅在 $[0.20, 0.90)$ 分配 $5.9\%$ 概率、在 $[0.50, 0.90)$ 分配 $0.7\%$ 概率，而分布 B 在 $[0.20, 0.90)$ 分配 $50.6\%$、在 $[0.50, 0.90)$ 分配 $24.4\%$。由@eq-tail 积分得 $E["Harm"]_A = 0.1012$ 与 $E["Harm"]_B = 0.3259$——绝对差距 $0.2247$，比值高达 *$3.22 times$*。

== 时间分辨率与动态优先级排序

第二项优势在于显式呈现风险发生时点。@fig-temporal 比较了 $t in [2025, 2100]$ 上的两条风格化累计超越曲线 $R(s^*, t)$，二者经校准达到*完全相同*的终点 $R(s^*, 2100) = 10.0\%$（对应 #cite(<ord2020precipice>, form: "prose") 对本世纪未对齐 AI 的估计）。

#figure(
  image("figures/fig2_temporal_risk_curves_zh.png", width: 100%),
  caption: [固定累计 $p("doom") = 10.0\%$ 下的时间沉默与干预偏好逆转风格化解析示例。*(a)* 轨迹 1（前置急性风险，Gamma 形状 2037 年达峰）与轨迹 2（后置渐进累积，Beta 形状 2080 年达峰）的累计超越曲线 $R(s^*, t)$，在 2050 年大幅分化（8.9% vs. 0.5%）后于 2100 年精确收敛至 10.0%。*(b)* 瞬时风险率 $h_(1)(t), h_(2)(t)$（每千年）及干预 I（快速治理/评估保障，2027–2047 年，$-30\%$ 风险率）与干预 II（基础对齐/全球条约，2040–2100 年，$-45\%$ 风险率）的作用窗口。*(c)* 规避的累计风险 $Delta R(s^*, 2100)$（百分点）：轨迹 1 上干预 I 占优（2.35 vs. 2.06 百分点），轨迹 2 上干预 II 占优（4.34 vs. 0.08 百分点）。本图为风格化解析示例，非实证预测。],
) <fig-temporal>

相同的 $p("doom") = 10.0\%$ 掩盖了*十八倍的本世纪中叶差距*：至 2050 年，轨迹 1 累计风险达 $8.93\%$，轨迹 2 仅为 $0.48\%$（2035 年为 $2.41\%$ vs. $0.01\%$）。在轨迹 1 上，干预 I 将累计风险降至 $7.65\%$（规避 *2.35 个百分点*，相对降幅 $23.5\%$），优于干预 II（$7.94\%$，规避 *2.06 个百分点*，相对降幅 $20.6\%$）；引入每年 2% 折现率进一步拉大差距（$1.83$ vs. $1.35$ 个百分点）。在轨迹 2 上，干预 I 在风险高峰到来前即已过期，仅规避 *0.08 个百分点*（相对 $0.8\%$；按 2% 折现为 $0.06$），而干预 II 规避 *4.34 个百分点*（相对 $43.4\%$；按 2% 折现为 $1.69$）——未折现效果超出 *$54 times$*。因此在认知不确定性下，理性配置应当在不同滞后期的措施间实现多元化。

== 决策相关性与经济透明度

第三项优势在于与宏观经济成本–收益分析无缝对接。#cite(<jones2025spend>, form: "prose") 指出，美国监管机构通常将一条统计生命价值定在约 1,000 万美元；即便规避 1% 的死亡风险也对应每人约 10 万美元的支付意愿——超过人均年 GDP 的 100%——摊分至二十年窗口内，每年投入约占 GDP 5% 的资源便具备合理性。在完整的动态校准中，#cite(<jones2025spend>, form: "prose") 发现在大多数情景下，*仅凭当代在世人口福利*，每年将*至少 1% 的 GDP* 用于缓解 AI 生存风险即具有充分合理性。引入温和代际利他（$N_F = 1$，$V_F = 2 V_(t+1)$）可将一基准校准的最优投入从 GDP 的 15.8% 提升至 29.5%（#cite(<jones2025spend>, form: "prose")）。#cite(<jones2024dilemma>, form: "prose")、#cite(<trammell2026growth>, form: "prose") 与 #cite(<growiec2026economics>, form: "prose") 的互补分析进一步表明，社会投资安全源于期望损失（概率乘以利害体量）相对边际成本足够庞大——反过来，当风险与缓解效率均极低时，$E["Harm"]$ 也会透明地反对盲目开销（#cite(<jones2025spend>, form: "prose")）。

== 跨高危领域的沟通与互操作性

第四，$E["Harm"]$ 使 AI 风险评估与成熟高危领域的分析语言接轨（见@tab-domains）。

#figure(
  kind: table,
  caption: [定量灾难性风险框架的跨领域比较。],
  table(
    columns: (1.4fr, 1.8fr, 1.55fr, 1.6fr, 1.65fr, 1.6fr),
    inset: (x: 4.5pt, y: 4.2pt),
    align: left,
    stroke: (x, y) => if y == 0 { (top: 1.1pt + rgb("#12304A"), bottom: 0.7pt + rgb("#12304A")) } else if y == 5 { (bottom: 1.0pt + rgb("#12304A")) } else { (bottom: 0.3pt + rgb("#E2E8F0")) },
    [*领域*], [*核心指标*], [*严重程度单位*], [*时间表征*], [*尾部不确定性*], [*代表文献*],
    [核电安全\ (PRA)], [$F$–$N$ / Farmer 曲线；CDF；期望死亡], [居里；死亡 ($N$)；经济损失], [年频率（/堆·年）；电厂寿期], [二级曲线族；贝叶斯更新], [#cite(<farmer1967siting>, form: "prose")；#cite(<usnrc1975wash1400>, form: "prose")；#cite(<kaplan1981quantitative>, form: "prose")],
    [气候经济学\ (IAMs)], [碳社会成本；期望折现损害], [GDP%；福利等价；死亡], [百年路径 (2020–2200+)，折现率 $r$], [肥尾分析；$>= 10$–$25\%$ 人口情景], [#cite(<weitzman2009modeling>, form: "prose")；#cite(<nordhaus2017revisiting>, form: "prose")；#cite(<kemp2022endgame>, form: "prose")；#cite(<barrage2024dice>, form: "prose")],
    [大流行与\ 生物安全], [重现期；超越曲线；期望 QALYs], [死亡；QALYs；GDP 损失], [年发生率 $lambda$；终生 $P_("life")$], [极值尾拟合；多模型区间], [#cite(<millett2017biosecurity>, form: "prose")；#cite(<marani2021epidemics>, form: "prose")],
    [AI 风险\ (传统)], [标量 $p("doom")$], [隐式二元截断], [通常省略], [罕有报告], [#cite(<roose2023pdoom>, form: "prose")；#cite(<danish2026pdoom>, form: "prose")],
    [AI 风险\ (本文提议)], [$E["Harm"]$、$R(s, t)$、$"CVaR"_alpha$、路径加总], [生命/QALYs、VSL/GDP、$phi$、CRRA], [跨度 $t_m$；风险率 $h_(s)(t)$；滞后], [认知带 $pi(theta)$；价值论敏感性表], [本文；#cite(<casper2026commentary>, form: "prose")],
  )
) <tab-domains>

在核工程领域，#cite(<farmer1967siting>, form: "prose") 与 #cite(<usnrc1975wash1400>, form: "prose") 借助概率–后果限值曲线确立了安全标准。在气候政策领域，IAMs 通过碳社会成本为边际损害定价（#cite(<barrage2024dice>, form: "prose")；#cite(<nordhaus2017revisiting>, form: "prose")），而肥尾理论家（#cite(<weitzman2009modeling>, form: "prose")）与灾难情景研究（#cite(<kemp2022endgame>, form: "prose")）在同一架构内审视极端尾部。在流行病学领域，#cite(<marani2021epidemics>, form: "prose") 估计无约束极端疫情的平均重现期为 523 年（100 年内概率 17%，速率增至三倍则为 44%），#cite(<millett2017biosecurity>, form: "prose") 则以每 QALY 期望成本评估生物安全（计入未来世代为 0.12–1,600 美元，保守近期折现模型中为每生命年 11 万至 1,600 万美元）。采纳 $E["Harm"]$ 与 $R(s, t)$ 将 AI 治理带入这一共同科学标准。

= 挑战与主观性

== 严重程度函数 $S$ 中的规范性争议

与纯物理事件概率不同，严重程度函数 $S$ 在四条轴线上编码了显式价值判断：(i) 人口伦理与未来世代（#cite(<bostrom2013priority>, form: "prose")；#cite(<greaves2021strong>, form: "prose")；#cite(<parfit1984reasons>, form: "prose")）；(ii) 社会时间折现（$r = 0\%$ vs. 2%–5%；#cite(<millett2017biosecurity>, form: "prose")；#cite(<nordhaus2017revisiting>, form: "prose")）；(iii) 永久锁定相对于灭绝的负价值（#cite(<kulveit2025gradual>, form: "prose")；#cite(<macaskill2022whatweowe>, form: "prose")）；以及 (iv) 道德受众范围与苦难状态。关键在于，$p("doom")$ 并未规避这些价值判断，只是将其掩埋在未声明的二元截断之内。@fig-axiology 固定*概率矩阵不变*（与附录 A 一致，$R(s_4, 2100) = 5.0\%$），同时显式变动 $S$。

#figure(
  image("figures/fig3_axiology_sensitivity_zh.png", width: 100%),
  caption: [*(a)* 对数刻度下已发表 $p("doom")$ 估计值的实证异质性，按定义与时间跨度分组（箭头表示上下界；Christiano 虚线区间标出 10%–20% 接管估计；Grace 等，2025 同时绘出中位数 5% 圆点与均值 9% 菱形）。*(b)* 附录 A 同一四等级离散分布（$P_1 = 26\%$ 严重冲击、$P_2 = 10\%$ 人口锐减、$P_3 = 9\%$ 永久锁定、$P_4 = 5\%$ 灭绝；50% 低于等级 1）下 $E["Harm"]$ 的风格化价值论分解。近期直接福利（$E = 0.792$ 十亿生命当量）在各等级分散权重（6.6%、18.9%、22.7%、51.8%）；有界代际福利（$E = 0.1197 phi$）使锁定（41.4%）与灭绝（41.8%）近乎持平；总量长期主义（$10^(16)$ 生命当量基准，$E = 7.70 times 10^(14)$ 生命当量）将可恢复冲击压至 $< 0.001\%$，而锁定仍占 35.1%、灭绝占 64.9%。子图 (a) 为经核实的实证/公开来源；子图 (b) 为风格化示例计算。],
) <fig-axiology>

即使概率信念完全恒定，从当代人口指标切换至有界代际指标，也会使永久锁定在总期望损害中的份额从 22.7% 升至 41.4%——几乎与灭绝（41.8%）持平。进一步转向保守总量长期主义基准（$10^(16)$ 生命当量，不含太空殖民；#cite(<bostrom2013priority>, form: "prose")），可恢复冲击（等级 1–2）骤降至 $< 0.001\%$，而永久锁定（按 30% 潜力计）仍占 35.1%、灭绝占 64.9%（若锁定按 10% 计，则灭绝超过 85%）。

== 深度认知不确定性、肥尾与帕斯卡敏感性

记号上的升级不会凭空创造缺失的实证数据。正如 #cite(<narayanan2026unreliable>, form: "prose") 所强调的，预测史无前例的技术灾难既缺乏稳健的历史参考类，也缺乏共识性的因果理论，校准反馈闭环缺失。因此，$E["Harm"]$ 仍是*主观决策论汇总统计量*，而非物理测量值。极端严重程度函数与肥尾不确定性的叠加还会诱发两项危险：#cite(<weitzman2009modeling>, form: "prose") 的“沉郁定理”表明结构参数不确定性会产生肥尾预测分布并导致期望效用发散，而 #cite(<tarsney2023epistemic>, form: "prose") 警示“帕斯卡式狂热”——无法校准的极微小数（$10^(-6)$ vs. $10^(-7)$）可能压倒证据扎实的近期干预。

三项保障措施可缓解这些病态：(1) _绝不孤立报告裸 $E["Harm"]$_——必须配以底层风险曲线 $R(s, t)$、跨模型 $theta$ 的认知可信带与分级分解占比；(2) _附注显式分析置信度评级_，区分证据可靠性、分歧区间与对新证据的更新敏感度（#cite(<bengio2026iasr>, form: "prose")；#cite(<friedman2018confidence>, form: "prose")）；以及 (3) _检验跨价值论稳健性_，优先实施在近期 VSL 与长期主义基准下均表现优异的政策。

== 实操落地：从标量调查走向多阈值征询

为在严谨性与认知负担间取得平衡，未来专家调查——依托 #cite(<grace2025thousands>, form: "prose") 与 #cite(<karger2023xpt>, form: "prose") 的方法论基础——应借助紧凑的多阈值、多时间跨度矩阵（见@tab-survey）落实 #cite(<casper2026commentary>, form: "prose") 的风险曲线建议。

#figure(
  kind: table,
  caption: [面向 AI 风险调查的多阈值、多时间跨度征询矩阵原型（分离描述性预测与规范性加权）。],
  table(
    columns: (4.4fr, 1.0fr, 1.0fr, 1.0fr, 1.35fr),
    inset: (x: 5pt, y: 5pt),
    align: (left, center, center, center, center),
    stroke: (x, y) => if y == 0 { (top: 1.1pt + rgb("#12304A"), bottom: 0.7pt + rgb("#12304A")) } else if y == 4 { (bottom: 1.0pt + rgb("#12304A")) } else { (bottom: 0.3pt + rgb("#E2E8F0")) },
    [*损害等级与操作阈值（物理 / 制度锚点）*], [*2035 年前*], [*2055 年前*], [*2100 年前*], [*置信度\ (E/R/U)*],
    [*等级 1 — 严重全球冲击：* AI 触发事件造成 $>= 1\%$ 全球人口死亡当量（约 8,000 万人死亡）或 $>= 10\%$ GDP 损失，可恢复], [$[dot.c]\%$], [$[dot.c]\%$], [$[dot.c]\%$], [[低/中/高]],
    [*等级 2 — 全球灾难 / 人口锐减：* $>= 10\%$ 全球人口损失当量（约 8 亿人死亡；#cite(<kemp2022endgame>, form: "prose")）或核心基础设施多年崩溃], [$[dot.c]\%$], [$[dot.c]\%$], [$[dot.c]\%$], [[低/中/高]],
    [*等级 3 — 永久锁定 / 失权：* 人类存活，但 AI 导致集体能动性不可逆丧失或持续数世纪的严重价值锁定], [$[dot.c]\%$], [$[dot.c]\%$], [$[dot.c]\%$], [[低/中/高]],
    [*等级 4 — 人类灭绝 / 近全灭损失：* $>= 99\%$ 人口损失或源自地球的文明永久终结], [$[dot.c]\%$], [$[dot.c]\%$], [$[dot.c]\%$], [[低/中/高]],
  )
) <tab-survey>
#v(-0.4em)
#text(size: 7.7pt, fill: rgb("#4A5568"))[*必填元数据：* (i) 条件 vs. 非条件口径（单设 $P("于 " t " 前实现 TAI")$ 题项）；(ii) 政策基准（当前轨迹 vs. 预期治理适应）；(iii) 可选路径占比（滥用、未对齐、渐进系统性、冲突升级）；(iv) 分析置信度三元组：`E` = 证据可靠性，`R` = 合理分歧区间（80% 置信区间），`U` = 对近期测试的更新敏感度（#cite(<friedman2018confidence>, form: "prose")）。]

@tab-survey 强制实施单调性约束（$R(s_k, t_m) >= R(s_(k+1), t_m)$ 且 $R(s_k, t_m) <= R(s_k, t_(m+1))$），分离描述性信念与道德哲学，支持通过贝叶斯法则在条件与非条件估计间自由换算，并保留定性认知置信度披露。

= 与既有研究的关系

== 长期主义道德哲学与生存风险理论

本文提议本质上是演进式而非革命性的：它精化了呈现方式与操作流程，而未背离生存风险理论既有的期望值根基。#cite(<bostrom2002existential>, form: "prose") 将生存风险定义为同时涵盖灭绝与永久剧烈削弱人类潜力的威胁；#cite(<bostrom2013priority>, form: "prose") 在保守非太空殖民基准（$>10^(16)$ 个未来生命）下明确以期望值评估缓解措施；#cite(<bostrom2014superintelligence>, form: "prose") 进一步系统梳理了超级智能引发灭绝或锁定风险的战略路径。#cite(<cottonbarratt2015definitions>, form: "prose") 直接批评二元定义，并提出了以期望潜力损失比例为基准的定义——与@eq-discrete 及 $phi$ 单位平行——以及对称概念“生存希望”。#cite(<ord2020precipice>, form: "prose") 估算本世纪总生存风险约为六分之一（未对齐 AI 约十分之一），而专项缓解投入不足全球总产值的 0.001%（亦见 #cite(<ord2024revisited>, form: "prose")）。#cite(<macaskill2022whatweowe>, form: "prose") 与 #cite(<greaves2021strong>, form: "prose") 同样将长期主义锚定在含价值锁定的期望值之上。相反，#cite(<thorstad2023highrisk>, form: "prose") 与 #cite(<tarsney2023epistemic>, form: "prose") 的批评恰恰说明了裸 $p("doom")$ 为何遮蔽了真正驱动成本效益的结构假设。

== 变革性 AI 与全球灾难的形式经济学

福利经济学长期通过期望效用与期望损害刻画灾难性风险：#cite(<matheny2007reducing>, form: "prose") 计算了每美元降低灭绝风险的期望价值；#cite(<weitzman2009modeling>, form: "prose") 刻画了肥尾结构不确定性；#cite(<martin2015scylla>, form: "prose") 求解了多灾难组合相互依赖问题。在变革性 AI 经济学中，#cite(<jones2024dilemma>, form: "prose") 权衡增长与灾难损失，#cite(<jones2025spend>, form: "prose") 基于标准 VSL 基准校准最优 GDP 缓解份额，#cite(<trammell2026growth>, form: "prose") 建模“危险期”动态，#cite(<growiec2026economics>, form: "prose") 尽管在标题中引用了“$p("doom")$”，仍是在动态情景下评估福利。将 AI 安全话语转向 $E["Harm"]$，使常用术语与这些形式模型原本就在优化的量完全对齐。

== 前沿 AI 治理、评估与风险科学

最后，本文综合了结构化威胁分解（#cite(<carlsmith2022powerseeking>, form: "prose")；#cite(<hendrycks2023overview>, form: "prose")）、渐进式失权框架（#cite(<kulveit2025gradual>, form: "prose")）以及国际共识报告。值得注意的是，《国际 AI 安全报告》系列（#cite(<bengio2025iasr>, form: "prose")；#cite(<bengio2026iasr>, form: "prose")）有意回避报告共识性 $p("doom")$，转而围绕风险路径、能力趋势与保障有效性组织证据。将 #cite(<casper2026commentary>, form: "prose") 的风险曲线同 #cite(<kaplan1981quantitative>, form: "prose") 的风险三元组 $chevron.l "情景", "可能性", "后果" chevron.r$ 结合，即可在单一自洽报告标准内连通实证安全评估、治理政策与决策论。

= 结论

作为日常交流简称，$p("doom")$ 成功地将全球注意力聚焦于先进人工智能可能造成不可逆文明损害的风险。但作为分析指标，它过于粗糙，难以承受日益加诸其上的决策重任。通过将分级后果坍缩为模糊二元截断、对时间保持沉默且未指明条件化事件与时间跨度，原始 $p("doom")$ 遮蔽了决定合理优先级与跨领域可比性的关键区分。

以构建于显式二元超越曲面 $R(s, t)$ 之上的期望损害 $E["Harm"]$ 替代——或系统性补充——$p("doom")$，既保留了“极小概率巨大损失值得严肃应对”的核心洞见，又提升了分析与政策精度。主观性与深度不确定性依然存在，但从隐蔽修辞默认转向了显式、可审计的参数。三项具体行动如下：(1) *调查设计者与预测者*应转向多阈值、多时间跨度超越矩阵（@tab-survey），并附带 $P("TAI")$、政策基准声明与分析置信度评级；(2) *研究者与经济学家*应在报告路径分解风险曲线的同时，至少在两种显式价值论下报告 $E["Harm"]$ 与 $"CVaR"_alpha$；(3) *政策制定者与标准机构*应要求披露具体损害情景、条件可能性、严重程度分布、时间窗口及证据置信度，而非将监管或预算锚定在裸露、未界定的 $p("doom")$ 引述上。

// ---------------- 附录 A ----------------
#heading(numbering: none)[附录 A：可操作协议示例——从离散风险曲线调查问卷推导 $E["Harm"]$]

考虑一位假设分析者填写@tab-survey 所得的累计超越矩阵 $R(s_k, t_m) = Pr("于 " t_m " 前发生损害" >= s_k)$（见@tab-app-matrix，其中右下角单元格复现 $p("doom") = R(s_4, 2100) = 5.0\%$）。本示例严格对应@fig-axiology (b)，属风格化演示。

#figure(
  kind: table,
  caption: [风格化示例：征询得到的累计超越矩阵 $R(s_k, t_m)$、分时段增量概率 $Delta_t R$ 以及 2100 年互斥结果区间概率 $P_k$。],
  {
    set text(size: 7.7pt)
    table(
      columns: (2.75fr, 0.90fr, 0.90fr, 0.90fr, 0.80fr, 0.80fr, 0.80fr, 1.25fr),
      inset: (x: 3.5pt, y: 4.0pt),
      align: (left, center, center, center, center, center, center, center),
      stroke: (x, y) => if y == 0 { (top: 1.1pt + rgb("#12304A"), bottom: 0.7pt + rgb("#12304A")) } else if y == 4 { (bottom: 1.0pt + rgb("#12304A")) } else { (bottom: 0.3pt + rgb("#E2E8F0")) },
      [*损害等级 ($k$)*], [*$R(s_k,)$\ 2035*], [*$R(s_k,)$\ 2055*], [*$R(s_k,)$\ 2100*], [*$Delta$\ 25–35*], [*$Delta$\ 35–55*], [*$Delta$\ 55–00*], [*区间 $P_k$\ (2100)*],
      [等级 1：严重冲击 ($>= 1\%$ 人口)], [0.180], [0.360], [0.500], [0.180], [0.180], [0.140], [$P_1 = 0.260$],
      [等级 2：人口锐减 ($>= 10\%$ 人口)], [0.060], [0.150], [0.240], [0.060], [0.090], [0.090], [$P_2 = 0.100$],
      [等级 3：永久锁定 / 失权], [0.020], [0.070], [0.140], [0.020], [0.050], [0.070], [$P_3 = 0.090$],
      [等级 4：人类灭绝 ($>= 99\%$ 损失)], [0.005], [0.025], [0.050], [0.005], [0.020], [0.025], [$P_4 = 0.050$],
    )
  }
) <tab-app-matrix>
#v(-0.4em)
#text(size: 7.5pt, fill: rgb("#4A5568"))[*注：* $P_k = R(s_k, 2100) - R(s_(k+1), 2100)$（$R(s_5, 2100) equiv 0$），且 $P_0 = 1 - R(s_1, 2100) = 0.500$，校验得 $sum_(k=0)^4 P_k = 1.000$。]

在三种单调非减严重程度向量 $0 = S_0 <= S_1 <= S_2 <= S_3 <= S_4$ 上应用@eq-abel，得出@tab-app-axiology，验证了直接区间求和 $sum_k P_k S_k$ 与阿贝尔求和 $sum_k Delta S_k R(s_k, 2100)$ 完全一致。

#figure(
  kind: table,
  caption: [$T = 2100$ 时三种显式严重程度函数下的期望损害分解（固定@tab-app-matrix 概率矩阵）。],
  {
    set text(size: 7.45pt)
    table(
      columns: (1.72fr, 1.50fr, 1.62fr, 1.62fr, 0.92fr, 1.25fr),
      inset: (x: 3.5pt, y: 4.0pt),
      align: (left, left, left, left, center, left),
      stroke: (x, y) => if y == 0 { (top: 1.1pt + rgb("#12304A"), bottom: 0.7pt + rgb("#12304A")) } else if y == 3 { (bottom: 1.0pt + rgb("#12304A")) } else { (bottom: 0.3pt + rgb("#E2E8F0")) },
      [*价值论（单位）*], [*$[S_1, S_2,$\ $S_3, S_4]$*], [*$[Delta S_1, Delta S_2,$\ $Delta S_3, Delta S_4]$*], [*$[P_1 S_1, P_2 S_2,$\ $P_3 S_3, P_4 S_4]$*], [*$E["Harm"]$*], [*份额 (%)\ $[T_1..T_4]$*],
      [1. 近期直接福利\ （十亿生命当量）], [$[0.20, 1.50,$\ $2.00, 8.20]$], [$[0.20, 1.30,$\ $0.50, 6.20]$], [$[0.052, 0.150,$\ $0.180, 0.410]$], [*0.792*], [$[6.57, 18.94,$\ $22.73, 51.77]$],
      [2. 有界代际福利\ （$phi$ 单位）], [$[0.02, 0.15,$\ $0.55, 1.00]$], [$[0.02, 0.13,$\ $0.40, 0.45]$], [$[0.0052, 0.0150,$\ $0.0495, 0.0500]$], [*0.1197*], [$[4.34, 12.53,$\ $41.35, 41.77]$],
      [3. 总量长期主义\ （生命当量）], [$[2 times 10^8, 1.5 times 10^9,$\ $3 times 10^(15), 10^(16)]$], [$[2 times 10^8, 1.3 times 10^9,$\ $3.00 times 10^(15), 7 times 10^(15)]$], [$[5.2 times 10^7, 1.5 times 10^8,$\ $2.7 times 10^(14), 5.0 times 10^(14)]$], [*$7.70 times 10^(14)$*], [$[0.00, 0.00,$\ $35.06, 64.94]$],
    )
  }
) <tab-app-axiology>
#v(-0.4em)
#text(size: 7.5pt, fill: rgb("#4A5568"))[*注：* 阿贝尔求和在每一行均与直接求和完全一致。价值论 3 精确总和为 770,000,202,000,000 生命当量，其中 $Delta S_3 = 2","999","998","500","000","000$；四舍五入百分比之和可能与 100.00% 相差 $plus.minus 0.01\%$。]

最后，比较三项在 2100 年前将概率质量转移至 $P_0$ 的等成本干预——政策 $alpha$（生物/网络韧性：降低 $P_2$ 共 5.0 个百分点）、政策 $beta$（极端失控防护：降低 $P_4$ 共 1.0 个百分点）与政策 $gamma$（民主反锁定机制：降低 $P_3$ 共 2.0 个百分点）——由 $Delta E["Harm"] = |Delta P_k| S_k$ 得精确排序：
- *价值论 1（十亿生命当量）：* $alpha = 0.0750, beta = 0.0820, gamma = 0.0400 ==> beta succ alpha succ gamma$。
- *价值论 2（$phi$ 单位）：* $alpha = 0.0075, beta = 0.0100, gamma = 0.0110 ==> gamma succ beta succ alpha$。
- *价值论 3（生命当量）：* $alpha = 7.50 times 10^7, beta = 1.00 times 10^(14), gamma = 6.00 times 10^(13) ==> beta succ gamma succ alpha$。

在标量 $p("doom") = 5\%$ 下，政策 $alpha$ 与 $gamma$ 完全不可见，且三种价值论间的分歧根源被彻底遮蔽；而在 $E["Harm"]$ 下，每一项事实信念与规范权重都公开列示于决策账本之中。

// ---------------- 参考文献 ----------------
#pagebreak()
#heading(numbering: none)[参考文献]
#[
  #set text(lang: "en", size: 8.1pt)
  #set par(leading: 0.50em, spacing: 0.46em)
  #bibliography("references.bib", title: none, style: "apa")
]
