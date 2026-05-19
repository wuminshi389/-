@echo off
chcp 65001 >nul
color 0C
cls

echo ================================================================
echo          出海电商文化冒犯检测 Agent - 环境检查
echo ================================================================
echo.

REM ========== 检查 Python ==========
echo [1/4] 检查 Python 安装...
python --version 2>&1
if %errorlevel% neq 0 (
    echo.
    echo [ERROR] 未检测到 Python!
    echo.
    echo 请按以下步骤安装 Python:
    echo   1. 访问: https://www.python.org/downloads/
    echo   2. 下载并安装 Python 3.8+
    echo   3. 安装时务必勾选 "Add Python to PATH"
    echo   4. 安装完成后重新运行此脚本
    echo.
    pause
    exit /b 1
) else (
    echo [OK] Python 已安装
)
echo.

REM ========== 检查 pip ==========
echo [2/4] 检查 pip...
pip --version 2>&1
if %errorlevel% neq 0 (
    echo.
    echo [ERROR] pip 未安装或未添加到 PATH!
    echo.
    pause
    exit /b 1
) else (
    echo [OK] pip 已安装
)
echo.

REM ========== 检查 Ollama ==========
echo [3/4] 检查 Ollama 安装...
where ollama 2>&1
if %errorlevel% neq 0 (
    echo [WARN] 未检测到 Ollama
    echo.
    echo 请按以下步骤安装 Ollama:
    echo   1. 访问: https://ollama.com/download/windows
    echo   2. 下载并安装 Ollama
    echo   3. 安装完成后重新运行此脚本
    echo.
    pause
    exit /b 1
) else (
    echo [OK] Ollama 已安装
)
echo.

REM ========== 检查 Ollama 服务 ==========
echo [4/4] 检查 Ollama 服务...
curl -s http://localhost:11434/api/tags >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARN] Ollama 服务未运行
    echo.
    echo 正在启动 Ollama 服务...
    start /B ollama serve
    timeout /t 5 >nul
    
    REM 再次检查
    curl -s http://localhost:11434/api/tags >nul 2>&1
    if %errorlevel% neq 0 (
        echo [ERROR] Ollama 服务启动失败!
        echo.
        echo 请手动启动 Ollama:
        echo   1. 打开新的命令行窗口
        echo   2. 输入: ollama serve
        echo   3. 保持此窗口打开
        echo   4. 重新运行此脚本
        echo.
        pause
        exit /b 1
    ) else (
        echo [OK] Ollama 服务已启动
    )
) else (
    echo [OK] Ollama 服务正在运行
)
echo.

REM ========== 检查模型 ==========
echo [附加] 检查 AI 模型...
ollama list 2>&1 | find "qwen2.5-vl:7b-instruct-q4_0" >nul
if %errorlevel% neq 0 (
    echo [WARN] 模型未安装
    echo.
    echo 是否需要现在下载模型？（约 4.7GB，需要 5-15 分钟）
    set /p answer=输入 Y 继续，输入 N 跳过: 
    if /i "%answer%"=="Y" (
        echo.
        echo 正在下载模型...
        ollama pull qwen2.5-vl:7b-instruct-q4_0
    )
) else (
    echo [OK] 模型已安装
)
echo.

REM ========== 检查依赖 ==========
echo [附加] 检查 Python 依赖...
pip show streamlit >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARN] Python 依赖未安装
    echo.
    echo 是否现在安装依赖？
    set /p answer=输入 Y 继续，输入 N 跳过: 
    if /i "%answer%"=="Y" (
        echo.
        echo 正在安装依赖...
        pip install -r scripts\requirements.txt
    )
) else (
    echo [OK] Python 依赖已安装
)
echo.

echo ================================================================
echo                    环境检查完成！
echo ================================================================
echo.
echo 如果所有检查都通过，你现在可以:
echo   1. 双击 run_fixed.bat（修复版启动脚本）
echo   2. 或者手动运行: cd scripts && streamlit run app.py
echo.
pause
