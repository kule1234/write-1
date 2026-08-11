@echo off
chcp 65001 >nul 2>&1
setlocal
cd /d "%~dp0"

title 墨剧 MOJU · 一键开发启动器
cls
echo ============================================================
echo            墨剧 MOJU · 本地开发一键启动
echo ============================================================
echo.

:: 0) 环境检查：Node.js
where node >nul 2>&1
if errorlevel 1 (
  echo [错误] 未检测到 Node.js。请先安装 Node.js >= 20：https://nodejs.org
  echo 安装完成后重新双击本文件即可。
  goto end
)
set "NODE_VERSION="
for /f "tokens=*" %%v in ('node --version') do set "NODE_VERSION=%%v"
if not defined NODE_VERSION (
  echo [错误] 检测到 node 命令，但无法获取版本。请确认 Node.js 已正确安装。
  goto end
)
echo [环境] Node 已就绪：%NODE_VERSION%

:: 1) 依赖安装（仅首次 / node_modules 缺失时）
if not exist "node_modules" (
  echo.
  echo [1/4] 首次运行，正在安装依赖（受本机删除守卫影响可能稍慢，属正常）...
  call npm install
  if errorlevel 1 (
    echo [错误] 依赖安装失败，请查看上方日志后重试。
    goto end
  )
) else (
  echo.
  echo [1/4] 依赖已存在，跳过安装。
)

:: 2) 环境变量（缺失则从示例复制；含 LLM / RAG 配置位）
if not exist ".env" (
  echo [2/4] 复制 .env.example 到 .env（首次运行）...
  copy .env.example .env >nul
) else (
  echo [2/4] .env 已存在，跳过。
)

:: 3) 端口占用友好提示（仅提醒，不强制）
echo [3/4] 检查常用端口...
powershell -NoProfile -Command "$p=@(3001,5173)|%%{if(Get-NetTCPConnection -LocalPort $_ -State Listen -ErrorAction SilentlyContinue){$_}}; if($p){Write-Host ('  [WARN] port '+($p -join ',')+' already in use')} else {Write-Host '  [OK] ports 3001/5173 free'}"

:: 4) 启动服务（各自独立窗口，cmd /k 保持打开以显示实时日志）
echo [4/4] 启动服务...
echo   - 后端 API  :3001  (窗口标题 MOJU-API)
echo   - 前端 Web  :5173  (窗口标题 MOJU-WEB)
start "MOJU-API" cmd /k "npm run dev:api"
start "MOJU-WEB" cmd /k "npm run dev:web"

:: 等待服务就绪后打开浏览器（首次 NestJS 编译约 10-30 秒）
echo.
echo 正在等待服务启动（首次编译约 10-30 秒）...
timeout /t 12 >nul
start "" http://localhost:5173

echo.
echo ============================================================
echo   启动完成！
echo   - 前端界面 : http://localhost:5173
echo   - 后端 API : http://localhost:3001/api
echo   - 接口文档 : http://localhost:3001/docs
echo   - 演示账号 : seven / moju123456
echo.
echo   关闭「MOJU-API」「MOJU-WEB」两个窗口即可停止服务。
echo   若打开页面空白，稍候刷新几次（后端首次编译较慢）。
echo ============================================================
echo 按任意键关闭本启动窗口（不影响已启动的服务）...
pause >nul
exit /b 0

:end
echo.
echo 按任意键退出...
pause >nul
exit /b 1
