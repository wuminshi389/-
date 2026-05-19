import os
from pathlib import Path
from ultralytics import YOLO
import torch

print("=" * 60)
print("🚀 快速演示训练 - 5个epoch")
print("=" * 60)

# 检查环境
has_cuda = torch.cuda.is_available()
print(f"\n设备: {'GPU' if has_cuda else 'CPU'}")

# 数据集路径
dataset_path = Path("Religious dataset.v1i.yolov8")
print(f"数据集: {dataset_path.exists() and '✅ 找到' or '❌ 未找到'}")

if not dataset_path.exists():
    print("错误：找不到数据集！")
    exit(1)

# 加载模型
print("\n加载模型...")
model = YOLO('yolov8n.pt')

print("\n开始训练...")
results = model.train(
    data=str(dataset_path / 'data.yaml'),
    epochs=5,  # 快速演示版本
    imgsz=640,
    batch=16,  # 稍大的batch size
    device='cpu',
    project='runs/detect',
    name='quick_demo',
    patience=3,
    save=True,
    plots=True,
    exist_ok=True,
    workers=0  # Windows下避免多进程问题
)

print("\n" + "=" * 60)
print("✅ 快速训练完成！")
print("=" * 60)

# 验证模型
print("\n验证模型...")
metrics = model.val()
print(f"mAP50: {metrics.box.map50:.4f}")

print("\n🎉 演示完成！")
print("模型保存在: runs/detect/quick_demo/")
