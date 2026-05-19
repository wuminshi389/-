
import os
from pathlib import Path
from ultralytics import YOLO
import torch

print("=" * 60)
print("开始检查环境和数据")
print("=" * 60)

# 检查CUDA
has_cuda = torch.cuda.is_available()
print(f"\nCUDA可用: {has_cuda}")
if has_cuda:
    print(f"GPU: {torch.cuda.get_device_name(0)}")
else:
    print("将使用CPU训练（会比较慢）")

# 检查宗教数据集
dataset_path = Path("Religious dataset.v1i.yolov8")
if dataset_path.exists():
    print(f"\n找到数据集: {dataset_path}")
    
    # 统计图片数量
    splits = ['train', 'valid', 'test']
    for split in splits:
        img_dir = dataset_path / split / 'images'
        if img_dir.exists():
            images = list(img_dir.glob("*.jpg")) + list(img_dir.glob("*.png"))
            print(f"  {split}: {len(images)} 张图片")
else:
    print("未找到数据集")

print("\n" + "=" * 60)
print("开始训练宗教符号模型（演示流程）")
print("=" * 60)

# 加载模型
model = YOLO('yolov8n.pt')

# 训练参数
results = model.train(
    data=str(dataset_path / 'data.yaml'),
    epochs=10,  # 先训练10个epoch演示
    imgsz=640,
    batch=8,
    device='0' if has_cuda else 'cpu',
    project='models',
    name='religious_training_demo',
    patience=5,
    save=True,
    plots=True,
    exist_ok=True
)

print("\n" + "=" * 60)
print("训练完成！")
print("=" * 60)

# 验证模型
print("\n开始验证...")
metrics = model.val()
print(f"mAP50: {metrics.box.map50:.4f}")

print("\n✅ 训练流程验证成功！")
print("\n下一步:")
print("1. 准备服装检测数据集（Roboflow下载或自己标注）")
print("2. 替换数据集路径，重新运行训练")
print("3. 训练完成后模型将保存在 models/ 文件夹")

