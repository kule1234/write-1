# 墨剧 MOJU · 原创网文 / AI 短剧生产平台

「墨剧 MOJU」是一套从**原创网文 / 短剧 → 剧本分镜 → 提示词 → 视频产出 → 分发**的全链路 AI 生产线。
本仓库为**地基版（Sprint 0–1）**：搭建可运行的工程骨架，并把设计原型落地为真实的前后端。

> 设计语言、功能模块、技术架构详见前期文档：
> - `架构设计-原创网文与AI短剧生产平台.md`
> - `详细开发行程与实现规格.md`
> - `UI设计规范-墨剧MOJU.md` + `UI原型-墨剧MOJU.html`

---

## 工程结构

```
write-1/
├── package.json            # npm workspaces 根（apps/*）
├── .env.example            # 环境变量示例（复制为 .env）
├── docker-compose.yml      # 目标生产基础设施（Postgres+pgvector / Redis）
├── apps/
│   ├── api/                # 后端：NestJS + TypeORM + JWT
│   │   └── src/
│   │       ├── users/      # 用户
│   │       ├── auth/       # 鉴权（JWT 登录/注册）
│   │       ├── projects/   # 项目 CRUD（受 owner 隔离）
│   │       ├── chapters/   # 章节 CRUD + 字数/章节数自动同步
│   │       ├── seed/       # 启动注入演示数据
│   │       └── common/     # 守卫 / 装饰器 / 异常过滤器
│   └── web/                # 前端：Vite + React 19 + TS + React Router
│       └── src/
│           ├── styles/     # tokens.css（设计令牌）/ global.css（布局）
│           ├── components/ # Layout / Sidebar / Topbar
│           ├── api/        # fetch 客户端（自动带 Bearer、/api 代理）
│           └── pages/      # Dashboard(真实数据) / Write(真实章节) / World·Script·Video(设计占位)
```

## 技术栈

| 层 | 选型 | 说明 |
|----|------|------|
| 前端 | React 19 + Vite + TypeScript + React Router | 复用 `UI原型-墨剧MOJU.html` 的设计令牌 |
| 后端 | NestJS 10 + TypeScript | 模块化单体，边界清晰，未来按条件拆微服务 |
| ORM | TypeORM | 实体层可平滑从 sql.js（开发）切到 Postgres+pgvector（生产） |
| 鉴权 | `@nestjs/jwt` + 自定义 `JwtAuthGuard` | 无额外 passport 依赖 |
| 开发库 | sql.js（纯 JS/WASM，**零原生编译**，任何机器 `npm install` 都能装上） | 免 docker、免 Python/VS 编译工具；生产切 Postgres 仅改 `.env` |
| 生产库 | Postgres + pgvector（向量）/ Redis（队列） | 见 `docker-compose.yml` |

## 环境要求

- Node ≥ 20（当前环境：v22.22.2）
- npm ≥ 10（无需 pnpm）
- 本地开发**不需要** docker，也**不需要** Python/VS 编译工具（数据库用纯 JS 的 sql.js）

## 安装与运行

```bash
# 1) 根目录安装全部 workspace 依赖
npm install

# 2) 配置环境变量（首次）
cp .env.example .env

# 3) 启动后端（端口 3001，含 Swagger 文档 /docs）
npm run dev:api

# 4) 另开终端启动前端（端口 5173，已配置 /api 代理到 3001）
npm run dev:web
```

打开 http://localhost:5173 即可看到应用。Dashboard 会自动用演示账号登录并拉取后端数据。

### 演示账号（Seed 注入）

- 用户名：`seven`
- 密码：`moju123456`

已自动创建《醉穿水浒，我们仨把梁山玩坏了！》项目及 3 个章节。

### API 速览

| 方法 | 路径 | 说明 |
|------|------|------|
| POST | `/api/auth/register` | 注册 |
| POST | `/api/auth/login` | 登录，返回 `access_token` |
| GET | `/api/projects` | 当前用户项目列表 |
| POST | `/api/projects` | 新建项目 |
| GET/PATCH/DELETE | `/api/projects/:id` | 项目详情 / 更新 / 删除 |
| GET | `/api/chapters/project/:projectId` | 某项目章节列表 |
| POST | `/api/chapters` | 新建章节（自动同步项目字数/章节数） |
| GET/PATCH/DELETE | `/api/chapters/:id` | 章节详情 / 更新 / 删除 |

Swagger 交互文档：http://localhost:3001/docs

## 切换到生产数据库（Postgres + pgvector）

```bash
# 1) 启动基础设施
docker compose up -d

# 2) 修改 .env
DB_TYPE=postgres
DB_HOST=localhost
DB_PORT=5432
DB_USER=moju
DB_PASS=moju
DB_NAME=moju
```

代码无需改动（`TypeOrmModule.forRoot` 已按 `DB_TYPE` 自动切换驱动；后期把 `synchronize:true`
改为 migration 即可）。pgvector 将在后续「长文本一致性 / RAG」Sprint 用于向量召回。

---

## ⚠️ 关于本机「删除守卫」的注意点

当前机器对所有 node 进程注入了 `genie-safe-delete` 删除守卫（拦截 `fs.rm/unlink/rmdir`）。
请**不要**使用 `env -u NODE_OPTIONS` 来跑 node/npm（会导致进程静默空跑、零输出）。

- `npm install` / `npm run build` 可能因此变慢（守卫会拦截部分删除并超时），但**不会损坏文件**，耐心等待即可；
  若仍异常，可在非受控环境执行安装，或联系管理员确认。
- 后端 `nest-cli.json` 已设 `"deleteOutDir": false`，避免 `nest build` 触发的目录删除被守卫拦截。
- 守卫**只拦删除、不拦写文件**，因此代码编辑、构建产物生成均正常。

---

## 已落地 vs 待建设（路线图对照）

| 阶段 | 内容 | 状态 |
|------|------|------|
| Sprint 0 地基 | Monorepo / Auth / Projects / Chapters / Seed / 设计令牌外壳 | ✅ 本版已完成 |
| Sprint 2 编辑器 | 三栏编辑器（可写）、SSE 流式续写 | 前端 Workbench 已搭，编辑器为只读预览，待接入 |
| Sprint 3–5 世界构建 | 角色卡 / 关系图谱 / 一致性 Agent | 前端为设计占位，后端待建 |
| Sprint 7–12 视频链路 | 剧本/分镜生成、RunningHub 适配器、视频编排 | 前端为设计占位，后端待建 |

下一步建议：先让后端 API 跑起来，验证 Dashboard/Write 真实数据流通；随后进入 Sprint 2 把编辑器改造为可写并接入 SSE 流式续写。
