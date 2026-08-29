# 消融实验说明 (Ablation Study Documentation)

## 概述

本消融实验用于评估VMD（变分模态分解）在整个预测模型中的作用。通过对比有无VMD分解的模型性能，可以量化VMD对股票价格预测准确度的贡献。

## 实验版本对比

### 1. 完整版本 (Full Model)
**文件:** `main.m`

**模型结构:** VMD + AO-MFRFNN
- 使用VMD将原始时间序列分解为多个IMF（本征模态函数）
- 自适应确定最佳IMF数量（K值）
- 为每个IMF训练独立的AO-MFRFNN模型
- 将所有IMF的预测结果相加得到最终预测

**关键特点:**
- 使用MEMD准则自适应选择最佳K值
- 每个IMF使用不同数量的模糊规则（4-6个）
- 降低了时间序列的复杂度和波动性
- 训练时间较长（需要训练K个模型）

### 2. 消融版本 (Ablation Model - Without VMD)
**文件:** `main_ablation_noVMD.m`

**模型结构:** AO-MFRFNN（直接）
- 不使用VMD分解
- 直接对原始标准化数据训练单个AO-MFRFNN模型
- 简化了模型流程

**关键特点:**
- 使用固定的模糊规则配置（输出网络6个规则，状态网络2个规则）
- 训练时间较短（只需训练1个模型）
- 直接处理原始时间序列的复杂性

## 运行方法

### 运行完整版本（带VMD）
```matlab
main
```

### 运行消融版本（不带VMD）
```matlab
main_ablation_noVMD
```

## 结果文件

### 完整版本输出
- `VMD_K_Scores.mat` - K值评分数据
- `VMD_*.png/fig` - VMD分解可视化图表
- 控制台输出各项评价指标（RMSE, MAE, MAPE, R²）

### 消融版本输出
- `AO_MFRFNN_NoVMD_Results.mat` - 完整的实验结果
- `AO_MFRFNN_NoVMD_Prediction_Results.png/fig` - 预测结果可视化
- 控制台输出各项评价指标（RMSE, MAE, MAPE, R²）

## 评价指标说明

两个版本都会输出以下评价指标：

1. **RMSE (Root Mean Square Error)** - 均方根误差
   - 越小越好
   - 对大误差更敏感

2. **MAE (Mean Absolute Error)** - 平均绝对误差
   - 越小越好
   - 更稳健，不会过分惩罚大误差

3. **MAPE (Mean Absolute Percentage Error)** - 平均绝对百分比误差
   - 越小越好
   - 百分比形式，便于不同规模数据的对比

4. **R² (Coefficient of Determination)** - 决定系数
   - 范围 [0, 1]，越接近1越好
   - 表示模型对数据变异的解释程度

5. **运行时间** - 模型训练和预测的总时间

## 实验参数

### 共同参数
- **数据集:** HSI (恒生指数)
- **训练样本:** 数据长度 - 377
- **测试样本:** 375个样本
- **状态数:** 2
- **隶属函数类型:** trimf (三角形)
- **随机种子:** 1 (保证可重复性)

### AO优化器参数
- **种群大小 (Swarm Size):** 20
- **最大迭代次数 (Max Iterations):** 50

### MFRFNN参数差异

**完整版本 (带VMD):**
- 输出网络规则数: 根据IMF动态调整（4-6个）
  - 前3个IMF: 6个规则
  - 第4-6个IMF: 5个规则
  - 第7+个IMF: 4个规则
- 状态网络规则数: 2
- 模糊集数量: 与规则数相同

**消融版本 (不带VMD):**
- 输出网络规则数: 6个（固定）
- 状态网络规则数: 2个（固定）
- 输出模糊集数量: 6
- 状态模糊集数量: 2

## 预期结果分析

### VMD的预期优势
1. **降低复杂度:** 将复杂的非线性时间序列分解为多个相对简单的组分
2. **多尺度建模:** 不同IMF捕获不同频率的特征
3. **降低噪声:** 有效分离信号和噪声成分
4. **提高准确度:** 论文显示VMD-MFRFNN比单独的MFRFNN性能更好

### 消融版本的特点
1. **简单快速:** 训练时间显著减少
2. **直接建模:** 不需要选择K值等额外超参数
3. **基准对比:** 作为评估VMD贡献的基准

## 统计检验建议

为了更严格地评估两个模型的性能差异，建议：

1. **多次运行:** 使用不同的随机种子运行多次（如10次）
2. **统计检验:** 使用配对t检验比较RMSE/MAE等指标
3. **可视化对比:** 绘制预测结果的对比图
4. **置信区间:** 计算各指标的95%置信区间

## 对比实验脚本

可以创建一个脚本同时运行两个版本并生成对比报告：

```matlab
% 运行对比实验
fprintf("开始消融实验对比...\n\n");

% 运行完整版本
fprintf("======= 运行完整版本 (VMD + AO-MFRFNN) =======\n");
run('main.m');
results_full = struct('RMSE', testRMSE, 'MAE', testMAE, 'MAPE', testMAPE, 'R2', testR2, 'Time', totalTime);

% 清理工作空间（保留结果）
clearvars -except results_full

% 运行消融版本
fprintf("\n\n======= 运行消融版本 (AO-MFRFNN without VMD) =======\n");
run('main_ablation_noVMD.m');
results_ablation = results;

% 生成对比报告
fprintf("\n\n");
fprintf("===============================================\n");
fprintf("           消融实验对比结果\n");
fprintf("===============================================\n\n");

fprintf("指标                  完整版本          消融版本          改进率\n");
fprintf("-----------------------------------------------------------\n");
fprintf("RMSE:            %12.6e    %12.6e    %.2f%%\n", ...
    results_full.RMSE, results_ablation.RMSE, ...
    (results_full.RMSE - results_ablation.RMSE) / results_full.RMSE * 100);
fprintf("MAE:             %12.6e    %12.6e    %.2f%%\n", ...
    results_full.MAE, results_ablation.MAE, ...
    (results_full.MAE - results_ablation.MAE) / results_full.MAE * 100);
fprintf("MAPE:            %12.4f%%      %12.4f%%      %.2f%%\n", ...
    results_full.MAPE, results_ablation.MAPE, ...
    (results_full.MAPE - results_ablation.MAPE) / results_full.MAPE * 100);
fprintf("R²:              %12.6f    %12.6f    %.2f%%\n", ...
    results_full.R2, results_ablation.R2, ...
    (results_ablation.R2 - results_full.R2) / (1 - results_full.R2) * 100);
fprintf("时间(秒):        %12.2f    %12.2f    %.2f%%\n", ...
    results_full.Time, results_ablation.Time, ...
    (results_full.Time - results_ablation.Time) / results_full.Time * 100);
fprintf("-----------------------------------------------------------\n");

fprintf("\n注：正的改进率表示完整版本优于消融版本\n");
fprintf("    时间的改进率为完整版本比消融版本多花费的时间百分比\n");
```

## 数据集切换

如需测试其他数据集，修改以下行：

```matlab
% 对于SSE指数
load('Benchmarks\\SSE_Index.mat');

% 对于S&P指数
load('Benchmarks\\SandP_Index.mat');
```

## 注意事项

1. **随机种子:** 两个版本都使用 `rng(1)` 确保结果可重复
2. **数据分割:** 确保两个版本使用完全相同的训练/测试分割
3. **标准化方法:** 两个版本都使用Min-Max标准化到[0,1]区间
4. **依赖文件:** 确保所有依赖的函数文件都在工作路径中

## 参考文献

Nasiri, H., & Ebadzadeh, M. M. (2023). Multi-step-ahead stock price prediction using recurrent fuzzy neural network and variational mode decomposition. Applied Soft Computing, 110867.

