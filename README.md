# Oasis Poke iOS / TexasHoldem

## 项目概览
- iOS德州扑克客户端与核心库（Swift/SwiftUI），含：
  - 核心引擎：洗牌/发牌/下注/街道推进/摊牌与边池拆分
  - UI模块：大厅/牌桌/牌面与座位渲染
  - 实时抽象：可替换的WebSocket客户端与Demo闭环
  - 测试工具：文件驱动用例、批量执行、日志与报告

## 快速开始
- 构建与测试：`swift build`、`swift test`
- 运行测试工具CLI并生成报告：`swift run TestKitCLI`
  - 报告输出：`Reports/<ISO8601>/report.{json,html,pdf}`
  - 日志输出：`Tests/Logs/<case>.{log,jsonl}`

## 目录结构
- `Sources/TexasHoldem` 核心库（引擎/评估/协议/状态）
- `Sources/TexasHoldemUI` UI模块（SwiftUI视图）
- `Sources/TexasHoldemTestKit` 测试工具（用例编解码/执行/日志/报告）
- `Sources/TestKitCLI` 批量执行与报告生成入口
- `Tests/TexasHoldemTests` 单元与流程测试
- `Tests/TestKitTests` 文件用例与编解码测试
- `Tests/Cases/**` 文件驱动测试用例集（JSON/YAML/XML）
- `.github/workflows/swift.yml` CI构建/测试/报告工件上传

## 测试方案
- 用例类型：牌型组合（含边界）、下注流程、人数与座位、异常与容错
- 执行要求：自动批量运行、日志记录与断言、报告生成（HTML/PDF/JSON）、历史对比趋势
- 验收标准：
  - 牌型判断准确率100%
  - 资金计算零误差（含all-in与边池）
  - 流程推进行为符合WSOP规则
  - 报告含足够调试信息（差异高亮、日志片段、关键节点快照）

## 开发与运行
- 本地：
  - `swift test` 运行所有单测与文件用例
  - `swift run TestKitCLI` 执行 `Tests/Cases/**` 并生成报告
- CI：
  - 自动执行测试并上传 `coverage.lcov` 与 `Reports/` 工件

## 后续计划
- 报告高保真PDF渲染（PDFKit/HTML→PDF）与失败差异折叠
- 历史报告对比与趋势图（错误数/响应时间）
- 用例扩充：全面牌型（每类≥3变体）、边池最终分配严格断言、人数与座位矩阵
- 并发与性能：批量并发执行、响应时间统计与失败率输出；弱网与重放容错模拟

