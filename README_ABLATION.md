# 消融实验使用指南

## 🎯 快速开始

### 最简单的方式（推荐）

在MATLAB命令窗口中输入：

```matlab
run_ablation_comparison
```

这将自动：
1. 运行完整版本（带VMD分解）
2. 运行消融版本（不带VMD分解）
3. 生成详细的对比报告和可视化图表
4. 保存所有结果（MAT、PNG、CSV格式）

### 单独运行消融版本

如果只想测试不带VMD的版本：

```matlab
main_ablation_noVMD
```

运行时间约1-2分钟。

### 验证依赖项

运行前建议先验证所有依赖项是否完整：

```matlab
test_ablation_dependencies
```

## 📂 新增文件说明

### 代码文件（3个）
- `main_ablation_noVMD.m` - 消融实验主程序（去掉VMD）
- `run_ablation_comparison.m` - 自动化对比实验
- `test_ablation_dependencies.m` - 依赖项测试

### 文档文件（5个）
- `README_ABLATION.md` - 本文件，快速使用指南
- `QUICK_START_ABLATION.md` - 详细快速入门指南
- `ABLATION_STUDY_README.md` - 完整技术文档
- `VERIFICATION_CHECKLIST.md` - 验证清单
- `PROJECT_SUMMARY.md` - 项目总结

## 📊 预期输出

### 运行对比实验后，会生成：

1. **Ablation_Study_Comparison.png** - 综合对比图（6个子图）
   - 预测结果对比
   - 误差对比
   - RMSE & MAE对比
   - MAPE对比
   - R²对比
   - 运行时间对比

2. **Ablation_Study_Comparison_Results.mat** - 完整数据

3. **Ablation_Study_Report.csv** - CSV格式报告

4. **控制台输出** - 详细的性能指标对比

## ⏱️ 预期运行时间

- 消融版本：1-2分钟
- 完整版本：3-10分钟
- 对比实验：4-12分钟

## 🔧 参数调整

如需调整参数，编辑相应的`.m`文件：

### AO优化器参数
```matlab
AO_SwarmSize = 20;      % 种群大小
AO_MaxIteration = 50;   % 最大迭代次数
```

### MFRFNN参数
```matlab
nRules_Output = 6;  % 输出网络规则数
nRules_State = 2;   % 状态网络规则数
nStates = 2;        % 状态数
```

## 📖 查看详细文档

- **快速入门** → `QUICK_START_ABLATION.md`
- **技术细节** → `ABLATION_STUDY_README.md`
- **验证清单** → `VERIFICATION_CHECKLIST.md`
- **项目总结** → `PROJECT_SUMMARY.md`

## ❓ 常见问题

### Q: 如何切换数据集？
A: 编辑文件中的这一行：
```matlab
load('Benchmarks\\HSI_Index.mat');  % 改为SSE或SandP
```

### Q: 结果保存在哪里？
A: 所有结果文件保存在项目根目录。

### Q: 如何提高预测精度？
A: 可以尝试：
- 增加迭代次数（如改为100）
- 增加种群大小（如改为30）
- 调整规则数量

### Q: 运行时间太长怎么办？
A: 可以：
- 只运行消融版本（1-2分钟）
- 减少迭代次数（如改为30）
- 减少种群大小（如改为10）

## 🎯 实验流程建议

1. **首次运行**：`test_ablation_dependencies` 检查依赖
2. **快速测试**：`main_ablation_noVMD` 验证代码可用
3. **完整对比**：`run_ablation_comparison` 获得完整分析
4. **查看结果**：检查生成的图表和报告
5. **调整参数**：根据需要优化参数设置

## 📈 评价指标说明

| 指标 | 含义 | 判断标准 |
|------|------|---------|
| RMSE | 均方根误差 | 越小越好 |
| MAE  | 平均绝对误差 | 越小越好 |
| MAPE | 平均绝对百分比误差 | 越小越好 |
| R²   | 决定系数 | 越接近1越好 |

## 🚀 开始实验

现在可以开始消融实验了！建议先运行：

```matlab
run_ablation_comparison
```

这将给您完整的VMD分解效果评估。

---

**需要帮助？** 查看详细文档或运行依赖测试脚本。

**祝实验顺利！** 🎉

