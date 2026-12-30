# 别再只问 $p(\text{doom})$ 了：面向 AI 生存风险的期望损害框架与 Lean 4 机器验证

*一个广为流传的百分比，如何掩盖高达二十倍的盲区、引发完全相反的政策排序并在肥尾风险下失效——以及我们如何用期望损害、一致性尾部风险与 3,689 行 Lean 4 证明重构它。*

*2026 年 12 月 28 日 · 研究综述与形式化笔记*

---

几乎每一场关于前沿人工智能（AI）的圆桌论坛、立法听证或播客访谈，最终都会绕回同一个仪式性的问题：*“你的 $p(\text{doom})$（末日概率）是多少？”*

这个简称约于 2009 年诞生于在线理性主义社群，并在前沿大模型爆发后迅速进入主流政策视野。问题在于，当研究者、企业高管与预测者各自报出一个百分比时，他们根本没有在讨论同一个物理事件。看看我们在工作论文中汇编的公开估计值分布：

| 来源 / 发言者 | 报告数值 | 实际陈述的口径与时间跨度 |
| :--- | :---: | :--- |
| Yann LeCun (2024) | $< 0.01\%$ | AI 末日“比小行星撞击概率更低”（未限定时间） |
| XPT 超级预测者 (2022) | 中位数 $0.38\%$ | 2100 年前由 AI 导致的人类灭绝（P75：$1\%$） |
| XPT AI 专家 (2022) | 中位数 $3.0\%$ | 2100 年前由 AI 导致的人类灭绝（IQR：$0.25\%\text{–}12\%$） |
| AI 作者调查 (Grace et al., 2025) | 中位数 $5\%$（均值 $9.0\%$） | HLMI 带来“极坏”长期后果（$N = 2{,}778$ 名研究者） |
| Toby Ord (2020/2023) | $10\%$ | 本世纪内未对齐 AI 引发生存性灾难 |
| Hinton / Bengio / Amodei (2023–2025) | $10\%\text{–}25\%$ | 约 30 年失控、综合灾难风险，或“事态极其糟糕” |
| Paul Christiano (2023) | 约 $50\%$（接管 $10\%\text{–}20\%$） | 强 AI 出现后约 10 年内未来潜力不可逆丧失 |
| Eliezer Yudkowsky (2023) | $> 95\%$ | 未对齐超级智能导致人类灭绝 |
| Roman Yampolskiy (2024) | $> 99.9\%$ | 未来 100 年内发生灾难性失效 |

从最低到最高横跨了超过四个数量级——而其中相当大一部分所谓的“分歧”，其实是**指标污染**。标量 $p(\text{doom})$ 悄然折叠了**四项隐含自由度**：

1. **结果范围：** 严格的人类灭绝（死亡率 $\ge 99\%$），还是永久失权、价值锁定或“事态极其糟糕”。
2. **因果路径：** 自主失控的追权型 AI，还是*任何* AI 加速的灾难（生物/网络滥用、战争、系统性漂移）。
3. **条件化事件：** 非条件概率，还是以建成变革性 AI（TAI）为条件。由贝叶斯法则得 $P(\text{doom}) = P(\text{TAI}) \cdot P(\text{doom} \mid \text{TAI})$，混淆二者会制造虚假分歧。
4. **时间跨度与政策基准：** 含内生监管响应的 10–30 年窗口，还是政策冻结的百年乃至无界窗口。

两位对物理世界持有*完全相同*信念的研究者，仅凭在这四个维度上的隐含选择不同，就可能报出相差一个数量级的数字。更糟糕的是，即便所有人对定义完全达成一致，单一阈值概率作为决策指标依然会彻底失灵。

在这个项目中，我们端到端完成了三件事：

- 撰写了中英文研究论文，形式化构建**期望损害**（$E[\text{Harm}]$）及底层**二元超越曲面**（$R(s, t)$）。
- 构建了可复现的风格化数值模型与出版级图表，直观展示 $p(\text{doom})$ 在哪些场景下失效。
- 在 **Lean 4 (`v4.37.1`) + Mathlib (`v4.37.1`)** 中完成了**完整数学框架的形式化验证**——总计 **121 条定理 + 29 条引理，零 `sorry`**——并附带了一个支持精确有理数审计的 CLI 工具 `expected-harm-cli`。

---

## 1. $p(\text{doom})$ 的三重结构性病态

### 病态一：二元坍缩与二十倍盲区

阈值指标 $M_{s^*}(P) = P(S \ge s^*)$ 在连续的不利未来光谱上强行切下一条悬崖线 $s^*$，把可恢复的重大冲击、人口锐减、永久极权锁定、渐进失权与人类彻底灭绝压缩成一个二元比特。

**命题 1（等价性病态）.** 对于归一化损害 $S \in [0, 1]$ 上任意满足固定阈值概率 $q = P(S \ge s^*)$ 的概率分布 $P$，其期望损害 $E_P[S]$ 仅被约束在如下区间内：

$$
q s^* \le E_P[S] \le (1 - q) s^* + q
$$

（只要 $q < 1$，由于阈值下方补集上严格有 $S < s^*$，右端为严格不等式。）

代入 AI 研究者调查的中位数（$q = 0.05$）与高灾难阈值（$s^* = 0.90$）：

- **下界：** $0.05 \times 0.90 = 0.045$（即 $9/200$）——$95\%$ 的未来平安无事，$5\%$ 的灾难恰落在阈值线上。
- **上界：** $0.95 \times 0.90 + 0.05 = 0.905$（即 $181/200$）——$95\%$ 的未来逼近毁灭边缘，$5\%$ 遭遇彻底损失。
- **盲区跨度比：** $181/9 \approx 20.11\times$。

两个 $p(\text{doom})$ 同为 $5\%$ 的未来，期望损害可以相差**超过二十倍**。即便换成平滑连续、且在 $0.90$ 以上共享完全相同灾难尾部的分布（见图 1），以中间冲击和锁定为主的分布 B，其期望损害仍是分布 A 的 **$3.22$ 倍**（$E_B = 0.326$ 对 $E_A = 0.101$）。

![风格化严重程度分布与超越风险曲线：p(doom) 同为 5.0%，期望损害相差 3.22 倍](figures/fig1_severity_gradation_zh.png)

*图 1. 分布 A（双峰尾部集中）与分布 B（重度中间冲击与锁定）在 $s^* = 0.90$ 以上拥有完全相同的尾部与 $p(\text{doom}) = 5.0\%$，但超越曲线下面积相差 $3.22$ 倍（$E_A = 0.101$ 对 $E_B = 0.326$）。（在 Lean 4 形式化中，我们不仅证明了命题 1 的一般精确界，还证明了一个连续仿射缩放 Beta 混合模型，同样满足 $p(\text{doom}) = 1/20$ 且 $3 E[\text{Harm}_A] < E[\text{Harm}_B]$。）*

### 病态二：时间沉默与政策偏好逆转

仅知道“2100 年前累计风险为 $10\%$”，无法告诉你风险**何时**降临——而不同治理工具的部署滞后期与有效期天差地别。事件报告制度与算力阈值评估 1–3 年即可上线，而基础对齐保证与可执行的国际军控条约往往需要 10–20 年才能成熟。

图 2 构造了两条风险剖面，它们精准校准到**完全相同**的世纪末终点 $R(s^*, 2100) = 10.0\%$：

- **轨迹 1（前置急性风险）：** Gamma 形状风险率在 **$2037.25$ 年**达峰（至 2050 年累计风险已达 $8.93\%$）。
- **轨迹 2（后置渐进累积）：** Beta 形状风险率在 **$2079.55$ 年**达峰（至 2050 年累计风险仅 $0.48\%$）。

现在比较两项干预：**干预 I**（快速治理，2027–2047，降低风险率 $30\%$）与**干预 II**（基础对齐与全球条约，2040–2100，降低风险率 $45\%$）：

- 在**轨迹 1** 上，干预 I 胜出：削减 **$2.35$ 个百分点** vs. 干预 II 的 **$2.06$ 个百分点**。
- 在**轨迹 2** 上，排序**完全逆转**：干预 II 以 **$4.34$ 个百分点**碾压干预 I 的 **$0.08$ 个百分点**。

标量 $p(\text{doom})$ 对这两个截然不同的世界完全失明。

![相同世纪末终点 R(s*, 2100) = 10% 下的时间风险曲线、风险率剖面与干预偏好逆转](figures/fig2_temporal_risk_curves_zh.png)

*图 2. 相同的世纪末 $p(\text{doom}) = 10.0\%$ 掩盖了迥异的中期风险轨迹，并导致最优干预组合彻底翻转。*

### 病态三：分位数的次可加性失效（$\text{VaR}$ 与 $\text{CVaR}$）

即便团队退一步采用分位数指标——例如风险价值（$\text{VaR}_\alpha$）——分位数仍违背**次可加性**，这意味着把风险拆分到两条失效路径上，反而可能让总风险显得“更小”。

考虑一个极简的三状态例子，概率为 $P = (92\%, 4\%, 4\%)$，两项独立式灾难触发器为 $S_1 = (0, 1, 0)$ 与 $S_2 = (0, 0, 1)$，置信度 $\alpha = 0.95$：

- **$\text{VaR}_{0.95}$ 违背次可加性：** $\text{VaR}_{0.95}(S_1) = 0$，$\text{VaR}_{0.95}(S_2) = 0$，但二者之和 $\text{VaR}_{0.95}(S_1 + S_2) = 1$（$0 + 0 < 1$）。
- **$\text{CVaR}_{0.95}$（条件风险价值 / 预期短缺）保持一致性：** $\text{CVaR}_{0.95}(S_1) = 4/5$，$\text{CVaR}_{0.95}(S_2) = 4/5$，且 $\text{CVaR}_{0.95}(S_1 + S_2) = 1 \le 4/5 + 4/5$。

Rockafellar–Uryasev 变分定义下 $\text{CVaR}_\alpha$ 的全部一致性公理以及这一反例，都已经在 Lean 4 中完成机器验证。

---

## 2. 替代标量：期望损害与二元超越曲面 $R(s, t)$

我们将评估对象从孤立的事件概率升级为结构化三元组：结果空间、按时间与因果路径分解的概率测度，以及相对于透明基准 $V_0$ 显式定义的严重程度函数 $S(\omega) = V_0 - V(\omega)$：

$$
E[\text{Harm}] = \sum_i S_i P_i \quad \text{（离散）}, \qquad E[\text{Harm}] = \int_{\Omega} S(\omega)\,d\mu(\omega) \quad \text{（测度论）}.
$$

实践中两项关键性质值得特别指出：

- **毛下行损害与净期望值分离。** 将 $S$ 拆解为 $S = S^+ - G^+$（其中 $S^+ = \max(0, V_0 - V)$），恒有 $E[S] \le E[S^+]$。单独报告毛下行期望损害，可以防止充满不确定性的乌托邦上行收益（“存在性希望”）在账面上抵消灾难性下行风险。
- **基准平移不变性。** 将参考基准平移 $V_0 \mapsto V_0 + \Delta$ 会使 $E[\text{Harm}]$ 整体平移 $\Delta$，但在一切政策比较 $\Delta E[\text{Harm}](\mu_1, \mu_2)$ 及净福利 $\Delta W = (E_0 - E) - C - \Delta B$ 中精确抵消。

为打通 Casper 提倡的时间索引风险曲线与核安全工程经典的 Kaplan–Garrick 后果超越曲线，我们引入**二元超越曲面**：

$$
R(s, t) = \Pr\!\left(\max_{u \le t} H(u) \ge s\right).
$$

固定阈值 $s^*$ 得到 Casper 曲线 $t \mapsto R(s^*, t)$；固定期限 $T$ 得到 Kaplan–Garrick 曲线 $s \mapsto R(s, T)$。期限 $T$ 处的期望损害直接由连续**尾积分恒等式**（及其精确离散 **Abel 求和**版本）给出：

$$
E[\text{Harm}_T] = \int_0^\infty R(s, T)\,ds \quad \Longleftrightarrow \quad \sum_{k=1}^K S_k (R_k - R_{k+1}) = \sum_{k=1}^K (S_k - S_{k-1}) R_k.
$$

在此框架下，**命题 2** 证明了 $E[\text{Harm}]$ 严格推广 $p(\text{doom})$：

1. **精确还原：** 代入隐含的阶跃价值函数 $S(s) = \mathbf{1}_{s \ge s^*}$，即得 $E[\mathbf{1}_{S \ge s^*}] = p(\text{doom})$——这暴露出 $p(\text{doom})$ 实则暗中将 $s^*$ 以下的一切损失记为 $0$，而将 $s^*$ 以上的一切灾难一视同仁记为 $1$。
2. **长期主义尾部极限：** 在三区间划分 $\{I_0, I_{\text{int}}, I_{\text{ext}}\}$ 下记 $\rho = (P_{\text{int}} S_{\text{int}}) / (P_{\text{ext}} S_{\text{ext}})$，总期望损害分解为 $P_{\text{ext}} S_{\text{ext}}(1 + \rho)$。当 $S_{\text{ext}}/S_{\text{int}} \ge 10^6$ 且 $P_{\text{ext}}/P_{\text{int}} \ge 10^{-2}$ 时，必有 $\rho \le 10^{-4}$，灭绝损失占总期望损害至少 **$10000/10001$（$> 99.99\%$）**。
3. **中间灾难主导：** 只要 $\rho \ge 1$，非灭绝级中间灾难便贡献至少**一半**的总期望损害——这正是二元 $p(\text{doom})$ 完全抹除的信息。

---

## 3. 让价值分歧可审计，并直面肥尾经济学（附录 A 与 Weitzman 忧郁定理）

转向 $E[\text{Harm}]$ 并不会让风险评估变得“价值无涉”——但这恰恰是优点：它把原本藏在暗处的价值判断摆上桌面，变成可审查、可敏感性分析的参数。

在**附录 A** 中，我们固定同一张风格化 $4 \times 3$ 累积超越矩阵 $R(s_k, t_m)$（标量 $p(\text{doom}) = R(s_4, 2100) = 5\%$，2100 年互斥分箱概率为 $P_0 = 50\%$、严重扰动 $P_1 = 26\%$、人口锐减 $P_2 = 10\%$、永久锁定 $P_3 = 9\%$、灭绝 $P_4 = 5\%$），并分别代入三种竞争性的单调价值论：

![已发表 p(doom) 估计值的离散度与固定概率矩阵下期望损害的价值论敏感性分解](figures/fig3_axiology_sensitivity_zh.png)

*图 3. (a) 已发表的 $p(\text{doom})$ 估计值横跨四个数量级。(b) 固定完全相同的概率矩阵，更换价值论会使第 3 等级（锁定）的贡献占比从 $22.7\%$ 移至 $41.4\%$，第 4 等级（灭绝）从 $41.8\%$ 移至 $64.9\%$。*

代入三项等成本政策（$\alpha$：第 2 等级人口锐减降 $5$ pp；$\beta$：第 4 等级灭绝降 $1$ pp；$\gamma$：第 3 等级锁定降 $2$ pp），得到完全精确的有理数结果：

| 指标 / 价值论 | 严重度向量 `S` | 精确 `E[Harm]` | `CVaR_0.90` | `CVaR_0.95` | 等成本政策排序（$\Delta E[\text{Harm}]$） |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **标量 $p(\text{doom})$** | `[0, 0, 0, 1]` | `1/20` (`0.05`) | — | — | `β (1/100) > α (0) = γ (0)` |
| **近期直接福利**（十亿生命当量） | `[1/5, 3/2, 2, 41/5]` | `99/125` (`0.7920`) | `51/10` (`5.10`) | `41/5` (`8.20`) | `β (41/500) > α (3/40) > γ (1/25)` |
| **有界代际福利**（$\phi$） | `[1/50, 3/20, 11/20, 1]` | `1197/10000` (`0.1197`) | `31/40` (`0.775`) | `1` | `γ (11/1000) > β (1/100) > α (3/400)` |
| **总量长期主义**（生命当量） | `[2e8, 1.5e9, 3e15, 1e16]` | `770,000,202,000,000` | `6.5 × 10^15` | `10^16` | `β (10^14) > γ (6×10^13) > α (7.5×10^7)` |

有两个发现格外醒目。第一，标量 $p(\text{doom})$ 对生物/网络韧性政策（$\alpha$）和反锁定民主制衡政策（$\gamma$）**完全盲目**，二者得分同为 `0`。第二，在**有界代际福利**下，反锁定政策（$\gamma$）反超了仅针对灭绝的保障（$\beta$）；而在**近期直接福利**下，韧性建设（$\alpha$）则高于反锁定（$\gamma$）。此外，若某项措施在每一等级上都压低超越概率且总成本不更高，我们的**跨价值论帕累托支配**定理保证它在*一切*单调价值论下同时占优。

### 肥尾为何击穿朴素期望（Weitzman 忧郁定理）

当损失分布自身具有肥尾时，无界期望计算又会怎样？我们在 `TailRisk.lean` 中完整形式化了 **Weitzman 忧郁定理（2009）**：

- 在**薄尾高斯对数损失** $L \sim \mathcal{N}(\mu, v)$ 下，指数随机贴现因子 $\exp(\eta L)$ 与 CRRA 福利损失均可积，且有有限闭式解。
- 在**贝叶斯参数不确定性**下——只要给指数风险率参数赋予 Gamma 先验 $\lambda \sim \text{Gamma}(a, b)$——对 $\lambda$ 积分后就会自然涌现出 **Lomax（Pareto II 型）** 幂律生存尾部 $(b / (b + x))^a$。
- 对于*任意*幂律尾部 $\mu([x, \infty)) \ge c x^{-r}$（$c, r > 0$，涵盖一切 `paretoMeasure` 与 Lomax 混合分布），对所有 $\gamma > 0$ 都有 $\mathbb{E}[\exp(\gamma L)] = +\infty$，且对所有 $\eta > 1$，期望 CRRA 福利损失不可积。
- 哪怕引入有限消费下界 $\varepsilon > 0$ 截断边际效用，所得下界 $c \varepsilon^{-\eta} (-\ln \varepsilon)^{-r}$ 仍在 **$\varepsilon \to 0^+$ 时发散至 $+\infty$**。

这一形式化对比清晰地说明：务实的 AI 治理既不能装作无穷不存在，也不能退回粗暴的 $p(\text{doom})$，而应当显式采用**有界价值论**（或透明声明截断/生命统计价值口径），并配合一致性尾部指标 $\text{CVaR}_\alpha$。

---

## 4. 在 Lean 4 + Mathlib 中完成机器验证

AI 风险讨论中的数学论证往往夹杂着隐式正则性假设或粗略近似。为杜绝任何漏洞，我们将整个框架完整移植进了 **Lean 4 (`v4.37.1`) + Mathlib (`v4.37.1`)**：

- **10 个 `.lean` 文件，共 3,689 行**（8 个库模块 + 伞形根模块 + CLI 可执行文件）。
- **121 条定理 + 29 条辅助引理（共 150 条已验证命题）**。
- **`0` 处 `sorry`、`0` 处 `admit`、`0` 条自定义公理。** 所有受检定理仅依赖标准 Lean 公理 `[propext, Classical.choice, Quot.sound]`。

```mermaid
flowchart TD
  Core["Core.lean (离散/测度 E[Harm], 基准, CRRA, 贝叶斯)"]
  TP["ThresholdPathology.lean (命题 1, 20 倍盲区)"]
  Gen["Generalization.lean (命题 2, 长期主义极限)"]
  RC["RiskCurves.lean (R(s,t), 尾积分, Abel, 风险率)"]
  DT["DecisionTheory.lean (认知混合, 等边际, Martin-Pindyck)"]
  PM["ParametricModels.lean (Beta/Gamma 矩与众数, 图 1-2)"]
  TR["TailRisk.lean (一致性 CVaR_a, VaR, Weitzman 定理)"]
  Proto["Protocol.lean (精确 Q 矩阵, 离散 CVaR, 附录 A)"]
  CLI["Main.lean (expected-harm-cli: JSON/CSV 审计)"]
  Root["ExpectedHarm.lean (伞形库根模块)"]

  Core --> TP
  Core --> Gen
  Core --> RC
  Core --> DT
  RC --> DT
  Core --> PM
  RC --> PM
  Core --> TR
  Proto --> CLI
  TP --> Root
  Gen --> Root
  DT --> Root
  PM --> Root
  TR --> Root
  Proto --> Root
```

| 模块 | 核心形式化内容 | 定理 / 引理数 |
| :--- | :--- | :---: |
| `ExpectedHarm/Core.lean` | Lebesgue–Stieltjes 形式、毛/净损害、基准不变性、CRRA 损失、贝叶斯条件化 | 11 / 15 |
| `ExpectedHarm/ThresholdPathology.lean` | 命题 1 锐界、Dirac 极值构造与逼近、`181/9 > 20` 盲区 | 10 / 0 |
| `ExpectedHarm/Generalization.lean` | 阶跃价值论还原 $p(\text{doom})$、量化长期主义极限（$\rho \le 10^{-4}$）、中间灾难主导 | 9 / 0 |
| `ExpectedHarm/RiskCurves.lean` | 超越曲面 $R(s, t)$、一阶随机占优、尾积分恒等式、Abel 求和、风险率与时间偏好逆转 | 21 / 0 |
| `ExpectedHarm/DecisionTheory.lean` | 路径可加性、二阶认知混合、等边际分配、跨价值论支配、Martin–Pindyck 非可分性 | 10 / 0 |
| `ExpectedHarm/ParametricModels.lean` | Beta/Gamma 精确均值与全局众数、图 1 连续混合发散、图 2 校准风险率逆转 | 17 / 9 |
| `ExpectedHarm/TailRisk.lean` | Rockafellar–Uryasev `CVaR_α` 一致性公理、VaR 反例、Weitzman 忧郁定理（Pareto/Lomax/截断） | 24 / 5 |
| `ExpectedHarm/Protocol.lean` | 精确 `ℚ` 四级三期校验、直接与 Abel 等价定理、离散 `CVaR_α`、附录 A 全部核算与排序 | 19 / 0 |

下面摘录三条直接来自仓库的 Lean 4 原始定理签名——无浮点误差、无近似放宽：

**1. 精确的二十倍盲区（`ExpectedHarm/ThresholdPathology.lean`）：**

```lean
theorem prop1_twentyfold_blindspot :
    let q : ℝ := 5 / 100
    let sStar : ℝ := 90 / 100
    let lo := q * sStar
    let hi := (1 - q) * sStar + q
    lo = 45 / 1000 ∧ hi = 905 / 1000 ∧ hi / lo = 181 / 9 ∧ 20 < hi / lo := by
  norm_num
```

**2. 相同 `p(doom)` 下的连续 Beta 混合发散（`ExpectedHarm/ParametricModels.lean`）：**

```lean
theorem fig1_continuous_beta_mixture_divergence :
    let μTail := rescaledBetaMeasure (9 / 10) 1 (5 / 2) (6 / 5)
    let μA :=
      ENNReal.ofReal (87 / 100) • rescaledBetaMeasure 0 (9 / 10) (13 / 10) 38 +
      ENNReal.ofReal (8 / 100) • rescaledBetaMeasure 0 (9 / 10) 3 7 +
      ENNReal.ofReal (5 / 100) • μTail
    let μB :=
      ENNReal.ofReal (42 / 100) • rescaledBetaMeasure 0 (9 / 10) (13 / 10) 32 +
      ENNReal.ofReal (38 / 100) • rescaledBetaMeasure 0 (9 / 10) (9 / 2) (13 / 2) +
      ENNReal.ofReal (15 / 100) • rescaledBetaMeasure 0 (9 / 10) 11 (9 / 2) +
      ENNReal.ofReal (5 / 100) • μTail
    IsProbabilityMeasure μA ∧ IsProbabilityMeasure μB ∧
    pDoom μA id (9 / 10) = 1 / 20 ∧
    pDoom μB id (9 / 10) = 1 / 20 ∧
    3 * expectedHarm μA id < expectedHarm μB id := by
```

**3. 贝叶斯 Gamma–Exponential 混合导出 Weitzman 忧郁定理（`ExpectedHarm/TailRisk.lean`）：**

```lean
theorem weitzman_bayesian_dismal {a b γ : ℝ} (ha : 0 < a) (hb : 0 < b) (hγ : 0 < γ) :
    IsProbabilityMeasure (lomaxMeasure a b) ∧
    (∫⁻ L, ENNReal.ofReal (Real.exp (γ * L)) ∂(lomaxMeasure a b) = ⊤) ∧
    ¬ Integrable (fun L => Real.exp (γ * L)) (lomaxMeasure a b) := by
```

---

## 5. 上手体验：用精确有理数 CLI 审计调查矩阵

由于 `ExpectedHarm/Protocol.lean` 刻意不依赖重型测度论库，配套命令行工具 `expected-harm-cli` 可快速编译为轻量级精确有理数（`ℚ`）审计器，支持内置附录 A 回放、JSON（兼容小数、科学计数法 `1e16` 及 `"p/q"` 分数字符串）与 CSV 矩阵输入：

```bash
export PATH="$HOME/.elan/bin:$PATH"
cd lean

# 构建完整库与 CLI
lake build

# 运行内置已验证的附录 A 账本
lake exe expected-harm-cli

# 审计 JSON 或 CSV 数据文件（也支持 '-' 或省略路径以从标准输入读取）
lake exe expected-harm-cli --json examples/appendix_a.json
cat examples/appendix_a.csv | lake exe expected-harm-cli --csv
```

执行后直接输出零浮点漂移的精确有理数核算（节选）：

```text
Matrix monotonicity valid: true
Headline scalar p(doom) = R(s_4, 2100) = 1/20 (5.0%)
Disjoint 2100 bins: P0=1/2, P1=13/50, P2=1/10, P3=9/100, P4=1/20 (sum=1)

  Bounded Intergen. Welfare (phi):
    S = [1/50, 3/20, 11/20, 1]
    E[Harm] direct = 1197/10000 (0.1197)
    E[Harm] Abel   = 1197/10000 (EXACT MATCH)
    CVaR_0.90      = 31/40 (0.7750)
    CVaR_0.95      = 1
    Tier shares    = [T1: 4.34%, T2: 12.53%, T3: 41.35%, T4: 41.77%]

  Scalar p(doom): alpha=0, beta=1/100, gamma=0  ==>  beta > alpha = gamma
  Bounded Intergen. Welfare: alpha=3/400, beta=1/100, gamma=11/1000  ==>  gamma > beta > alpha

3. Proposition 1 Blind-Spot Bounds (q = 0.0500, s* = 0.90):
  Lower bound: 9/200 (0.045)
  Upper bound: 181/200 (0.905)
  Ratio hi/lo: 181/9 (20.11x)
```

若输入矩阵越过 $[0, 1]$ 区间、违反时间单调性或严重度单调性，抑或价值论向量不满足 $0 \le S_1 \le S_2 \le S_3 \le S_4$，CLI 会以退出码 `1` 终止，并在 `stderr` 逐条列出具体违规单元格。

---

## 6. 给研究者、调查设计者与政策制定者的三条建议

1. **给研究者与预测者：** 不再只报裸百分比。至少报告按结果等级、时间跨度、因果路径以及是否以 TAI 为条件拆解后的离散超越矩阵 $R(s_k, t_m)$。
2. **给调查设计者：** 将单一的“末日概率题”升级为多阈值风险曲线矩阵。哪怕只是一张 $4 \times 3$ 的表格，也足以支撑 Abel 恒等式校验的 $E[\text{Harm}]$、一致性 $\text{CVaR}_\alpha$ 与多价值论敏感性审计。
3. **给政策制定者与资助方：** 以每单位经收益调整成本所避免的净期望损害（$\Delta W$）为优化目标，优先寻找具备跨价值论帕累托支配优势的措施；在面对肥尾模型时，显式公开任何严重度上界或消费下界假设。

$p(\text{doom})$ 依然可以留在茶余饭后的口头交流中。但只要涉及真实的科研经费、监管门槛与国际条约，我们就应当赋予这一问题同核安全、气候科学和生物安全相匹配的分析精度——以及机器可验证的严谨性。

---

### 项目资源索引

- **研究论文：** `paper.md` / `paper.pdf`（英文版）、`paper_zh.md` / `paper_zh.pdf`（简体中文版）、`references.bib`
- **可复现图表与数据：** `scripts/generate_figures.py`、`figures/fig{1,2,3}_*.{png,svg}`、`figures/fig{1,2,3}_*_zh.{png,svg}`、`figures/model_summary.json`
- **Lean 4 + Mathlib 形式化代码：** `lean/ExpectedHarm.lean`、`lean/ExpectedHarm/*.lean`（8 个模块）、`lean/README.md`
- **精确有理数审计 CLI 与样例：** `lean/Main.lean`、`lean/examples/appendix_a.json`、`lean/examples/appendix_a.csv`
