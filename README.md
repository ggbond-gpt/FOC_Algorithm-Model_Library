# FOC Algorithm Model Library

基于 MATLAB / Simulink R2022a 的无刷电机矢量控制学习与仿真库。包含 23 个可复用模块，两种实现共享相同的端口名称和顺序。

| 版本 | 适合用途 | 入口 |
|---|---|---|
| **V2 · 图形化混合建模** | 沿信号线学习坐标变换、LADRC、SVPWM、诊断和启停状态机 | [使用说明](Graphical_V2/README.md) · [模型库](Graphical_V2/FOC_Graphical.slx) · [模块手册](Graphical_V2/MODULES.md) |
| V1 · MATLAB Function | 阅读数学实现，运行独立测试，作为 V2 回归参照 | [使用说明](Function_V1/README.md) · [模型库](Function_V1/FOC_Algorithms.slx) · [算法源码](Function_V1/kernels) |

## 运行第一个实验

下载完整仓库并解压，或使用 Git 克隆。在 MATLAB 中将当前文件夹切换到仓库根目录。验证环境为 MATLAB R2022a、Simulink 10.5 和 Stateflow 10.6。

~~~matlab
cd('Graphical_V2')
open_system('FOC_Graphical')
open_system('FOC_Graphical_Demo')
[out,T] = run_v2_demo;
~~~

示例将 q 轴电流目标从 0 A 调到 4 A，再反向到 −3 A，最后回零。在仿真数据检查器中叠加 `IqRef_A`、`IqRefAc_A`、`Iq_A` 观察跟踪过程。放大 35 ms 附近的 `UqRaw_V` 和 `UqLin_V`，可以看到母线约束如何改变电压指令。

![q 轴电流、电压限幅与三相调制结果](Graphical_V2/tracking.png)

## 阅读模型

- [电流环观测器](Graphical_V2/CurrentLADRC_QAxis_ESO.png) 展开误差、受限电压反馈和两条离散状态更新路径。
- [电压矢量限幅](Graphical_V2/VoltageLimit.png) 与 [SVPWM](Graphical_V2/SVPWM.png) 展示从电压请求到三相占空比的计算。
- [Stateflow 启停状态图](Graphical_V2/Sequence.png) 展示等待 PWM、可选对齐、运行及故障锁存。

## 复现验证

留在 `Graphical_V2` 目录中运行以下命令。对照测试需要同一仓库中的 `Function_V1/kernels`。

~~~matlab
verify_v2
compare_v2_with_v1
[out,T] = explore_v2_block('CurrentLADRC');
~~~

[模块回归结果](Graphical_V2/block_results.csv) 包含 440 个预期值检查。[两版对照结果](Graphical_V2/comparison.csv) 覆盖每块 96 拍、共 7,392 个输出值。测试使用 double 标量及合成输入，当前示例采用固定电角度、单轴 RL 绕组。未验证完整机械系统、定点精度、代码生成或硬件保护。图中参数只适用于示例仿真。
