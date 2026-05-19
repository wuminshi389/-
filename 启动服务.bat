@echo off
chcp 65001 >nul
echo ========================================
echo   文化合规检测平台 - 一键启动
echo ========================================
echo.

cd /d "%~dp0"

echo [1/3] 检查端口...
netstat -ano | findstr ":8501" >nul
if %errorlevel% equ 0 (
    echo ⚠️  8501端口被占用，正在清理...
    for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":8501"') do (
        taskkill /F /PID %%a >nul 2>&1
    )
    timeout /t 2 >nul
)

echo [2/3] 检查依赖...
python -c "import torch, streamlit, ultralytics" >nul 2>&1
if %errorlevel% neq 0 (
    echo ⚠️  依赖不完整，正在安装...
    echo 这可能需要几分钟，请耐心等待...
    py -m pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu
    py -m pip install streamlit ultralytics pillow pandas
)

echo [3/3] 启动服务...
echo.
echo ========================================
echo   服务启动中，请稍候...
echo   访问地址: http://localhost:8501
echo   按 Ctrl+C 停止服务
echo ========================================
echo.

cd scripts
py -m streamlit run app_agent.py --server.headless true
pause
