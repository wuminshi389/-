@echo off
chcp 65001 >nul
title 文化合规检测平台 - 一键启动

echo ========================================
echo   🏭 文化合规检测平台 - 一键启动器
echo ========================================
echo.

cd /d "%~dp0"

REM 检查Python是否安装
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ 错误: 未找到Python，请先安装Python！
    echo    下载地址: https://www.python.org/downloads/
    pause
    exit /b 1
)

echo [1/4] 检查Python环境...
python --version
echo ✅ Python已安装

echo.
echo [2/4] 检查并安装依赖...
python -c "import torch, streamlit, ultralytics" >nul 2>&1
if %errorlevel% neq 0 (
    echo ⚠️  依赖不完整，正在自动安装...
    echo    这可能需要5-10分钟，请耐心等待...
    echo.
    
    REM 安装基础依赖
    echo 正在安装PyTorch（CPU版）...
    py -m pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu
    
    REM 安装其他依赖
    echo 正在安装其他依赖...
    py -m pip install -r requirements.txt
    
    echo ✅ 依赖安装完成
) else (
    echo ✅ 依赖检查通过
)

echo.
echo [3/4] 检查并清理端口...
netstat -ano | findstr ":8501" >nul
if %errorlevel% equ 0 (
    echo ⚠️  8501端口被占用，正在清理...
    for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":8501"') do (
        taskkill /F /PID %%a >nul 2>&1
    )
    timeout /t 2 >nul
)
echo ✅ 端口准备就绪

echo.
echo [4/4] 启动服务...
echo ========================================
echo   🚀 服务启动中，请稍候...
echo   🌐 访问地址: http://localhost:8501
echo   ⚠️  请勿关闭此窗口！
echo   📝 按 Ctrl+C 可停止服务
echo ========================================
echo.

cd scripts
py -m streamlit run app_agent.py --server.headless true

pause
