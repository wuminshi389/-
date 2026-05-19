@echo off
chcp 65001 >nul
echo ========================================
echo   🩺 文化合规检测平台 - 环境诊断
echo ========================================
echo.

set "PYTHON_OK=0"
set "PORT_OK=0"
set "PROC_OK=0"
set "OLLAMA_OK=0"
set "DEPS_OK=0"

echo [1/5] 检查Python环境...
python --version
if %errorlevel% equ 0 (
    echo ✅ Python正常
    set "PYTHON_OK=1"
) else (
    echo ❌ Python未安装
    goto :summary
)

echo.
echo [2/5] 检查8501端口...
netstat -ano | findstr ":8501" >nul
if %errorlevel% equ 0 (
    echo ✅ 8501端口已占用（服务可能在运行）
    set "PORT_OK=1"
) else (
    echo ⚠️  8501端口空闲
)

echo.
echo [3/5] 检查Streamlit进程...
tasklist | findstr -i streamlit >nul
if %errorlevel% equ 0 (
    echo ✅ Streamlit进程存在
    set "PROC_OK=1"
) else (
    echo ⚠️  Streamlit进程不存在
)

echo.
echo [4/5] 检查Ollama服务...
curl -s http://localhost:11434/api/tags >nul 2>&1
if %errorlevel% equ 0 (
    echo ✅ Ollama服务可用
    set "OLLAMA_OK=1"
) else (
    echo ❌ Ollama服务不可用
    echo    请先运行: ollama serve
)

echo.
echo [5/5] 检查Python依赖...
python -c "import torch, streamlit, ultralytics; print('✅ 所有依赖正常')" 2>nul
if %errorlevel% equ 0 (
    echo ✅ 所有依赖正常
    set "DEPS_OK=1"
) else (
    echo ❌ 依赖不完整
    echo    请运行: 一键启动.bat
    echo    或手动安装:
    echo    py -m pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu
    echo    py -m pip install streamlit ultralytics pillow pandas
)

:summary
echo.
echo ========================================
echo   📊 诊断报告
echo ========================================
echo.
echo 项目目录: %cd%
echo.
echo 检查项              状态
echo ----------------------------
echo Python环境          %if %PYTHON_OK% equ 1 (echo ✅) else (echo ❌)
echo 8501端口           %if %PORT_OK% equ 1 (echo ✅) else (echo ⚠️)
echo Streamlit进程       %if %PROC_OK% equ 1 (echo ✅) else (echo ⚠️)
echo Ollama服务          %if %OLLAMA_OK% equ 1 (echo ✅) else (echo ❌)
echo Python依赖          %if %DEPS_OK% equ 1 (echo ✅) else (echo ❌)
echo.

if %PYTHON_OK% equ 1 if %DEPS_OK% equ 1 (
    echo 🚀 环境检查通过！
    echo    运行 一键启动.bat 即可启动服务
) else (
    echo ⚠️  环境存在问题，请根据上面的提示修复
)

echo.
pause
