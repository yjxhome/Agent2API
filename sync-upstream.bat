@echo off
chcp 65001 >nul
setlocal

rem ============================================================
rem  Agent2API 一键同步上游脚本
rem  流程: 添加 upstream -^> fetch -^> merge 到 main -^> push 到 Gitee
rem ============================================================

set REPO_DIR=C:\workSpace\Agent2API
set UPSTREAM_URL=https://github.com/aimod-cc/Agent2API.git
set BRANCH=main

cd /d "%REPO_DIR%" || (echo [错误] 找不到仓库目录 %REPO_DIR% & pause & exit /b 1)

rem ---- 1. 确保 upstream 远程存在 ----
git remote get-url upstream >nul 2>&1
if errorlevel 1 (
    echo [1/4] 添加 upstream 远程...
    git remote add upstream "%UPSTREAM_URL%" || goto :fail
) else (
    echo [1/4] upstream 远程已存在，跳过添加
)

rem ---- 2. 拉取上游更新 ----
echo [2/4] 拉取上游更新...
git fetch upstream --tags || goto :fail

rem ---- 3. 合并上游到本地分支 ----
echo [3/4] 合并 upstream/%BRANCH% 到本地 %BRANCH%...
git checkout %BRANCH% || goto :fail
git merge upstream/%BRANCH% || (
    echo.
    echo [冲突] 自动合并失败，请手动解决冲突后执行:
    echo   git add .
    echo   git commit
    echo   git push origin %BRANCH%
    pause
    exit /b 1
)

rem ---- 4. 推送回 Gitee ----
echo [4/4] 推送到 origin (Gitee^)...
git push origin %BRANCH% || goto :fail

echo.
echo ============ 同步完成 ============
pause
exit /b 0

:fail
echo.
echo [错误] 上一步执行失败，请检查上方输出
pause
exit /b 1
