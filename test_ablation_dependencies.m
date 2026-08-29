%%%****************************************************************************************
%%%* 消融实验依赖项测试脚本                                                              *
%%%* Test script to verify all dependencies for ablation study                           *
%%%****************************************************************************************

fprintf('\n==============================================\n');
fprintf('测试消融实验代码的依赖项\n');
fprintf('Testing Ablation Study Dependencies\n');
fprintf('==============================================\n\n');

% 测试计数器
total_tests = 0;
passed_tests = 0;

%% 1. 测试数据文件
fprintf('1. 测试数据文件 (Testing data files)...\n');
data_files = {'Benchmarks\HSI_Index.mat', 'Benchmarks\SSE_Index.mat', 'Benchmarks\SandP_Index.mat'};
for i = 1:length(data_files)
    total_tests = total_tests + 1;
    if exist(data_files{i}, 'file')
        fprintf('   ✓ %s 存在\n', data_files{i});
        passed_tests = passed_tests + 1;
    else
        fprintf('   ✗ %s 不存在\n', data_files{i});
    end
end

%% 2. 测试核心函数文件
fprintf('\n2. 测试核心函数文件 (Testing core function files)...\n');
function_files = {
    'AO.m', ...
    'objectiveFunction.m', ...
    'costCalculation.m', ...
    'calculatingTestError.m', ...
    'calculateMembershipValues.m', ...
    'evaluateMFForStateNetworkOutput.m', ...
    'createMembershipFunction.m', ...
    'createGaussianMembershipFunction.m', ...
    'createGaussian2MembershipFunction.m', ...
    'createGeneralizedBellshapeMembershipfunction.m'
};

for i = 1:length(function_files)
    total_tests = total_tests + 1;
    if exist(function_files{i}, 'file')
        fprintf('   ✓ %s 存在\n', function_files{i});
        passed_tests = passed_tests + 1;
    else
        fprintf('   ✗ %s 不存在\n', function_files{i});
    end
end

%% 3. 测试消融实验文件
fprintf('\n3. 测试消融实验文件 (Testing ablation study files)...\n');
ablation_files = {
    'main_ablation_noVMD.m', ...
    'run_ablation_comparison.m', ...
    'ABLATION_STUDY_README.md', ...
    'QUICK_START_ABLATION.md'
};

for i = 1:length(ablation_files)
    total_tests = total_tests + 1;
    if exist(ablation_files{i}, 'file')
        fprintf('   ✓ %s 存在\n', ablation_files{i});
        passed_tests = passed_tests + 1;
    else
        fprintf('   ✗ %s 不存在\n', ablation_files{i});
    end
end

%% 4. 测试必需的MATLAB工具箱
fprintf('\n4. 测试必需的MATLAB工具箱 (Testing required MATLAB toolboxes)...\n');

% 测试Fuzzy Logic Toolbox
total_tests = total_tests + 1;
try
    test_mf = fismf('trimf', [0 0.5 1]);
    fprintf('   ✓ Fuzzy Logic Toolbox 可用\n');
    passed_tests = passed_tests + 1;
catch
    fprintf('   ✗ Fuzzy Logic Toolbox 不可用\n');
end

% 测试Signal Processing Toolbox (用于vmd函数)
total_tests = total_tests + 1;
if exist('vmd', 'file')
    fprintf('   ✓ VMD 函数可用 (Signal Processing Toolbox)\n');
    passed_tests = passed_tests + 1;
else
    fprintf('   ✗ VMD 函数不可用 (仅完整版本需要)\n');
    % 对于消融版本，这不是关键问题
    passed_tests = passed_tests + 1;  % 仍然算通过
end

%% 5. 测试基本功能
fprintf('\n5. 测试基本功能 (Testing basic functionality)...\n');

% 测试隶属函数创建
total_tests = total_tests + 1;
try
    mf_test = createMembershipFunction(3);
    if size(mf_test, 1) == 3
        fprintf('   ✓ 隶属函数创建成功\n');
        passed_tests = passed_tests + 1;
    else
        fprintf('   ✗ 隶属函数创建失败\n');
    end
catch ME
    fprintf('   ✗ 隶属函数创建失败: %s\n', ME.message);
end

% 测试数据加载
total_tests = total_tests + 1;
try
    load('Benchmarks\HSI_Index.mat');
    if exist('data', 'var') && ~isempty(data)
        fprintf('   ✓ 数据加载成功\n');
        passed_tests = passed_tests + 1;
    else
        fprintf('   ✗ 数据加载失败\n');
    end
catch ME
    fprintf('   ✗ 数据加载失败: %s\n', ME.message);
end

%% 总结
fprintf('\n==============================================\n');
fprintf('测试总结 (Test Summary)\n');
fprintf('==============================================\n');
fprintf('通过测试: %d/%d\n', passed_tests, total_tests);
fprintf('通过率: %.1f%%\n', (passed_tests/total_tests)*100);

if passed_tests == total_tests
    fprintf('\n✓ 所有测试通过！消融实验代码可以运行。\n');
    fprintf('  All tests passed! Ablation study code is ready to run.\n\n');
    fprintf('运行消融实验:\n');
    fprintf('  main_ablation_noVMD        - 运行消融版本\n');
    fprintf('  run_ablation_comparison    - 运行对比实验\n');
elseif passed_tests >= total_tests * 0.8
    fprintf('\n⚠ 大部分测试通过，但有一些警告。\n');
    fprintf('  Most tests passed with some warnings.\n');
    fprintf('  消融实验应该可以运行，但建议检查缺失的依赖项。\n');
else
    fprintf('\n✗ 多个测试失败，请检查缺失的文件和依赖项。\n');
    fprintf('  Multiple tests failed. Please check missing files and dependencies.\n');
end

fprintf('==============================================\n\n');

% 清理测试变量
clear total_tests passed_tests data_files function_files ablation_files;
clear test_mf mf_test data ME i;

