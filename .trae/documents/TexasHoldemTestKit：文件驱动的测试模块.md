## 模块概览
- 目标：提供文件驱动的德扑核心流程测试能力，覆盖正常、边界与异常场景；与主程序解耦、可重复、可扩展。
- 组成：
  - 存储层：测试用例文件编解码（JSON内置，YAML/XML通过接口扩展）。
  - 执行层：测试用例加载与逐步执行（驱动引擎 TableEngine）。
  - 验证层：每步断言与最终结果校验。
  - 日志层：详细记录操作前后状态与断言结果（文本与JSON行）。
  - 适配层：卡牌字符串编解码（如 "Ah"、"Kd"）。

## 文件与格式
- 目录结构：
  - `Tests/Cases/normal/*.json`、`Tests/Cases/boundary/*.json`、`Tests/Cases/exception/*.json`
  - 日志（可选输出）：`Tests/Logs/<case-name>.log` 与 `<case-name>.jsonl`
- JSON Schema（简版）：
  - `meta`: `name`, `description`
  - `initial`: `dealerIndex`, `smallBlind`, `bigBlind`, `players[{id,seat,stack}]`, `deck["Ah","Kd",...]`
  - `steps`: 数组，每步：
    - `action`: `{actorId, type:"fold|call|raise|check", amount?}` 或 `checkpoint`: `{expected:{street, community[], toActId, stacks{ id:stack }, committed{ id:amount }, payouts[{id,amount}]}}`
  - `final`: 期望最终 `payouts[{id,amount}]`
- 可扩展格式：定义 `TestCaseCodec` 协议（`load(url) -> TestCase`，`save(url, TestCase)`），默认实现 `JSONCodec`；后续可添加 `YAMLCodec`（第三方库或自研）与 `XMLCodec`（Foundation XMLParser/PropertyList兼容）。

## 测试执行流程
1. Loader：从目录批量加载 `TestCase`（仅JSON内置）。
2. 初始化引擎：
   - 依据 `initial.players`、盲注与 `dealerIndex` 构造 `TableEngine`。
   - 依据 `initial.deck` 设置确定性 `Deck`（新增引擎支持注入卡序：若当前不支持，将增加 `Deck.init(cards:[Card])` 与 `TableEngine.useDeck(cards:)`）。
3. 开始牌局：`engine.startHand()`。
4. 逐步执行：
   - 对 `steps` 中 `action` 调用 `engine.applyAction(...)`；每步后调用 `engine.advanceStreetIfRoundClosed()`。
   - 对 `checkpoint` 比较 `TableState`/`payouts` 与期望值。
5. 结束校验：断言 `final.payouts` 一致。

## 日志设计
- 记录内容：
  - 时间戳、步序号、操作类型与参数；
  - 前/后状态（玩家筹码/投入、街道与公共牌、行动者）；
  - 断言项与结果（通过/失败、误差明细）。
- 输出：
  - 文本（可读）：缩进结构化；
  - JSON 行（机器可读）：每步一行，字段对齐。
- 接口：`TestLogger`（`log(step:)`, `log(stateBefore:)`, `log(stateAfter:)`, `log(assertion:)`）；支持控制台与文件目标。

## 测试用例集
- 正常流程：
  - 标准6/9人两人简化局：盲注→UTG行动→翻牌→转牌→河牌→摊牌→分配。
  - 不同加注路径（下注/加注/跟注），验证最小加注与一圈收敛。
- 边界条件：
  - 全下与边池拆分（1人/多人大额差异）；
  - 所有人弃牌仅剩1人；
  - 计时器超时自动弃牌（模拟 step：`action: {type:"timeout"}` 映射为引擎 `fold`）。
- 异常情况：
  - 非轮到玩家操作；
  - 非法加注（低于最小加注）或在已有加注后仍 `bet`；
  - 无效卡牌编码/文件字段缺失（Codec错误与健壮性）。

## 与主程序的解耦
- 新增独立目标 `TexasHoldemTestKit`（SwiftPM target），仅依赖核心库 `TexasHoldem`；不依赖UI。
- 通过引擎接口驱动状态；不使用 `Store` 或网络层，确保测试可重复与独立。

## 实现清单
- 目标与类型：
  - `Sources/TexasHoldemTestKit/TestCase.swift`：`TestCase`, `InitialState`, `ActionStep`, `Checkpoint`, `ExpectedState`。
  - `Sources/TexasHoldemTestKit/TestCaseCodec.swift`：协议与 `JSONCodec` 实现。
  - `Sources/TexasHoldemTestKit/DeckInjection.swift`：`CardCodec` 与引擎卡序注入工具。
  - `Sources/TexasHoldemTestKit/TestRunner.swift`：加载目录与逐步执行、断言与日志钩子。
  - `Sources/TexasHoldemTestKit/TestLogger.swift`：控制台与文件日志实现（可配置）。
- XCTest：
  - `Tests/TestKitTests/LoadAndRunTests.swift`：加载多案例并执行；校验流程与日志输出。
  - 用例示例：`Tests/Cases/normal/case_basic.json`、`boundary/case_sidepots.json`、`exception/case_invalid_raise.json`。

## 质量与稳定性
- 重试与可重复：使用确定性卡序与固定盲注；不使用随机洗牌。
- 容错：Codec严格校验并报错定位；日志包含前后状态差异。
- 兼容：后续可在CI运行 `swift test` 自动执行所有文件用例。

## 交付与步骤
- 第1步：新增 TestKit 目标与Codec+Runner骨架；实现JSON加载与执行；完成三类示例用例与日志输出。
- 第2步：完善断言细节与错误消息；增加XML/YAML接口占位（文档与空实现/待安装依赖）。
- 第3步：在现有单测集成入口，确保CI统一运行；补充边界与异常覆盖率。

— 若确认方案，我将创建 TestKit 目标与相关文件、示例用例与单元测试，并提供一键运行的 `swift test` 执行与日志输出。