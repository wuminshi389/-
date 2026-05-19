import os
from pathlib import Path
from ultralytics import YOLO
import torch

print("=" * 60)
print("🚀 完整11类别训练 - 宗教符号检测模型")
print("=" * 60)

has_cuda = torch.cuda.is_available()
print(f"\n设备: {'GPU' if has_cuda else 'CPU'}")

dataset_path = Path("Religious_Agent_Safety_Handover_2026")
print(f"数据集: {dataset_path.exists() and '✅ 找到' or '❌ 未找到'}")

if not dataset_path.exists():
    print("错误：找不到数据集！")
    exit(1)

print("\n加载预训练模型...")
model = YOLO('yolov8n.pt')

print("\n开始训练...")
print("类别列表: ['aum', 'crescent_and_star', 'menorah', 'star_of_david', 'swastika', 'cross', 'buddha', 'pig', 'nazi_swag', 'blackface', 'kkk']")

results = model.train(
    data=str(dataset_path / 'data.yaml'),
    epochs=50,
    imgsz=640,
    batch=16,
    device='cpu',
    project='runs/detect',
    name='full_11class',
    patience=10,
    save=True,
    plots=True,
    exist_ok=True,
    workers=0,
    lr0=0.01,
    weight_decay=0.0005,
    momentum=0.937,
    augment=True
)

print("\n" + "=" * 60)
print("✅ 训练完成！")
print("=" * 60)

print("\n验证模型...")
metrics = model.val()
print(f"总体 mAP50: {metrics.box.map50:.4f}")
print(f"总体 mAP50-95: {metrics.box.map:.4f}")

print("\n🎉 训练完成！")
print("模型保存在: runs/detect/full_11class/weights/")