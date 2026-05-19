---
name: culture-compliance-checker
description: >
  出海电商文化冒犯检测 Agent。上传商品图片，自动识别宗教、符号、色彩、文字、手势等文化禁忌风险，
  输出风险等级、违规原因和改进建议。支持本地部署，数据不流出。
  触发词：文化合规检测、出海合规、图片冒犯检测、cultural compliance、culture check。
---

# 出海电商文化冒犯检测 Agent

本地部署的多模态文化合规检测系统，用于跨境电商商品图片的自动化合规检查。

## 核心能力

- **本地部署**：所有数据和模型不流出本地，保护商业机密
- **批量检测**：支持单张或批量图片上传和检测
- **多市场支持**：中东、欧美、东南亚等主流出海市场
- **多维度检测**：宗教符号、手势、色彩、文字、场景、服饰等
- **可解释输出**：风险等级 + 违规原因 + 改进建议
- **规则库兜底**：本地 SQLite 规则库 + 多模态模型双校验

## 技术架构

```
用户上传图片 → 预处理层 → 多模态推理层 → 规则匹配层 → 决策输出层 → 日志/迭代层
```

### 技术栈

- **前端**：Streamlit（快速原型）/ Vue + Element Plus（生产）
- **后端**：Python FastAPI（MVP）→ Java Spring Boot（生产）
- **模型**：Qwen2.5-VL-7B-Instruct（Ollama 本地部署）
- **数据库**：SQLite（规则库 + 日志）→ PostgreSQL（生产）
- **图像处理**：OpenCV、Pillow

## 使用场景

### 场景 1：快速验证（MVP）

用户上传单张商品图片，选择目标市场，获取合规检测报告。

**触发方式**：
- "帮我检测这张图片在中东市场是否合规"
- "文化合规检测"
- "这张商品图有没有文化禁忌"

**输出内容**：
- 风险等级（低/中/高）
- 是否可用（是/否）
- 违规点列表（具体元素 + 原因）
- 改进建议

### 场景 2：批量检测

用户上传多张商品图片（或指定文件夹），批量生成检测报告。

**触发方式**：
- "批量检测这些图片"
- "帮我检查整个产品线的合规性"

**输出内容**：
- 每张图片的检测结果
- 汇总报告（通过率、高风险项统计）
- 导出 PDF/Excel 报告

### 场景 3：规则库管理

用户查看、添加、修改本地文化禁忌规则库。

**触发方式**：
- "添加一条沙特市场的合规规则"
- "查看当前的规则库"

## 实现步骤

### Step 1: 环境准备

1. 安装 Ollama：下载并安装 [Ollama](https://ollama.com/)
2. 拉取多模态模型：
   ```bash
   ollama pull qwen2.5-vl:7b-instruct-q4_0
   ```
3. 安装 Python 依赖：
   ```bash
   pip install streamlit ollama pillow opencv-python sqlite3
   ```

### Step 2: 初始化规则库

创建 SQLite 数据库，导入核心市场的文化禁忌规则：

```python
import sqlite3

def init_db():
    conn = sqlite3.connect('culture_rules.db')
    c = conn.cursor()
    c.execute('''CREATE TABLE IF NOT EXISTS rules
                 (country_code text, category text, keyword text, 
                  risk_level text, reason text, suggest text)''')
    
    # 示例规则（沙特市场）
    rules = [
        ('SA', '宗教符号', '星月', '高', 
         '星月符号易被误解为伊斯兰宗教标识', 
         '替换为无宗教关联的几何图形'),
        ('SA', '色彩禁忌', '绿色', '中',
         '绿色在伊斯兰文化中具有神圣意义',
         '避免使用大面积绿色作为主色调'),
        ('SA', '服饰禁忌', '暴露', '高',
         '不符合伊斯兰服饰规范',
         '使用符合当地文化的模特服饰'),
    ]
    
    c.executemany('INSERT INTO rules VALUES (?, ?, ?, ?, ?, ?)', rules)
    conn.commit()
    conn.close()
```

### Step 3: 核心检测代码

```python
import ollama
from PIL import Image
import sqlite3

def detect_image(image_path, country_code):
    """调用本地多模态模型进行文化合规检测"""
    
    # 构建 Prompt
    prompt = f"""你是跨境电商文化合规检测专家，目标市场是【{country_code}】。
    
任务：分析图片中的所有视觉元素，判断是否存在文化冒犯/合规风险。

重点检查：
1. 宗教符号（如星月、十字架、佛像、宗教文字）
2. 敏感手势（如竖中指、OK手势在巴西的禁忌含义）
3. 色彩禁忌（如中东的绿色、泰国的黄色、欧美黑白的丧文化）
4. 文字/图案侵权（如国旗、国徽、商标、版权图案）
5. 场景/服饰冒犯（如宗教场所背景、不当着装）

输出格式（严格按JSON输出）：
{{
  "risk_level": "低/中/高",
  "is_safe": true/false,
  "violations": [
    {{
      "element": "具体元素",
      "reason": "违规原因",
      "suggest": "改进建议"
    }}
  ],
  "overall_suggest": "总体改进建议"
}}
"""
    
    # 调用本地模型
    response = ollama.chat(
        model='qwen2.5-vl:7b-instruct-q4_0',
        messages=[{'role': 'user', 'content': prompt, 'images': [image_path]}],
        format='json'  # 强制输出 JSON
    )
    
    return response['message']['content']

def match_rules(detect_result, country_code):
    """与本地规则库匹配，二次校验"""
    conn = sqlite3.connect('culture_rules.db')
    c = conn.cursor()
    
    # 提取检测结果中的关键词
    violations = detect_result.get('violations', [])
    
    matched_rules = []
    for violation in violations:
        element = violation.get('element', '')
        # 在规则库中搜索匹配
        c.execute('''SELECT * FROM rules 
                     WHERE country_code=? AND keyword LIKE ?''', 
                  (country_code, f'%{element}%'))
        matched_rules.extend(c.fetchall())
    
    conn.close()
    return matched_rules
```

### Step 4: Streamlit 界面

```python
import streamlit as st
import tempfile
from PIL import Image

def main():
    st.set_page_config(page_title="文化合规检测 Agent", layout="wide")
    st.title("🛡️ 出海电商文化冒犯检测 Agent")
    
    # 侧边栏：市场选择
    st.sidebar.header("检测配置")
    target_market = st.sidebar.selectbox(
        "选择目标市场",
        ["沙特 (SA)", "美国 (US)", "印尼 (ID)", "阿联酋 (AE)", "德国 (DE)"]
    )
    country_code = target_market.split('(')[1].strip(')')
    
    # 主界面：图片上传
    uploaded_files = st.file_uploader(
        "上传商品图片",
        type=['jpg', 'png', 'webp'],
        accept_multiple_files=True
    )
    
    if uploaded_files:
        st.info(f"已上传 {len(uploaded_files)} 张图片")
        
        if st.button("🚀 开始批量检测", type="primary"):
            results = []
            
            for idx, uploaded_file in enumerate(uploaded_files):
                with st.spinner(f"正在检测第 {idx+1}/{len(uploaded_files)} 张图片..."):
                    # 保存临时文件
                    with tempfile.NamedTemporaryFile(delete=False, suffix='.jpg') as tmp:
                        tmp.write(uploaded_file.getvalue())
                        tmp_path = tmp.name
                    
                    # 调用检测
                    result = detect_image(tmp_path, country_code)
                    matched_rules = match_rules(result, country_code)
                    
                    results.append({
                        'filename': uploaded_file.name,
                        'result': result,
                        'matched_rules': matched_rules
                    })
            
            # 展示结果
            st.success("检测完成！")
            for res in results:
                with st.expander(f"📸 {res['filename']}"):
                    col1, col2 = st.columns([1, 2])
                    with col1:
                        st.image(res['filename'])
                    with col2:
                        st.json(res['result'])
            
            # 导出报告
            if st.button("📥 导出检测报告"):
                export_report(results, country_code)

if __name__ == "__main__":
    init_db()
    main()
```

## 规则库参考

### 中东市场（沙特、阿联酋）

| 类别 | 关键词 | 风险等级 | 原因 |
|------|--------|----------|------|
| 宗教符号 | 星月、十字架、佛像 | 高 | 宗教信仰敏感 |
| 色彩 | 绿色（大面积） | 中 | 伊斯兰神圣色彩 |
| 服饰 | 暴露、泳装 | 高 | 不符合伊斯兰规范 |
| 文字 | 阿拉伯文拼写错误 | 高 | 宗教文字需准确 |

### 欧美市场（美国、德国）

| 类别 | 关键词 | 风险等级 | 原因 |
|------|--------|----------|------|
| 历史符号 | 纳粹标志、 Confederacy 旗 | 高 | 种族歧视历史 |
| 手势 | 竖中指、OK 手势 | 中 | 冒犯性手势 |
| 种族 | 种族刻板印象 | 高 | 种族歧视 |
| 性别 | 性别刻板印象 | 中 | 性别歧视 |

### 东南亚市场（印尼、马来西亚）

| 类别 | 关键词 | 风险等级 | 原因 |
|------|--------|----------|------|
| 宗教 | 猪、酒精、非清真食品 | 高 | 伊斯兰教禁忌 |
| 服饰 | 暴露 | 中 | 穆斯林文化 |
| 左手 | 左手递物品 | 低 | 左手不洁 |

## 优化建议

### 1. 降低误判率

- **规则库兜底**：高风险项（国旗、纳粹符号）直接用规则库拦截
- **多市场 Prompt**：为不同市场定制 Prompt
- **人工复核**：添加"标记误判"按钮，收集反馈数据

### 2. 提升检测速度

- **模型量化**：使用 INT4/INT8 量化模型
- **批量推理**：使用 vLLM 或 llama.cpp 加速
- **异步处理**：批量检测时使用多线程/协程

### 3. 增强功能

- **自动修复建议**：集成图像编辑模型，自动生成合规版本
- **多轮对话**：支持"帮我修改这张图"的对话式修复
- **API 接口**：提供 REST API，对接现有电商系统

## 输出模板

检测完成后，生成如下格式的报告：

```markdown
# 文化合规检测报告

- **图片**：product_001.jpg
- **目标市场**：沙特 (SA)
- **检测时间**：2026-05-12 17:48:00

## 检测结果

- **风险等级**：🔴 高风险
- **是否可用**：❌ 否

## 违规点

1. **宗教符号 - 星月图案**
   - 原因：星月符号易被误解为伊斯兰宗教标识
   - 建议：替换为无宗教关联的几何图形

2. **服饰 - 模特穿着短裙**
   - 原因：不符合伊斯兰服饰规范
   - 建议：更换为长袖长裙的模特服饰

## 改进建议

建议使用中性几何图案替代宗教符号，并更换符合当地文化的模特服饰。
```

## 常见问题

### Q1: 本地模型跑不动怎么办？

**A**: 
1. 使用量化版本：`ollama pull qwen2.5-vl:7b-instruct-q4_0`（INT4 量化）
2. 降低分辨率：预处理时将图片 resize 到 448×448
3. 使用更小的模型：Phi-3-vision（3.8B 参数）

### Q2: 如何收集更多文化规则？

**A**:
1. 公开资料：亚马逊全球开店合规指南、速卖通出海禁忌手册
2. 用户反馈：添加"误报/漏报"标记功能
3. 平台案例：收集电商平台处罚案例

### Q3: 支持视频检测吗？

**A**: 当前版本支持图片，视频检测需要：
1. 提取关键帧
2. 逐帧检测
3. 时序分析（可选）
4. 未来版本计划支持

## 版本记录

- **v1.0** (2026-05-12): 初始版本，支持单图检测和批量检测
- **v1.1** (规划中): 支持规则库自定义、导出 PDF 报告
- **v2.0** (规划中): Java 后端重构、API 接口、多轮对话修复

---

**免责声明**：本工具仅供参考，最终合规决策需结合专业法律和宗教专家建议。
