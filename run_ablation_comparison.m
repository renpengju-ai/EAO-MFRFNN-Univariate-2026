%%%****************************************************************************************
%%%* 消融实验对比脚本                                                                    *
%%%* Ablation Study Comparison Script                                                   *
%%%* 该脚本依次运行完整版本和消融版本，并生成详细的对比报告                                *
%%%****************************************************************************************

clear all;
close all;
clc;

fprintf("\n");
fprintf("===============================================\n");
fprintf("       消融实验：VMD分解效果评估\n");
fprintf("    Ablation Study: VMD Decomposition Effect\n");
fprintf("===============================================\n\n");

%% 运行完整版本 (VMD + AO-MFRFNN)
fprintf("步骤 1/2: 运行完整版本 (VMD + AO-MFRFNN)\n");
fprintf("-----------------------------------------------\n");

try
    run('main.m');
    
    % 保存完整版本的结果
    results_full = struct();
    results_full.RMSE = testRMSE;
    results_full.MAE = testMAE;
    results_full.MAPE = testMAPE;
    results_full.R2 = testR2;
    results_full.Time = totalTime;
    results_full.predictedValues = predictedOutput;
    results_full.actualValues = testOutputTemp(2:end);
    
    fprintf("\n完整版本运行成功！\n");
    
catch ME
    fprintf("\n错误：完整版本运行失败！\n");
    fprintf("错误信息: %s\n", ME.message);
    return;
end

% 清理工作空间（保留结果）
clearvars -except results_full

fprintf("\n\n");

%% 运行消融版本 (AO-MFRFNN without VMD)
fprintf("步骤 2/2: 运行消融版本 (AO-MFRFNN without VMD)\n");
fprintf("-----------------------------------------------\n");

try
    run('main_ablation_noVMD.m');
    
    % 保存消融版本的结果
    results_ablation = results;
    
    fprintf("\n消融版本运行成功！\n");
    
catch ME
    fprintf("\n错误：消融版本运行失败！\n");
    fprintf("错误信息: %s\n", ME.message);
    return;
end

%% 生成对比报告
fprintf("\n\n");
fprintf("===============================================\n");
fprintf("             消融实验对比结果\n");
fprintf("          Ablation Study Results\n");
fprintf("===============================================\n\n");

fprintf("性能指标对比 (Performance Metrics Comparison)\n");
fprintf("-----------------------------------------------------------\n");
fprintf("指标            完整版本        消融版本        差异(%%)\n");
fprintf("Metric          Full Model      Ablation       Difference\n");
fprintf("-----------------------------------------------------------\n");

% RMSE对比
rmse_diff = (results_full.RMSE - results_ablation.RMSE) / results_full.RMSE * 100;
fprintf("RMSE:        %12.6e  %12.6e  %+8.2f%%\n", ...
    results_full.RMSE, results_ablation.RMSE, rmse_diff);

% MAE对比
mae_diff = (results_full.MAE - results_ablation.MAE) / results_full.MAE * 100;
fprintf("MAE:         %12.6e  %12.6e  %+8.2f%%\n", ...
    results_full.MAE, results_ablation.MAE, mae_diff);

% MAPE对比
mape_diff = (results_full.MAPE - results_ablation.MAPE) / results_full.MAPE * 100;
fprintf("MAPE:        %12.4f%%    %12.4f%%    %+8.2f%%\n", ...
    results_full.MAPE, results_ablation.MAPE, mape_diff);

% R²对比
r2_diff = (results_ablation.R2 - results_full.R2) / (1 - results_full.R2) * 100;
fprintf("R²:          %12.6f  %12.6f  %+8.2f%%\n", ...
    results_full.R2, results_ablation.R2, r2_diff);

fprintf("-----------------------------------------------------------\n");
fprintf("运行时间 (Runtime)\n");
fprintf("-----------------------------------------------------------\n");
time_diff = (results_full.Time - results_ablation.Time) / results_full.Time * 100;
fprintf("时间(秒):    %12.2f  %12.2f  %+8.2f%%\n", ...
    results_full.Time, results_ablation.Time, time_diff);
fprintf("时间(分钟):  %12.2f  %12.2f\n", ...
    results_full.Time/60, results_ablation.Time/60);
fprintf("-----------------------------------------------------------\n\n");

% 结论说明
fprintf("结论说明 (Interpretation):\n");
fprintf("• 正值表示完整版本(带VMD)优于消融版本(不带VMD)\n");
fprintf("• 负值表示消融版本优于完整版本\n");
fprintf("• RMSE, MAE, MAPE: 越小越好\n");
fprintf("• R²: 越大越好\n\n");

%% 可视化对比
fprintf("生成可视化对比图表...\n");

% 创建综合对比图
figure('Position', [50, 50, 1400, 900]);

% 子图1: 预测结果对比
subplot(3,2,1);
plot(results_full.actualValues, 'k-', 'LineWidth', 2, 'DisplayName', '实际值 (Actual)');
hold on;
plot(results_full.predictedValues, 'b--', 'LineWidth', 1.5, 'DisplayName', '完整版本 (Full)');
plot(results_ablation.predictedValues, 'r:', 'LineWidth', 1.5, 'DisplayName', '消融版本 (Ablation)');
grid on;
title('预测结果对比 (Prediction Comparison)', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('时间步 (Time Steps)');
ylabel('价格 (Price)');
legend('Location', 'best');

% 子图2: 误差对比
subplot(3,2,2);
error_full = results_full.actualValues - results_full.predictedValues;
error_ablation = results_ablation.actualValues - results_ablation.predictedValues;
plot(error_full, 'b-', 'LineWidth', 1.5, 'DisplayName', '完整版本');
hold on;
plot(error_ablation, 'r-', 'LineWidth', 1.5, 'DisplayName', '消融版本');
yline(0, 'k--', 'LineWidth', 1);
grid on;
title('预测误差对比 (Error Comparison)', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('时间步 (Time Steps)');
ylabel('误差 (Error)');
legend('Location', 'best');

% 子图3: RMSE和MAE对比
subplot(3,2,3);
metrics = [results_full.RMSE, results_ablation.RMSE; ...
           results_full.MAE, results_ablation.MAE];
bar(metrics');
set(gca, 'XTickLabel', {'完整版本', '消融版本'});
title('RMSE & MAE 对比', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('误差值');
legend('RMSE', 'MAE', 'Location', 'best');
grid on;

% 子图4: MAPE对比
subplot(3,2,4);
mape_data = [results_full.MAPE, results_ablation.MAPE];
bar(mape_data);
set(gca, 'XTickLabel', {'完整版本', '消融版本'});
title('MAPE 对比', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('MAPE (%)');
grid on;

% 子图5: R²对比
subplot(3,2,5);
r2_data = [results_full.R2, results_ablation.R2];
bar(r2_data);
set(gca, 'XTickLabel', {'完整版本', '消融版本'});
title('R² (决定系数) 对比', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('R²');
ylim([min(r2_data)*0.95, 1]);
grid on;

% 子图6: 运行时间对比
subplot(3,2,6);
time_data = [results_full.Time, results_ablation.Time] / 60;  % 转换为分钟
bar(time_data);
set(gca, 'XTickLabel', {'完整版本', '消融版本'});
title('运行时间对比', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('时间 (分钟)');
grid on;

% 调整整体布局
sgtitle('VMD消融实验综合对比 (Ablation Study Comprehensive Comparison)', ...
    'FontSize', 14, 'FontWeight', 'bold');

% 保存图形
saveas(gcf, 'Ablation_Study_Comparison.png');
saveas(gcf, 'Ablation_Study_Comparison.fig');
fprintf("对比图表已保存为 'Ablation_Study_Comparison.png'\n\n");

%% 保存完整对比结果
comparison_results = struct();
comparison_results.full_model = results_full;
comparison_results.ablation_model = results_ablation;
comparison_results.improvements = struct();
comparison_results.improvements.RMSE_percent = rmse_diff;
comparison_results.improvements.MAE_percent = mae_diff;
comparison_results.improvements.MAPE_percent = mape_diff;
comparison_results.improvements.R2_percent = r2_diff;
comparison_results.improvements.Time_percent = time_diff;

save('Ablation_Study_Comparison_Results.mat', 'comparison_results');
fprintf("完整对比结果已保存为 'Ablation_Study_Comparison_Results.mat'\n");

%% 生成CSV报告
fprintf("生成CSV格式报告...\n");
fid = fopen('Ablation_Study_Report.csv', 'w');
fprintf(fid, 'Metric,Full Model,Ablation Model,Difference (%%)\n');
fprintf(fid, 'RMSE,%.6e,%.6e,%.2f%%\n', results_full.RMSE, results_ablation.RMSE, rmse_diff);
fprintf(fid, 'MAE,%.6e,%.6e,%.2f%%\n', results_full.MAE, results_ablation.MAE, mae_diff);
fprintf(fid, 'MAPE,%.4f%%,%.4f%%,%.2f%%\n', results_full.MAPE, results_ablation.MAPE, mape_diff);
fprintf(fid, 'R2,%.6f,%.6f,%.2f%%\n', results_full.R2, results_ablation.R2, r2_diff);
fprintf(fid, 'Time (seconds),%.2f,%.2f,%.2f%%\n', results_full.Time, results_ablation.Time, time_diff);
fprintf(fid, 'Time (minutes),%.2f,%.2f,-\n', results_full.Time/60, results_ablation.Time/60);
fclose(fid);
fprintf("CSV报告已保存为 'Ablation_Study_Report.csv'\n\n");

%% 总结
fprintf("===============================================\n");
fprintf("           实验总结 (Summary)\n");
fprintf("===============================================\n\n");

% 判断VMD的效果
if rmse_diff > 0 && mae_diff > 0 && mape_diff > 0
    fprintf("✓ VMD分解显著改善了模型性能\n");
    fprintf("  - RMSE降低了 %.2f%%\n", rmse_diff);
    fprintf("  - MAE降低了 %.2f%%\n", mae_diff);
    fprintf("  - MAPE降低了 %.2f%%\n", mape_diff);
    fprintf("  - R²提高了 %.4f\n", results_ablation.R2 - results_full.R2);
elseif rmse_diff < -5  % 如果RMSE增加超过5%
    fprintf("✗ VMD分解未能改善模型性能\n");
    fprintf("  消融版本(不带VMD)表现更好\n");
else
    fprintf("≈ 两个版本性能相近\n");
    fprintf("  VMD的效果不明显\n");
end

fprintf("\n运行时间方面:\n");
if time_diff > 0
    fprintf("  - 完整版本需要额外 %.2f%% 的时间 (%.1f秒)\n", ...
        time_diff, results_full.Time - results_ablation.Time);
else
    fprintf("  - 消融版本运行时间更长\n");
end

fprintf("\n建议:\n");
if rmse_diff > 10  % 如果改善超过10%
    fprintf("  VMD分解带来了显著的性能提升，建议在实际应用中使用完整版本。\n");
elseif rmse_diff > 0 && time_diff > 50  % 改善小但时间增加很多
    fprintf("  VMD带来的性能提升有限，但计算成本较高。\n");
    fprintf("  需要根据实际应用场景权衡准确度和效率。\n");
else
    fprintf("  考虑使用更简单的消融版本，可以节省计算资源。\n");
end

fprintf("\n===============================================\n");
fprintf("消融实验对比完成！\n");
fprintf("Ablation Study Comparison Completed!\n");
fprintf("===============================================\n");

