# 文化合规检测平台 - PowerShell快速启动脚本
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  文化合规检测平台 - 快速启动" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $PSScriptRoot

# 1. 检查并清理8501端口
Write-Host "[1/3] 检查端口..." -ForegroundColor Yellow
$portProcess = netstat -ano | Select-String ":8501"
if ($portProcess) {
    Write-Host "⚠️  8501端口被占用，正在清理..." -ForegroundColor Yellow
    $pids = $portProcess -split '\s+' | Where-Object { $_ -match '^\d+$' } | Select-Object -Last 1
    if ($pids) {
        Stop-Process -Id $pids -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 2
    }
}

# 2. 检查Python环境和依赖
Write-Host "[2/3] 检查依赖..." -ForegroundColor Yellow
try {
    python -c "import torch, streamlit, ultralytics" 2>$null
    Write-Host "✅ 依赖检查通过" -ForegroundColor Green
} catch {
    Write-Host "⚠️  依赖不完整，正在安装..." -ForegroundColor Yellow
    Write-Host "   这可能需要几分钟，请耐心等待..." -ForegroundColor Gray
    py -m pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu
    py -m pip install streamlit ultralytics pillow pandas
}

# 3. 启动服务
Write-Host "[3/3] 启动服务..." -ForegroundColor Yellow
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  服务启动中，请稍候..." -ForegroundColor Cyan
Write-Host "  访问地址: http://localhost:8501" -ForegroundColor Green
Write-Host "  按 Ctrl+C 停止服务" -ForegroundColor Gray
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location scripts
py -m streamlit run app_agent.py --server.headless true
