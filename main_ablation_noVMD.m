%%%****************************************************************************************
%%%* 消融实验版本：去掉VMD分解，直接使用AO优化的MFRFNN模型                              *
%%%* Ablation Study: Without VMD Decomposition, Using AO-MFRFNN Directly                *
%%%* Based on the paper "Multi-step-ahead Stock Price Prediction Using                  *
%%%* Recurrent Fuzzy Neural Network and Variational Mode Decomposition"                 *
%%%* Modified: Removed VMD decomposition for ablation study                             *
%%%****************************************************************************************

% 记录开始时间
tic;

rng(1); % For reproducibility of results

global nStates;
global nData;
global nRules_Output;
global rbarOutput;
global rbarState;
global currentIndividual;
global targetOutput;


%% Load HSI Benchmark
fprintf("===============================================\n");
fprintf("消融实验：无VMD分解的AO-MFRFNN模型\n");
fprintf("Ablation Study: AO-MFRFNN without VMD\n");
fprintf("===============================================\n\n");
fprintf("Loading SSE Index Dataset...\n");

TargetDimension = 1;
load('Benchmarks\\SSE_Index.mat');

% Test Data
testOutputTemp = data(end-375:end,TargetDimension);

% Train Data
data = data(1:end-377,TargetDimension);

fprintf("Data loaded successfully.\n");
fprintf("Training samples: %d\n", length(data));
fprintf("Testing samples: %d\n\n", length(testOutputTemp));

%% 直接对原始数据进行标准化处理（不使用VMD分解）
fprintf("Normalizing data without VMD decomposition...\n");

tempdata = data;
tempdata_test = testOutputTemp;

% 标准化到[0,1]区间
data_normalized = (data - min(data)) ./ (max(data)-min(data));
test_normalized = (testOutputTemp - min(testOutputTemp)) ./ (max(testOutputTemp)-min(testOutputTemp));

trainInput = data_normalized(1:end-1,TargetDimension);
targetOutput = data_normalized(2:end,TargetDimension);
testInput = test_normalized(1:end-1,TargetDimension);
testOutput = test_normalized(2:end,TargetDimension);


% ****************************************************
% *                  Parameters                      *
% ****************************************************

fprintf("\nSetting up MFRFNN parameters...\n");

coverageRules = false; % Generating Fuzzy Rules Using Coverage?
ruleSigma = 0.3;
coverageThreshold = 0.2;
nRules_Output = 6;  % 输出网络的规则数
nRules_State = 2;   % 状态网络的规则数
nStates = 2;        % 状态数
mfType = "trimf";   % trimf gaussmf gauss2mf gbellmf 
nFuzzySetsOutput = 6;
nFuzzySetsState = 2;
nData = size(trainInput,1);
nDimensions = size(trainInput,2);

fprintf("Number of rules (Output): %d\n", nRules_Output);
fprintf("Number of rules (State): %d\n", nRules_State);
fprintf("Number of states: %d\n", nStates);
fprintf("Membership function type: %s\n\n", mfType);

%% Create Fuzzy Rules
fprintf("Creating fuzzy membership functions...\n");

if ~coverageRules
    if mfType == "gaussmf" 
        mfOutput = createGaussianMembershipFunction(nFuzzySetsOutput);
        mfState = createGaussianMembershipFunction(nFuzzySetsState);
    elseif mfType == "trimf"
        mfOutput = createMembershipFunction(nFuzzySetsOutput);
        mfState = createMembershipFunction(nFuzzySetsState);
    elseif mfType == "gauss2mf"
        mfOutput = createGaussian2MembershipFunction(nFuzzySetsOutput);
        mfState = createGaussian2MembershipFunction(nFuzzySetsState);
    elseif mfType == "gbellmf"
        mfOutput = createGeneralizedBellshapeMembershipfunction(nFuzzySetsOutput);
        mfState = createGeneralizedBellshapeMembershipfunction(nFuzzySetsState);    
    end
    mfOutput = repmat(mfOutput,1,nDimensions);
    mfState = repmat(mfState,1,nDimensions);
else
    if ~exist('mf','var')
        if mfType == "gaussmf"
            generateGaussianFuzzyRulesUsingCoverage;
        elseif mfType == "trimf"
            generateTriangleFuzzyRulesUsingCoverage;
        end
    end
    mfOutput = mf;
    mfState = mf;
    nFuzzySetsOutput = length(mf);
    nFuzzySetsState = length(mf);

    nRules_Output = nFuzzySetsOutput;
    nRules_State = nFuzzySetsState;
end

fprintf("Calculating membership values...\n");
calculateMembershipValues;


%% Initialization
fprintf("Initializing network weights...\n");

% W -> Weight of Output Network
% V -> Weight of State Network
currentIndividual.V = rand(nStates,nRules_State);
currentIndividual.W = rand(nStates,nRules_Output);
costCalculation;

fprintf("Initial cost: %f\n\n", currentIndividual.Cost);

%% Training Network Using AO

fprintf("===============================================\n");
fprintf("Training AO-MFRFNN Model...\n");
fprintf("===============================================\n");

fun = @(x) objectiveFunction(x);
lb = zeros(1,nRules_State*nStates);
ub = ones(1,nRules_State*nStates);
AO_SwarmSize = 20;      % 种群大小
AO_MaxIteration = 50;   % 最大迭代次数

fprintf("Swarm size: %d\n", AO_SwarmSize);
fprintf("Max iterations: %d\n\n", AO_MaxIteration);

[Best_FF, Best_P, conv] = AO(AO_SwarmSize, AO_MaxIteration, lb, ub, nRules_State*nStates, fun);

fprintf("\nTraining completed!\n");
fprintf("Best fitness: %f\n\n", Best_FF);

currentIndividual.V = Best_P;   
costCalculation;
calculatingTestError;


%% 计算评价指标
fprintf("===============================================\n");
fprintf("Evaluation Results\n");
fprintf("===============================================\n\n");

% 获取预测值（已经在calculatingTestError中计算）
predictedValues = scaledPredicted(:);  % 确保是列向量
actualValues = testOutputTemp(2:end);
actualValues = actualValues(:);  % 确保是列向量

% 计算各项评价指标
testRMSE = sqrt(immse(predictedValues, actualValues));  % 均方根误差
testMAPE = mean(abs((actualValues - predictedValues) ./ actualValues) * 100);  % 平均绝对百分比误差
testMAE = mean(abs(actualValues - predictedValues));  % 平均绝对误差

% 计算决定系数 R²
SS_res = sum((actualValues - predictedValues).^2);  % 残差平方和
SS_tot = sum((actualValues - mean(actualValues)).^2);  % 总平方和
testR2 = 1 - (SS_res / SS_tot);  % 决定系数

fprintf("One-step-ahead Prediction Results:\n");
fprintf("-------------------------------------------\n");
fprintf("RMSE (均方根误差)     = %.6e\n", testRMSE);
fprintf("MAE  (平均绝对误差)   = %.6e\n", testMAE);
fprintf("MAPE (平均绝对百分比) = %.4f%%\n", testMAPE);
fprintf("R²   (决定系数)       = %.6f\n", testR2);
fprintf("-------------------------------------------\n\n");

% 计算并输出总运行时间
totalTime = toc;
fprintf("Total runtime: %.2f seconds (%.2f minutes)\n", totalTime, totalTime/60);
fprintf("===============================================\n");

%% 可视化预测结果
fprintf("\nGenerating prediction visualization...\n");

figure('Position', [100, 100, 1200, 600]);

% 绘制完整的预测结果
subplot(2,1,1);
plot(actualValues, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Actual');
hold on;
plot(predictedValues, 'r--', 'LineWidth', 1.5, 'DisplayName', 'Predicted');
grid on;
title('AO-MFRFNN Stock Price Prediction (Without VMD)', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('Time Steps', 'FontSize', 12);
ylabel('Price', 'FontSize', 12);
legend('Location', 'best', 'FontSize', 11);

% 绘制预测误差
subplot(2,1,2);
error = actualValues - predictedValues;
plot(error, 'k-', 'LineWidth', 1);
hold on;
yline(0, 'r--', 'LineWidth', 1.5);
grid on;
title('Prediction Error', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('Time Steps', 'FontSize', 12);
ylabel('Error', 'FontSize', 12);

% 保存图形
saveas(gcf, 'AO_MFRFNN_NoVMD_Prediction_Results.png');
saveas(gcf, 'AO_MFRFNN_NoVMD_Prediction_Results.fig');

fprintf("Visualization saved as 'AO_MFRFNN_NoVMD_Prediction_Results.png'\n");

%% 保存结果
fprintf("\nSaving results...\n");
results.predictedValues = predictedValues;
results.actualValues = actualValues;
results.RMSE = testRMSE;
results.MAE = testMAE;
results.MAPE = testMAPE;
results.R2 = testR2;
results.convergence = conv;
results.totalTime = totalTime;
results.parameters.nRules_Output = nRules_Output;
results.parameters.nRules_State = nRules_State;
results.parameters.nStates = nStates;
results.parameters.AO_SwarmSize = AO_SwarmSize;
results.parameters.AO_MaxIteration = AO_MaxIteration;

save('AO_MFRFNN_NoVMD_Results.mat', 'results');
fprintf("Results saved to 'AO_MFRFNN_NoVMD_Results.mat'\n\n");

fprintf("===============================================\n");
fprintf("Ablation Study Completed Successfully!\n");
fprintf("===============================================\n");

