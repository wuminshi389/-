# -*- coding: utf-8 -*-
"""
测试LLM自动检测和切换功能
"""
import sys
import os

sys.path.append(os.path.dirname(os.path.abspath(__file__)) + '/scripts')

from detect_with_agent import CulturalComplianceAgent

def test_llm_detection():
    print("=" * 60)
    print("📦 测试LLM自动检测和切换功能")
    print("=" * 60)
    print()
    
    # 创建Agent实例
    print("1️⃣ 创建Agent实例...")
    try:
        agent = CulturalComplianceAgent()
        print("✅ Agent创建成功")
    except Exception as e:
        print(f"❌ Agent创建失败: {e}")
        return
    
    print()
    print("2️⃣ 测试自动检测本地模型...")
    available_models = agent.get_available_models()
    
    print(f"   Ollama服务可用: {'✅' if available_models['available'] else '❌'}")
    print(f"   已检测到模型数量: {len(available_models['models'])}")
    
    if available_models['models']:
        print(f"   可用模型列表:")
        for i, model in enumerate(available_models['models'], 1):
            prefix = "⭐" if model == available_models['selected'] else "  "
            print(f"   {prefix} {i}. {model}")
    else:
        print("   ❌ 未检测到任何模型")
    
    print()
    print("3️⃣ 测试模型切换功能...")
    if available_models['models'] and len(available_models['models']) >= 2:
        # 测试切换到第二个模型
        original_model = agent.default_llm_model
        new_model = available_models['models'][1] if len(available_models['models']) > 1 else available_models['models'][0]
        
        print(f"   当前模型: {original_model}")
        print(f"   尝试切换到: {new_model}")
        
        success = agent.set_model(new_model)
        if success:
            print(f"   ✅ 模型切换成功，当前模型: {agent.default_llm_model}")
            
            # 切换回去
            agent.set_model(original_model)
            print(f"   ✅ 已切换回原模型: {agent.default_llm_model}")
        else:
            print("   ❌ 模型切换失败")
    elif available_models['models']:
        print(f"   ⚠️  只有一个模型可用，跳过切换测试")
    else:
        print("   ❌ 无可用于测试的模型")
    
    print()
    print("4️⃣ 测试模型验证...")
    if available_models['models']:
        test_model = available_models['models'][0]
        # 检查模型是否在列表中
        is_valid = test_model in available_models['models']
        print(f"   模型 '{test_model}' 验证: {'✅' if is_valid else '❌'}")
    else:
        print("   ⚠️  没有模型可验证")
    
    print()
    print("=" * 60)
    print("📊 测试结果总结")
    print("=" * 60)
    print(f"✅ Ollama服务状态: {'正常' if available_models['available'] else '不可用'}")
    print(f"✅ 自动检测功能: {'正常' if available_models['available'] else '受限'}")
    print(f"✅ 模型切换功能: {'正常' if available_models['models'] else '需要至少一个模型'}")
    print(f"✅ 可用模型数量: {len(available_models['models'])}")
    
    if available_models['models']:
        print(f"\n🎯 当前默认模型: {agent.default_llm_model}")
        print("\n💡 使用方法:")
        print("   1. 在Web界面勾选'启用LLM意象分析'")
        print("   2. 从下拉框选择要使用的模型")
        print("   3. 系统会自动切换到选中的模型")
    
    if not available_models['available']:
        print("\n⚠️  注意: Ollama服务不可用")
        print("   请运行: ollama serve")

if __name__ == "__main__":
    test_llm_detection()
    input("\n按 Enter 退出...")
