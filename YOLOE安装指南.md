# 升级指南

## 问题原因

你的ultralytics版本（8.4.50）虽然可以运行YOLOv8，但`text_prompt`参数不可用，意味着YOLOE开放词汇检测功能未正确安装。

## 解决方案

### 方案A：升级到最新版（推荐）

```bash
pip install ultralytics --upgrade
```

升级后运行测试：
```bash
python e:\culture-compliance-checker\scripts\download_yoloe.py
```

### 方案B：回退到LLM分析（无需升级）

既然YOLOE不可用，我们可以直接使用**LLM分析**来检测佛像等复杂类别：
- LLM能通过视觉理解准确识别佛像
- 不需要额外的模型安装
- 在大多数场景下准确性更高

**使用方式**：
1. 开启**LLM分析**选项
2. 关闭YOLOv8和YOLOE选项（或只保留YOLOv8检测5个已知类别）
3. 上传佛像图片进行检测

### 方案C：标注数据训练YOLO（最准确）

如果需要高准确率，可以：
1. 标注佛像、十字架等6个新类别的图片
2. 训练自定义YOLO模型
3. 获得最准确的检测效果

## 推荐操作顺序

1. **立即可用**：开启LLM分析，上传佛像图片测试
2. **快速修复**：运行 `pip install ultralytics --upgrade`，然后测试YOLOE
3. **长期方案**：标注数据训练自定义模型
