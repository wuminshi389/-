# 文化合规检测 - 知识增强指南

## 📊 更新总结

| 项目 | 更新前 | 更新后 | 提升 |
|------|--------|--------|------|
| **YOLO符号规则** | 5个 | 11个 | +120% |
| **LLM意象规则** | 约12条 | 18条 | +50% |
| **数据库规则数** | 51条 | 80条 | +57% |

---

## 🗂️ 规则库扩展

### 新增YOLO符号规则（6个）
1. **十字架** - 基督教符号，伊斯兰国家敏感
2. **佛像** - 佛教/印度教神像，伊斯兰国家冒犯
3. **猪/猪肉** - 伊斯兰文化严格禁食，极高风险
4. **纳粹符号** - 全球多地法律禁止，极端冒犯
5. **黑脸妆容** - 美国种族歧视象征，极端冒犯
6. **三K党符号** - 种族仇恨符号，极端冒犯

### 完整符号列表（11个）
- aum（奥姆符号）
- crescent_and_star（星月符号）
- menorah（犹太烛台）
- star_of_david（大卫之星）
- swastika（万字符号）
- **cross（十字架）** ← 新增
- **buddha（佛像）** ← 新增
- **pig（猪/猪肉）** ← 新增
- **nazi_swag（纳粹符号）** ← 新增
- **blackface（黑脸妆容）** ← 新增
- **kkk（三K党符号）** ← 新增

---

## 📦 新增工具

### 1. `scripts/label_tool.py` - 半自动标注工具
用于标注新图片来训练YOLO模型

```bash
python scripts/label_tool.py
```

### 2. `scripts/update_rules_db.py` - 数据库同步工具
将 `cultural_rules.py` 中的规则同步到 SQLite 数据库

```bash
python scripts/update_rules_db.py
```

### 3. `scripts/knowledge_enhancer.py` - 知识增强工具
将规则库导出为LLM友好的格式

```bash
python scripts/knowledge_enhancer.py
```

---

## 📤 导出的知识库

### `references/knowledge_base_export.txt`
LLM友好的文本格式，包含：
- 完整的11个符号规则
- 完整的18个意象规则
- 检测指南
- 市场特定建议

### `references/knowledge_base.json`
结构化JSON格式，便于程序读取

---

## 🧠 本地LLM增强方案

### 方案1：知识库注入（推荐）
将 `knowledge_base_export.txt` 的内容作为**系统提示词**的一部分：

```python
# 在 detect_with_agent.py 中修改
system_prompt = """
You are a cultural compliance inspector.

KNOWLEDGE BASE:
{knowledge_base_content}

ANALYSIS PROCESS:
1. Scan for symbols from knowledge base
2. Analyze imagery context
3. Combine results
"""
```

### 方案2：Few-Shot Learning
创建几个示例检测结果，帮助模型理解预期格式：

```
Example 1:
Image: Contains swastika
Output: 
- Detected: Swastika (critical)
- Risk: Critical
- Suggestion: Remove immediately

Example 2:
Image: Contains Buddha statue in Middle East context
Output:
- Detected: Buddha (high)
- Risk: High
- Suggestion: Remove or adjust context
```

### 方案3：RAG（检索增强生成）
对于更大的规则库，可以实现简单的检索系统：
1. 索引所有规则
2. 检测时检索相关规则
3. 注入到LLM上下文中

---

## 🎯 当前系统架构

```
输入图片
    │
    ├─→ YOLOv8检测（11个符号）
    │       └─→ 视觉符号检测
    │
    └─→ LLM规则分析（80条规则）
            └─→ 语义+上下文分析
                └─→ 使用增强的知识库
```

---

## 📝 下一步建议

### 短期（立即可用）
✅ **LLM增强已就绪** - 使用导出的知识库增强本地模型
✅ **规则库已扩展** - 80条规则已同步到数据库

### 中期（需要少量数据）
📊 **Few-Shot示例** - 收集10-20个标注检测结果
🔧 **提示调优** - 根据实际效果调整提示词

### 长期（需要较多数据）
🎓 **YOLO模型重训** - 标注100-200张图片，扩展到11个类别
🤖 **模型微调** - 使用特定领域数据微调本地LLM

---

## 🚀 如何使用

### 方式1：直接使用（无需标注）
系统已经可以通过LLM规则库识别新增的6个类别，启动服务即可：

```bash
# 使用一键启动
一键启动.bat
```

### 方式2：增强LLM（推荐）
1. 查看 `references/knowledge_base_export.txt`
2. 将其内容整合到 `detect_with_agent.py` 的提示词中
3. 重启服务，LLM检测能力将大幅提升

### 方式3：完全重训（需要标注）
1. 使用 `scripts/label_tool.py` 标注图片
2. 更新 `Religious_Agent_Safety_Handover_2026/data.yaml` 配置
3. 使用 `scripts/train_model.py` 重新训练

---

## 📈 性能提升预期

| 方案 | 符号检测能力 | 规则理解能力 | 所需资源 |
|------|-------------|-------------|---------|
| **当前方案** | 5个YOLO + LLM辅助 | 80条规则 | 无需额外数据 |
| **LLM增强** | 11个（通过LLM） | 80条规则 + 结构知识 | 仅提示词调整 |
| **完全重训** | 11个YOLO + LLM | 80条规则 | 100-200标注图片 |

---

## 💡 核心要点

1. **规则库已扩展到80条** - 新增29条规则，涵盖更多场景
2. **知识库已导出** - LLM友好格式，易于整合
3. **无需大量数据** - 通过提示工程和知识库注入即可提升
4. **渐进式改进** - 可以分阶段实施，无需一次性完成

---

**最后更新**: 2026-05-16
**知识库版本**: 2.0
