# 无刷电机 FOC 图形化算法库 V2.0 · R2022a

本目录可以独立使用。主库 [FOC_Graphical.slx](FOC_Graphical.slx) 包含 23 个可拖拽的子系统，按信号与运动、矢量控制、调节器、监控诊断排列。数学与离散控制以基础算子构成，状态管理使用 Stateflow。MATLAB Function 仅用于数值求模长和跨圈增量两种局部计算。已在 MATLAB R2022a、Simulink 10.5、Stateflow 10.6 环境完成普通离散仿真。

## 看懂六个重点模块

在本目录下运行 `open_system('FOC_Graphical')`。主库各块支持双击或选中后按 Ctrl+U 进入。打开名为 Sequence 的 Chart 可查看 Stateflow 状态图。图中橙色的 1/z 块表示上一拍状态，蓝色开关根据条件选择信号。库内每个实例各自保存状态，调用方提供采样节拍。

| 从这里进入 | 沿线看什么 |
|---|---|
| [CurrentLADRC](CurrentLADRC.png) → QAxis → [ESO](CurrentLADRC_QAxis_ESO.png) | 先看上一拍受限电压怎样进入 Forced。Residual 形成观测误差。Z1、Z2 分行更新，回到 QAxis 看 Tracking、Control、Reject 和 Command 如何合成 Uq。DAxis 结构对称。 |
| [SpeedLADRC](SpeedLADRC.png) → Regulator → ESO | 与电流环对照，输入变成转速和上一拍 Iq，输出经 CurrentLimit 成为电流请求。 |
| [VoltageLimit](VoltageLimit.png) → Normalize | 由母线电压和电压模长计算调制度，超限时同一缩放系数作用于两轴。Check 负责校验，Magnitude 里只有 hypot 使用 MATLAB Function。 |
| [SVPWM](SVPWM.png) → Phases → Envelope → Modulator | 从 αβ 还原三相电压，计算极值中点和线电压跨度，最后由 PhaseA、PhaseB、PhaseC 分别得到占空比。 |
| [PositionPD](PositionPD.png) → D | 观察 LastError 和 LastEnable。复位后第一拍抑制微分冲击，微分项和合成指令分别限幅。 |
| [MotorManager](MotorManager.png) → [Sequence](Sequence.png) | 状态图负责启停和对齐。Safety → Watchdog 处理等待超时，Safety → Lost 检查反馈丢失，Outputs 由模式号解码输出权限。 |

![q 轴扩张状态观测器](CurrentLADRC_QAxis_ESO.png)

### 读懂状态图

Drive 是父状态。正常启动依次为 Idle (0)、WaitPWM (1)、可选 AlignRotor (2)、WaitRun (3)、Running (4)。进入 Fault (5) 会撤销全部输出请求。等待阶段按实际执行拍计数。超时原因单独锁存。只有外部故障解除、撤销请求并复位才返回 Idle。

![状态图](Sequence.png)

### 复用时的建模约定

1. 数学、坐标变换、滤波、斜率、离散控制与限幅用基础块，闭环用层次化子系统。以后新增 PI 同样按此约定设计。本版延续 V1 功能范围，没有另增 PI 控制器。
2. 只有局部复杂运算使用 MATLAB Function。跨圈差值由 PositionSum、AngleSpeed 和 PositionJump 各自实例化 CircularDiff。VoltageLimit 调用 Hypot。其余控制量及动态更新可以沿基础块连线查看。
3. 启停顺序和模式迁移用 Stateflow，逻辑判据、计时以及权限分配在图外分层。硬件采样、驱动和寄存器配置留给项目适配层。算法库不绑定具体 MCU。
4. 两版保留相同的 23 个外部接口，使用独立的库名和模型名。

## 从电流波形开始

在 MATLAB 中切换到这个目录，按需执行下列命令。直接运行示例即可记录信号，不需要加载外部参数文件、硬件、外部函数调用或工作区初始化脚本。

~~~matlab
% 先将 MATLAB 当前文件夹设为本说明所在目录
open_system('FOC_Graphical')
open_system('FOC_Graphical_Demo')
[out,T] = run_v2_demo;
~~~

上面最后一行运行已保存的 [电流闭环示例](FOC_Graphical_Demo.slx)，返回仿真结果和数据表，绘制三组曲线并更新本目录的 [demo_waveforms.csv](demo_waveforms.csv)。也可直接点击模型的运行按钮，在仿真数据检查器中选择本次运行的下列信号。

| 先看什么 | 观察方法 |
|---|---|
| 给定和跟踪 | 将 IqRef_A、IqRefAc_A、Iq_A 放在同一坐标轴。5 ms 时目标变为 4 A，35 ms 反向至 −3 A，65 ms 回零。 |
| 电压约束 | 对照 UqRaw_V、UqLin_V、Limited，放大 35 至 39 ms。4 V 母线、0.90 调制裕量对应最大矢量约 2.078 V。 |
| 调制 | 对照 DutyA、DutyB、DutyC。电角度固定为 0，Ud 为 0，所以 A 相始终为 0.5，B、C 相随 Uq 互补变化。 |

![电流、电压和占空比实测仿真曲线](tracking.png)

示例按 100 μs 步长运行 80 ms。绕组采用 R = 0.4 Ω、L = 1 mH 的单轴离散近似，Iq[k+1] = 0.96 Iq[k] + 0.1 UqLin[k]。反馈取自受限电压驱动的绕组模型。SVPWM 平行计算占空比，测试脚本由占空比反算电压核对调制。模型没有模拟逆变器开关、死区、机械负载或反电势。示范增益、母线和限幅仅适用于该实验。

[示例全图](demo_preview.png) · [模型库全图](library_preview.png) · [端口及激励手册](MODULES.md)

## 单独学习一个模块

~~~matlab
[out,T] = explore_v2_block('RampRate');
[out2,T2] = explore_v2_block('PositionSum');
[out3,T3] = explore_v2_block('CurrentLADRC');
~~~

每次生成独立的临时模型 V2_Explore_模块名，在 MATLAB 桌面打开，自动运行 8 拍并显示输入和输出。输入块可编辑，关闭同名临时模型后可以重复生成。可把参数换为 [模块手册](MODULES.md) 中的任意名称。测试中部分输入是人为构造的独立序列，主要验证单拍状态更新。需要看闭环动态时用上面的电流示例。

## 在新项目中使用

1. 仅将本目录加入本次 MATLAB 搜索路径。无需递归添加 math，避免短名称与项目函数冲突。打开主库直接拖入所需块。也可通过 slblocks.m 在刷新库浏览器后查找 FOC V2 | Graphical Algorithms。这里没有改写 MATLAB 启动脚本或永久路径。
2. 保留工程中的库链接并记录使用的库版本。双击或选中块后用 Ctrl+U 查看内部端口和算法。按手册接入参数、使能和复位。示例中参数都通过标量端口给出，不需要全局数据字典。
3. 输入按有限的 double 标量验证。使能为 0 或 1。调用环境必须离散，Ts_s 是算法系数输入，不能设置任务调度。让实际执行周期与 Ts_s 一致。跨任务信号先在工程侧完成一致性和速率转换。
4. 按对象确定电流方向、零位、电角度与机械角度关系、母线范围和驱动约束。启动与故障逻辑需要和具体硬件逐项确认。硬件使能、比较寄存器、短路保护和最终关断路径由目标工程负责。

~~~matlab
addpath(pwd)
open_system('FOC_Graphical')
~~~

## 控制器接线要点

- 两类 LADRC 均用 e = y − z1，按前向欧拉更新 z1 和 z2。z1 的导数为 z2 + b0·uPrev + 2·wo·e，z2 的导数为 wo²·e。原始请求为 [wc·(ref − z1) − z2] / b0。本实现假定正增益和正确反馈极性。wc 与 wo 用 rad/s。
- CurrentLADRC 的 bD、bQ 单位为 A/(V·s)，两轴独立。将原始电压送入 VoltageLimit，对受限的 d、q 电压各延迟一拍后回送。示例只激励 q 轴。若调制器仍会二次截断，需按最终可实现电压修正回送值。
- SpeedLADRC 输出 A，使用机械 rad/s，b0 表示每安培产生的机械角加速度。电角速度转换为机械角速度时除以极对数。PositionPD 使用统一的机械弧度，不可直接接入计数。
- 诊断计数按任务执行次数计算。FaultDebounce 和 OverCurrent 失能会清状态，ShortSuspect 失能仍保持已经锁存的异常。MotorManager 将故障置于运行命令之前，等待反馈超时进入状态 5。fault 解除后须撤销 request 并给 reset 才能解锁。所有对齐和 PWM 输出为逻辑请求。

## 回归与维护

~~~matlab
verify_v2
~~~

该命令核对 23 个模块的端口名和顺序、Stateflow 状态结构以及局部 MATLAB Function 分布，运行 [库块测试](test_v2_library.m) 和带断言的示例。运行会更新 [block_results.csv](block_results.csv) 与 [demo_waveforms.csv](demo_waveforms.csv)。[v2_catalog.m](v2_catalog.m) 按端口顺序存放参数化用例及预期值。每块检查所有输出的样本数和有限性，指定通道的绝对误差要求小于 1e−8。示例还检查 9 路时间轴、到达给定、限幅触发、斜率、占空比及调制电压一致性。

扩展对照用 [compare_v2_with_v1.m](compare_v2_with_v1.m)。仅该项需要同一仓库中的 Function_V1/kernels 文件夹。测试从 V1 的独立 MATLAB 源码计算参照值，逐项比较 V2 库块全部输出，每块 96 拍，见 [comparison.csv](comparison.csv)。结果只覆盖所列合成输入和 double 类型。

### 维护源文件

- [build_graphical_v2.m](build_graphical_v2.m) 创建 SLX 库及子系统。每个网络的算子名称、运算和来源定义在 [v2_networks.m](v2_networks.m)，符号 z 对应 Unit Delay，sw 对应 Switch，/2 等表示上游第 2 个输出端口。修改基础图形结构时同时维护生成脚本和用例。
- [v2_place_eso.m](v2_place_eso.m) 为三个 ESO 实例安排分区与局部信号标签，显式连接各条反馈线。调整 ESO 运算时同步检查该文件。
- [v2_manager.m](v2_manager.m) 创建 Stateflow 层级和转移。两个局部函数在 [math](math) 下，已经嵌入主库。使用现成库无需将 math 添加到 MATLAB 路径。

正常使用无须重建。若维护源码，应先备份库、关闭相关模型，在本目录全新 MATLAB 会话依次运行 build_graphical_v2、build_v2_demo 和 verify_v2。构建函数覆盖同名 SLX，直接在 SLX 内部修改的内容会丢失。重建已有文件时可能出现同名提示，先检查 which -all FOC_Graphical 及 which -all FOC_Graphical_Demo 只指向当前目录。

本版已在 R2022a 完成普通仿真、短序列回归和简化电流闭环验证。未进行完整电机机械闭环、单精度或定点、代码生成、硬件在环、实机及量产保护验证。
