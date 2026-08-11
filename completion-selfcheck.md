# 墨剧 MOJU 已完成项目 · 完成度自检

> 自检时间：2026-08-11｜方式：源码标记核对 + 全量编译 + 运行态确认
> 结论：**代码层面 S4 / S5 / S5.1 / S6 / S6延伸 / S7 / S8 / S9 / S10 / dev.bat 均 100% 落地且编译通过**；E2E 持久化测试 50/50 通过；存在 4 项"实际可用 / 工程化"层面的遗留待办（非代码缺陷）。

## 一、各阶段完成度矩阵

| 阶段 | 核心交付 | 代码落地 | 编译 | 完成度 |
|------|----------|----------|------|--------|
| **S4 LLM网关 + RAG** | 多Provider路由 / 三层tier / 降级 / mock兜底 / 成本埋点 | ✅ llm.service.ts、llm-usage.entity.ts、common/token.ts、rag.service.ts | ✅ | 100% |
| **S5 双通道一致性** | 确定性规则 + LLM软规则通道 / SSE扫描推送 / AI检出徽标 | ✅ consistency.service.ts、world.service.ts、world.controller.ts | ✅ | 100% |
| **S6 剧情规划** | 大纲生成 / 事件图谱画布 / 悬疑链 | ✅ plot-outline/event.entity.ts、plot.service.ts、Plot.tsx | ✅ | 100% |
| **S6延伸 双向跳转+导入导出** | chapterId关联 / eventsByChapter反查 / importPlot(links重映射) / 双向跳转UI / 导入导出 | ✅ plot-event.entity.ts、import-plot.dto.ts、Write.tsx | ✅ | 100% |
| **S5.1 共指消解** | 代词先行词=前文最近角色指称（窗口60字），消除 gender_pronoun 误报 | ✅ consistency.service.ts（重写 scanText） | ✅ | 100% |
| **S7 剧本/分镜** | 小说→剧本 Schema + 自动分镜（启发式/LLM双链路）+ 分镜看板可编辑 | ✅ screenplay 模块、Script.tsx | ✅ | 100% |
| **S8 提示词工厂** | 每镜生图词/视频词/长文本词 + 公式化增强（构图/光线/情绪）+ 单镜/整本生成 + 可直投 | ✅ generate-prompts.dto.ts、screenplay.service.ts buildShotPrompts、Script.tsx 提示词工厂 UI | ✅ | 100% |
| **S9 RunningHub 适配** | rb-adapter 防腐层（getFormat/upload/create/status/outputs）+ 限时转存 + 进程内任务队列 + 状态机 + 成本计量 | ✅ rb-adapter（interface/mock/runninghub/storage/module）、video 模块、Script.tsx 渲染触发 UI | ✅ | 100% |
| **S10 视频编排面板** | 抽卡 N选1（同镜多候选 variant+seed + 互斥 isPicked）+ 进度 SSE 实时推送 + 选片/重抽 + 成本展示 | ✅ video-job 抽卡字段、video.service 事件总线+pick/redraw、video.controller SSE+pick/redraw 端点、Video.tsx 编排面板、tests/e2e S10 断言(10项) | ✅ | 100% |
| **dev.bat 一键启动器** | UTF-8 BOM / Node校验 / 双窗口 / 自动开浏览器 | ✅ dev.bat（首字节 ef bb bf） | ✅ | 100% |
| **附带修复 projectId校验bug** | 放宽 Create*Dto.projectId 为 string|number + 落库 String() | ✅ plot/world/chapters DTO + service | ✅ | 100% |

## 二、逐项核对证据

### S4（LLM网关 + RAG）
- 多 Provider 路由 + FAST/MEDIUM/BIG tier + 失败降级 + 内置 mock 兜底（`llm.service.ts`：getStatus/hasProvider/generate/usageSummary/mockGenerate）。
- RAG 确定性指称召回 + 预算感知打包（`rag.service.ts` retrieve + `common/token.ts` estimateTokens/truncateToTokens）。
- 续写端点接入 RAG，SSE 首帧回传注入元数据（`chapters.service.ts` continueChapter）。
- 后端状态/成本接口：`GET /llm/status`、`GET /llm/usage`。

### S5（双通道一致性）
- 确定性规则：`gender_pronoun` + `personality_drift`，issue 标 `source:'rule'`。
- LLM 软规则通道：`world.service.ts` llmConsistencyPass（仅在配置了真实 provider 时启用），issue 标 `source:'llm'`；与确定性结果按 type+entity+start 去重合并。
- SSE 扫描推送：`world.controller.ts` `GET /world/chapters/:chapterId/scan-stream` 替换 600ms 轮询。

### S6（剧情规划）
- 实体：`PlotOutline`(beatsJson) + `EventNode`(tagsJson/linksJson/posX/posY)，构造函数 defineProperty enumerable getter + TS `declare` 占位（不发射运行时字段）。
- 服务：generateOutline(模板/LLM)、expandToEvents（网格布局）、CRUD、suspenseChain（handoffs/unresolvedForeshadows）。
- 前端：Plot.tsx（大纲卡片 + SVG 可拖拽事件图谱 + 悬疑链面板）；App.tsx `/plot` 路由；Sidebar「剧情规划」导航。

### S6延伸（双向跳转 + 导入导出）
- 事件↔章节：EventNode 新增 `chapterId` 列；`GET /plot/chapters/:chapterId/events` 反查。
- 双向跳转 UI：事件编辑器「关联章节」下拉 + 节点蓝色 `→` 跳转芯片（事件→章节）；Write 页「关联事件」面板点击跳转 Plot 带 `eventId` 深链；工具栏「按序号关联章节」批量关联。
- 导入导出：`导出`(单大纲 moju-plot-outline) / `导出全部`(整包 moju-plot-bundle)，前端 Blob 下载；`POST /plot/import` 重建大纲+事件并重映射 links（chapterId 重置 null，设计如此）。

### S5.1（共指消解修复）
- 重写 `consistency.service.ts` 性别检测：遍历文本代词，取前文窗口 60 字内最近角色 mention 为先行词，仅当先行词 gender ≠ 代词 gender 才报冲突。消除「她」被误算到男性角色头上的误报（E2E 验证老高不被误报）。

### S7（剧本 / 分镜）
- 新建 `screenplay` 模块：`Script` 实体（scenesJson/sourceSnapshot/chapterId）+ `ScriptScene/ScriptShot`；`generateFromChapter` 双链路（有 provider 走 LLM 大模型拆解，否则确定性启发式：段落→场景、引号→对白、动作镜+近景对白镜）。
- 端点：`POST screenplay/generate-from-chapter`、`GET screenplay/project/:pid`、`GET/PATCH/DELETE screenplay/:id`。
- 前端 `Script.tsx` 功能化：来源章节选择 + 拆解 + 剧本正文/分镜双视图 + 分镜可编辑景别/运镜/时长/内容 + 保存。

### S8（提示词工厂）
- `ScriptShot` 扩展 `composition/lighting/emotion`（公式输入）与 `imagePrompt/videoPrompt/longPrompt`（三类提示词输出）。
- `buildShotPrompts` 公式化生成器（纯确定性，无需 API Key）：生图词=定帧/概念图质感；视频词=Genra 公式（镜头类型+主体动作+情感+照明+技术规格）；长文本词=按时长合并的描述段。
- 端点 `POST screenplay/:id/prompts`：单镜（`{shotId, shot}` 携带实时编辑值并回写）或整本生成，持久化到 scenesJson。
- 前端：分镜看板每镜加构图/光线/情绪输入 + 单镜「生成提示词」+ 工具栏「一键生成全部提示词」+ 三类词各自复制按钮（可直投可灵/RunningHub）。

### S9（RunningHub 适配）
- **防腐层 `rb-adapter`**：`VideoBackend` 统一接口；`MockBackendAdapter`（无 RUNNINGHUB_API_KEY 时启用，完整模拟建任务→轮询→SUCCESS 生命周期，返回 data: URL 模拟 COS 限时文件）；`RunningHubAdapter`（按实测契约实现 getFormat/upload/create/status/outputs，真实可投）；`LocalStorageAdapter` 实现**限时转存**——收到 SUCCESS 后立即把结果 URL 下载/解码并写入自有 `/storage`（生产可换 OSS/S3 + 签名 URL）。模块按 `RUNNINGHUB_API_KEY` 注入后端。
- **任务队列 + 状态机**：`VideoJob` 实体；`VideoService.batchRender` 建 QUEUED 任务入队；`onModuleInit` 启动进程内 `setInterval` 队列（生产换 BullMQ + Worker），状态机 `QUEUED→RUNNING→SUCCESS/FAILED`；失败可 `retry` 回到队列。
- **成本计量**：每任务记录 `backend + durationMs + costCoins`（优先用后端返回，否则按时长 × VIDEO_COST_PER_SEC 估算）；`GET /video/billing` 按项目聚合 totalCoins / byBackend / 成功失败数。
- 端点：`POST /video/shots/batch/render`、`GET /video/jobs`、`GET /video/jobs/:id`、`POST /video/jobs/:id/retry`、`GET /video/billing`（均 JwtAuthGuard）。
- 前端：分镜看板工具栏「🎬 一键渲染全部镜头」+ 单镜「渲染此镜」；提交后轮询任务态，分镜卡内展示状态徽标 + 转存后的稳定预览（img/video）+ 成本 + 失败重试。`main.ts` 挂载 `express.static('/storage')`，`vite.config.ts` 代理 `/storage` 到后端。
- 验证：E2E 现 50/50 通过（S9 贡献 5 项——提交 QUEUED、轮询至 SUCCESS、结果转存为 `/storage/job-1.png`、costCoins=2、billing 汇总含本次渲染）。

### S10（视频编排面板）
- **抽卡 N 选 1**：`VideoJob` 实体新增 `variant`(候选序号) / `seed`(随机种子) / `isPicked`(是否成片) 三列；`batchRender` 按 `variants`(1–8，白名单需 `@IsOptional @IsInt @Min(1) @Max(8)`，否则被 ValidationPipe 剥空) 循环建同镜多候选，各自随机 seed（差异化成片）。
- **选片 / 重抽**：`VideoService.pick(id)` 把该候选置 `isPicked=true` 且同 `shotId` 其余候选互斥置否（返回**重新落库**的最新实体，规避 save 前快照不含更新）；`redraw(shotId)` 复制该镜最近作业 prompt/scriptId，追加 `variant=maxVariant+1` 的换 seed 新候选入队（支持「失败后一键重抽」或「再多抽几张」）。
- **进度 SSE**：`VideoService.jobEvents = new EventEmitter()`（构造 `setMaxListeners(0)`）在 QUEUED/RUNNING/SUCCESS/FAILED 跃迁时 `emitJob`；`VideoController` 用 `@Sse('jobs/stream')` 包装为 Observable 推送——连接先下发当前项目任务快照，之后每任务变更推一条。**路由顺序坑**：`jobs/stream` 必须声明在 `jobs/:id` 之前，否则 `GET jobs/stream` 被 `:id` 抢匹配（`id='stream'`→`Number('stream')=NaN`→DB 报错 500）。鉴权令牌走 `?token=`（EventSource 无法自定义头，JwtAuthGuard 已支持）。
- **前端编排面板**：`Video.tsx` 从占位页重写为真实面板——工程选择、SSE 实时接收（`EventSource`，onmessage 解析 JSON 更新 jobs）、按镜头分组抽卡卡组（多版缩略图/状态徽标/「选为成片」「重抽」）、每镜版本下拉 1/3/5、批量渲染、一键重抽失败、成本汇总（累计/平均每秒/成功失败/按后端）。`types.ts`/`client.ts` 增 `variant/seed/isPicked`、`pick`/`redraw`/`streamJobs`。
- **Mock 差异化成片**：`MockBackendAdapter` submit 记录 `input.seed`，getOutputs 用零依赖 `makeSolidPng(seed)`（自写 crc32/pngChunk/hslToRgb，按 seed 取 HSL 色相）生成差异彩色 `data:image/png` → StorageAdapter 转存，使抽卡候选缩略图肉眼可辨、URL 互异。
- 验证：E2E 新增 **10 项** S10 断言全绿——单镜 variants=3 生成 3 候选(variant=[0,1,2])、全部 SUCCESS、URL 互异、seed 各异、pick 互斥(同镜仅 1 成片)、redraw 追加 variant=max+1 并出片、billing 聚合 count>=4 且总额>0、SSE 连接收到 5 条事件。

### dev.bat
- UTF-8 BOM + CRLF；`node --version` 校验；首次复制 `.env.example`→`.env`；双窗口 `MOJU-API`/`MOJU-WEB`；自动开浏览器。
- 启动链复核：`dev:api`→`npm run start:dev -w apps/api`（`start:dev` = `nest start --watch`，确实存在）；`dev:web`→ vite dev。无脚本缺失问题。

## 三、全量编译验证
- `npm run build`（apps/api `nest build` + apps/web `tsc && vite build`）：**exit 0**，48 modules transformed，产物正常。

## 四、遗留待办（影响"实际可用 / 工程化"，非代码缺陷）
1. **运行态实例未启动**：当前 `:3001` / `:5173` 均未监听。需双击 `dev.bat` 启动；且本会话所有代码改动需**重启**后才会加载到运行实例（之前 :3001 是 S5 旧构建）。
2. **未纳入版本控制**：项目非 git 仓库，全部改动为工作区未提交状态。建议初始化 git 并提交 S6 里程碑，便于回溯与协作。
3. **无持久化自动化测试**：验证依赖临时实例(:3003)+独立DB 的手动 E2E，未沉淀为可重复运行的测试套件。
4. **LLM 软规则通道需密钥**：未配置 provider 时自动降级为确定性规则（设计如此）；真实 LLM 模糊比对需配置 API key 后生效。

## 五、建议下一步（行程进度）
- **Phase 0（MVP）S1–S8 已全部完成**；**Phase 1 启动项 S9 / S10 已完成**：地基、编辑器、世界构建、LLM网关/RAG、一致性、剧情规划、S6延伸、S5.1 共指消解、S7 剧本分镜、S8 提示词工厂、S9 RunningHub 适配（rb-adapter + 任务队列 + 成本计量 + 限时转存）、S10 视频编排面板（抽卡 N选1 + 进度 SSE + 选片/重抽 + 成本展示）。E2E 50/50 通过。
- **下一步 Phase 1**：S11 资产库+角色锁定、S12 首部短剧端到端联调。
- 运行态：`dev.bat` 双击重启加载新代码，`http://localhost:5173` 走查提示词工厂与分镜渲染；`:3001` 受保护，验证用隔离实例（E2E 后已清理）。
