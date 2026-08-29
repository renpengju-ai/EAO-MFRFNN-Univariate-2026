# 快速入门指南 - 消融实验

## 简介

本项目提供了消融实验版本，用于评估VMD（变分模态分解）在股票价格预测中的作用。

## 三种运行方式

### 方式1：运行完整版本（带VMD分解）

```matlab
main
```

**说明：**
- 使用VMD将时间序列分解为多个IMF
- 自动确定最佳IMF数量
- 为每个IMF训练独立的AO-MFRFNN模型
- 运行时间较长（约3-10分钟，取决于K值）

### 方式2：运行消融版本（不带VMD分解）

```matlab
main_ablation_noVMD
```

**说明：**
- 直接对原始数据训练单个AO-MFRFNN模型
- 不进行VMD分解
- 运行时间较短（约1-2分钟）

### 方式3：运行对比实验（推荐）

```matlab
run_ablation_comparison
```

**说明：**
- 自动依次运行完整版本和消融版本
- 生成详细的对比报告和可视化图表
- 自动保存所有结果
- 运行时间 = 方式1 + 方式2

## 输出文件说明

### 完整版本输出
- `VMD_K_Scores.mat` - K值评分数据
- `VMD_Decomposition_Comparison.png/fig` - VMD分解对比图
- `VMD_K_Evaluation.png/fig` - K值评估图
- `VMD_Score_Components_Analysis.png/fig` - 评分组成分析图
- 控制台输出各项指标

### 消融版本输出
- `AO_MFRFNN_NoVMD_Results.mat` - 完整结果数据
- `AO_MFRFNN_NoVMD_Prediction_Results.png/fig` - 预测结果图

### 对比实验输出
- `Ablation_Study_Comparison.png/fig` - 综合对比图（6个子图）
- `Ablation_Study_Comparison_Results.mat` - 完整对比数据
- `Ablation_Study_Report.csv` - CSV格式报告
- 控制台输出详细对比分析

## 切换数据集

在相应的`.m`文件中修改以下代码：

```matlab
% 默认：恒生指数 (HSI)
load('Benchmarks\\HSI_Index.mat');

% 改为：上证指数 (SSE)
load('Benchmarks\\SSE_Index.mat');

% 改为：标普指数 (S&P)
load('Benchmarks\\SandP_Index.mat');
```

## 调整参数

### AO优化器参数

在主文件中找到以下部分并修改：

```matlab
AO_SwarmSize = 20;      % 种群大小（增加可能提高精度但增加时间）
AO_MaxIteration = 50;   % 最大迭代次数（增加可能提高精度但增加时间）
```

### MFRFNN参数（消融版本）

在 `main_ablation_noVMD.m` 中修改：

```matlab
nRules_Output = 6;  % 输出网络规则数（增加可提高模型复杂度）
nRules_State = 2;   % 状态网络规则数
nStates = 2;        % 状态数
mfType = "trimf";   % 隶属函数类型: trimf, gaussmf, gauss2mf, gbellmf
```

## 预期运行时间（参考）

| 版本 | 运行时间（HSI数据集） |
|------|---------------------|
| 完整版本 | 3-10分钟 |
| 消融版本 | 1-2分钟 |
| 对比实验 | 4-12分钟 |

*注：实际时间取决于CPU性能和选定的K值*

## 评价指标解读

### RMSE (Root Mean Square Error)
- 均方根误差
- **越小越好**
- 对大误差敏感

### MAE (Mean Absolute Error)
- 平均绝对误差
- **越小越好**
- 更稳健，对异常值不敏感

### MAPE (Mean Absolute Percentage Error)
- 平均绝对百分比误差
- **越小越好**
- 百分比形式，便于不同尺度数据对比

### R² (Coefficient of Determination)
- 决定系数
- 范围：0-1，**越接近1越好**
- 表示模型解释数据变异的能力

## 常见问题

### Q1: 运行时出现"找不到函数"错误？

**A:** 确保当前工作目录是项目根目录，并且所有`.m`文件都在同一目录下。

```matlab
% 查看当前目录
pwd

% 如果不对，切换到项目目录
cd 'E:\Jobs\ky\文献阅读\论文\基于机器学习的股票价格预测\paper\AO-MFRFNN-main'
```

### Q2: 如何只运行消融版本而不运行完整版本？

**A:** 直接运行：

```matlab
main_ablation_noVMD
```

### Q3: 对比实验能否使用不同的数据集？

**A:** 可以，但需要确保两个版本使用相同的数据集。修改 `main.m` 和 `main_ablation_noVMD.m` 中的数据加载部分。

### Q4: 如何提高预测精度？

**A:** 可以尝试：
1. 增加AO迭代次数（如改为100）
2. 增加种群大小（如改为30）
3. 调整模糊规则数量
4. 尝试不同的隶属函数类型

### Q5: 为什么消融版本比完整版本性能更好？

**A:** 可能的原因：
1. 数据集特性：该数据集可能不适合VMD分解
2. 参数设置：K值或其他参数可能不是最优的
3. 随机性：由于优化算法的随机性，建议多次运行取平均值

### Q6: 如何保存实验结果？

**A:** 所有版本都会自动保存结果文件（.mat格式）和图形（.png和.fig格式）。

### Q7: 如何进行多次实验取平均？

**A:** 创建一个循环脚本：

```matlab
num_runs = 10;
results = cell(num_runs, 1);

for i = 1:num_runs
    fprintf('运行第 %d/%d 次实验...\n', i, num_runs);
    rng(i);  % 每次使用不同的随机种子
    run('main_ablation_noVMD.m');
    results{i} = struct('RMSE', testRMSE, 'MAE', testMAE, ...
                        'MAPE', testMAPE, 'R2', testR2);
end

% 计算平均值和标准差
avg_RMSE = mean(cellfun(@(x) x.RMSE, results));
std_RMSE = std(cellfun(@(x) x.RMSE, results));
fprintf('平均RMSE: %.6e ± %.6e\n', avg_RMSE, std_RMSE);
```

## 建议的实验流程

1. **首次运行**：先运行消融版本，快速验证代码可用性
   ```matlab
   main_ablation_noVMD
   ```

2. **完整对比**：运行对比实验，获得全面的性能评估
   ```matlab
   run_ablation_comparison
   ```

3. **查看结果**：检查生成的图表和CSV报告

4. **多次实验**：如需统计分析，修改随机种子多次运行

5. **调整参数**：根据结果调整参数并重复实验

## 技术支持

如有问题，请参考：
- `ABLATION_STUDY_README.md` - 详细的消融实验说明
- `README.md` - 原始项目说明

## 引用

如果使用本代码进行研究，请引用原始论文：

```
Nasiri, H., & Ebadzadeh, M. M. (2023). 
Multi-step-ahead stock price prediction using recurrent fuzzy neural network 
and variational mode decomposition. 
Applied Soft Computing, 110867.
```

