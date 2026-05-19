import sys
sys.path.append('e:/culture-compliance-checker/scripts')

from detect_with_agent import CulturalComplianceAgent

print("=" * 60)
print("🔍 测试YOLO模型检测")
print("=" * 60)

# 初始化Agent
agent = CulturalComplianceAgent()
print(f"✅ YOLO模型已加载: {'自定义模型' if not agent.using_pretrained else '预训练模型'}")
print(f"✅ Ollama可用: {agent.ollama_available}")

# 测试图片列表
test_images = [
    'e:/culture-compliance-checker/religious_dataset/Religious dataset.v1i.yolov8/test/images/Screenshot-2024-10-11-at-11-47-41-AM_png.rf.80cff45a8d11a36ee0dbc94aa1c96949.jpg',
]

for test_image in test_images:
    print(f"\n📷 测试图片: {test_image.split('/')[-1]}")
    
    # 测试YOLO检测
    result = agent.detect_image(
        test_image,
        target_market='SA',
        enable_yolo=True,
        enable_llm=False
    )
    
    assessment = result['assessment']
    detections = result['detections']
    
    print(f"   通过: {assessment['passed']}")
    print(f"   风险等级: {assessment['overall_risk'].upper()}")
    print(f"   违规数: {assessment['total_detected']}")
    print(f"   检测到: {detections}")

print("\n" + "=" * 60)
print("🏁 测试完成")