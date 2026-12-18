# FOC 图形化算法库 V2 · 端口及测试手册

每个标题下的端口严格按模块从上到下排列。进入 FOC_Graphical 下同名子系统查看算法。内部端口编号以 Inport 和 Outport 上的数字为准。所有端口按离散标量 double 验证，布尔量以 0 和 1 表示。角度单位由端口后缀或 period 决定。只向算法传递已校验的有限输入。

运行 `[out,T] = explore_v2_block('RampRate')` 即可观察一个模块的 8 拍输入输出。把名称换成下表中的任一个。独立样例用 1 ms 离散步长，表内示例数值仅用于回归，回到真实项目需按实际调度周期设计。

| 模块 | 功能 | 复用优先级 | 逐点比较数 |
|---|---|---|---:|
| [RampRate](#ramprate) | 双向给定斜坡 | 极高 | 16 |
| [AngleWrap](#anglewrap) | 单圈归一化 | 极高 | 16 |
| [PositionSum](#positionsum) | 累计位置 | 极高 | 16 |
| [AngleSpeed](#anglespeed) | 角差测速 | 高 | 16 |
| [AngleLead](#anglelead) | 采样与执行角 | 高 | 16 |
| [SignalSelect](#signalselect) | 即时信号选择 | 高 | 16 |
| [QualifiedSelect](#qualifiedselect) | 延时使能选择 | 高 | 8 |
| [PhaseCurrent](#phasecurrent) | 三相滤波与平衡 | 极高 | 24 |
| [Clarke](#clarke) | 三相至静止坐标 | 极高 | 16 |
| [Park](#park) | 静止至旋转坐标 | 极高 | 16 |
| [TorqueSPM](#torquespm) | 表贴电机转矩估算 | 极高 | 8 |
| [InversePark](#inversepark) | 旋转至静止坐标 | 极高 | 16 |
| [VoltageLimit](#voltagelimit) | 母线约束与矢量限幅 | 极高 | 40 |
| [SVPWM](#svpwm) | 中心对称空间矢量调制 | 极高 | 32 |
| [CurrentLADRC](#currentladrc) | 双轴电流自抗扰 | 极高 | 40 |
| [SpeedLADRC](#speedladrc) | 速度自抗扰 | 极高 | 24 |
| [PositionPD](#positionpd) | 位置转速度 | 高 | 24 |
| [TargetReached](#targetreached) | 到位确认与锁存 | 高 | 8 |
| [FaultDebounce](#faultdebounce) | 连续确认与恢复 | 高 | 8 |
| [OverCurrent](#overcurrent) | 相电流超限确认 | 高 | 16 |
| [ShortSuspect](#shortsuspect) | 严重过流疑似短路 | 高 | 16 |
| [PositionJump](#positionjump) | 位置跳变监测 | 高 | 16 |
| [MotorManager](#motormanager) | 启停握手模板 | 高 | 32 |

每个模块还会检查所有输出是否具有 8 个有限样本。测试向量及各拍预期值保存在 [v2_catalog.m](v2_catalog.m)。

## RampRate

**双向给定斜坡**　·　`FOC_Graphical/RampRate`　·　极高

每秒斜率乘采样时间。按目标符号区分加减速，跨零沿用目标方向。失能或复位回到 initial，要求斜率非负。

- 输入顺序　`ref` → `enable` → `reset` → `accel` → `decel` → `Ts_s` → `initial`
- 输出顺序　`cmd` → `ramping`
- 预期值比较　`cmd`、`ramping`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `ref` | 3 → 3 → 1 → -2 → -2 → -2 → 3 → 0 |
| `enable` | 1 → 1 → 1 → 1 → 1 → 1 → 0 → 1 |
| `reset` | 0 → 0 → 0 → 0 → 0 → 1 → 0 → 0 |
| `accel` | 1000 |
| `decel` | 500 |
| `Ts_s` | 0.001 |
| `initial` | 0 |


## AngleWrap

**单圈归一化**　·　`FOC_Graphical/AngleWrap`　·　极高

角度与周期同单位，输出 [0,period)。支持多圈及负值。

- 输入顺序　`angle` → `period`
- 输出顺序　`wrapped` → `valid`
- 预期值比较　`wrapped`、`valid`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `angle` | -1 → 4096 → 8193 → -8195 → 30 |
| `period` | 4096 → 4096 → 4096 → 4096 → 0 |


## PositionSum

**累计位置**　·　`FOC_Graphical/PositionSum`　·　极高

保持与输入相同的角度单位。使能首拍建立基准，失能清零，正反向跨圈采用最短增量。恰好半圈无效，重新定基准。

- 输入顺序　`angle` → `period` → `enable` → `reset`
- 输出顺序　`position` → `delta` → `valid`
- 预期值比较　`position`、`valid`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `angle` | 4094 → 1 → 4095 → 2047 → 2048 → 9 → 12 → 15 |
| `period` | 4096 |
| `enable` | 1 → 1 → 1 → 1 → 1 → 0 → 1 → 1 |
| `reset` | 0 |


## AngleSpeed

**角差测速**　·　`FOC_Graphical/AngleSpeed`　·　高

每周期为一电圈时输出电角速度。alpha 为新样本权重 0…1。零速带只作用于输出。无效增量保持滤波值。

- 输入顺序　`angle` → `period` → `enable` → `reset` → `Ts_s` → `alpha` → `dead_radps`
- 输出顺序　`omega_radps` → `delta` → `valid`
- 预期值比较　`omega_radps`、`valid`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `angle` | 7 → 0 → 1 → 0 → 4 → 5 → 5 → 6 |
| `period` | 8 |
| `enable` | 1 |
| `reset` | 0 → 0 → 0 → 0 → 0 → 1 → 0 → 0 |
| `Ts_s` | 0.001 |
| `alpha` | 1 |
| `dead_radps` | 0 |


## AngleLead

**采样与执行角**　·　`FOC_Graphical/AngleLead`　·　高

角度统一为电弧度。先加零位偏置，再按电角速度和等效延时预测电压生效角。

- 输入顺序　`theta_rad` → `we_radps` → `delay_s` → `bias_rad`
- 输出顺序　`park_rad` → `ipark_rad` → `lead_rad`
- 预期值比较　`ipark_rad`、`lead_rad`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `theta_rad` | 0 → 0 → 6.2 |
| `we_radps` | 100 → -100 → 100 |
| `delay_s` | 0.001 |
| `bias_rad` | 0 |


## SignalSelect

**即时信号选择**　·　`FOC_Graphical/SignalSelect`　·　高

仅在申请和许可同时有效时选用注入值。交付默认将两者接 0。

- 输入顺序　`normal` → `testValue` → `request` → `permit`
- 输出顺序　`value` → `active`
- 预期值比较　`value`、`active`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `normal` | 2 |
| `testValue` | 9 |
| `request` | 0 → 1 → 1 → 0 |
| `permit` | 0 → 0 → 1 → 1 |


## QualifiedSelect

**延时使能选择**　·　`FOC_Graphical/QualifiedSelect`　·　高

连续许可满 N 拍后切入测试输入，撤销任一条件或复位立即回正常通道。为独立定义的延时策略。

- 输入顺序　`normal` → `testValue` → `request` → `permit` → `delayTicks` → `reset`
- 输出顺序　`value` → `active`
- 预期值比较　`value`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `normal` | 2 |
| `testValue` | 8 |
| `request` | 1 |
| `permit` | 0 → 1 → 1 → 1 → 0 → 1 → 1 → 1 |
| `delayTicks` | 2 |
| `reset` | 0 → 0 → 0 → 0 → 0 → 0 → 1 → 0 |


## PhaseCurrent

**三相滤波与平衡**　·　`FOC_Graphical/PhaseCurrent`　·　极高

权重 alpha 在 0…1 之间。polarity 取 ±1。首拍或复位以实测值初始化滤波器。仅当相电流和应为零时启用 balance。

- 输入顺序　`ia_A` → `ib_A` → `ic_A` → `alpha` → `polarity` → `balance` → `reset`
- 输出顺序　`a_A` → `b_A` → `c_A` → `common_A`
- 预期值比较　`a_A`、`b_A`、`common_A`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `ia_A` | 4 → 1 → 1 → 1 |
| `ib_A` | 1 |
| `ic_A` | 1 |
| `alpha` | 0.5 |
| `polarity` | 1 |
| `balance` | 1 → 1 → 0 → 1 |
| `reset` | 0 → 0 → 0 → 1 |


## Clarke

**三相至静止坐标**　·　`FOC_Graphical/Clarke`　·　极高

幅值不变，输入顺序 A、B、C。保留三相输入，消去零序分量。

- 输入顺序　`a` → `b` → `c`
- 输出顺序　`alpha` → `beta`
- 预期值比较　`alpha`、`beta`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `a` | 1 → 0 → 2 |
| `b` | -0.5 → 0.8660254 → 2 |
| `c` | -0.5 → -0.8660254 → 2 |


## Park

**静止至旋转坐标**　·　`FOC_Graphical/Park`　·　极高

输入为电弧度。正 q 方向由 q = β cosθ − α sinθ 确定。保留小电流，无固定死区。

- 输入顺序　`alpha` → `beta` → `theta_rad`
- 输出顺序　`d` → `q`
- 预期值比较　`d`、`q`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `alpha` | 1 |
| `beta` | 2 |
| `theta_rad` | 0 → 1.570796 → 3.141593 → -1.570796 |


## TorqueSPM

**表贴电机转矩估算**　·　`FOC_Graphical/TorqueSPM`　·　极高

适用于表贴式 PMSM 的线性转矩估计。确认 Kt 和 Iq 的峰值或有效值口径一致。

- 输入顺序　`iq_A` → `Kt_NmPerA`
- 输出顺序　`torque_Nm`
- 预期值比较　`torque_Nm`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `iq_A` | 0 → 2 → -3 |
| `Kt_NmPerA` | 0.2 |


## InversePark

**旋转至静止坐标**　·　`FOC_Graphical/InversePark`　·　极高

与 Park 成对使用。调制侧采用电压生效时刻的电角度。

- 输入顺序　`d` → `q` → `theta_rad`
- 输出顺序　`alpha` → `beta`
- 预期值比较　`alpha`、`beta`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `d` | 1 |
| `q` | 2 |
| `theta_rad` | 0 → 1.570796 → 3.141593 → -1.570796 |


## VoltageLimit

**母线约束与矢量限幅**　·　`FOC_Graphical/VoltageLimit`　·　极高

m = √3·|U|/Udc。margin 在 (0,1]。连续限制到 margin，母线不足或参数错误时电压清零并置 valid=0。

- 输入顺序　`ud_V` → `uq_V` → `bus_V` → `margin` → `minBus_V`
- 输出顺序　`udLin_V` → `uqLin_V` → `mIn` → `mOut` → `limited` → `valid`
- 预期值比较　`udLin_V`、`uqLin_V`、`mOut`、`limited`、`valid`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `ud_V` | 3 |
| `uq_V` | 4 |
| `bus_V` | 17.32051 → 8.660254 → 0 → 2 → 17.32051 |
| `margin` | 0.9 → 0.9 → 0.9 → 0.9 → 0 |
| `minBus_V` | 5 |


## SVPWM

**中心对称空间矢量调制**　·　`FOC_Graphical/SVPWM`　·　极高

三相极值中点注入，超范围时等比缩放。minDuty 在 [0,0.5)。禁用或输入无效时输出 0，valid=0。输出为归一化调制指令。

- 输入顺序　`alpha_V` → `beta_V` → `bus_V` → `enable` → `minDuty`
- 输出顺序　`dutyA` → `dutyB` → `dutyC` → `clipped` → `valid`
- 预期值比较　`dutyA`、`dutyB`、`dutyC`、`clipped`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `alpha_V` | 0 → 4 → -4 → 12 → 0 → 0 → 0 |
| `beta_V` | 0 → 0 → 0 → 0 → 3.464102 → 0 → 0 |
| `bus_V` | 12 → 12 → 12 → 12 → 12 → 0 → 12 |
| `enable` | 1 → 1 → 1 → 1 → 1 → 1 → 0 |
| `minDuty` | 0.05 |


## CurrentLADRC

**双轴电流自抗扰**　·　`FOC_Graphical/CurrentLADRC`　·　极高

两轴各自整定。Prev 必须来自上一拍受限电压。外接 VoltageLimit。首次有效拍以反馈初始化；失能或复位时输出清零。

- 输入顺序　`idRef_A` → `iqRef_A` → `id_A` → `iq_A` → `udPrev_V` → `uqPrev_V` → `wcD` → `woD` → `bD` → `wcQ` → `woQ` → `bQ` → `Ts_s` → `enable` → `reset`
- 输出顺序　`udRaw_V` → `uqRaw_V` → `z1d` → `z2d` → `z1q` → `z2q` → `valid`
- 预期值比较　`udRaw_V`、`uqRaw_V`、`z1q`、`z2q`、`valid`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `idRef_A` | 1 |
| `iqRef_A` | 2 |
| `id_A` | 0 |
| `iq_A` | 0 → 1 → 0 → 0 |
| `udPrev_V` | 1 |
| `uqPrev_V` | 2 |
| `wcD` | 10 |
| `woD` | 20 |
| `bD` | 100 |
| `wcQ` | 10 |
| `woQ` | 20 |
| `bQ` | 100 |
| `Ts_s` | 0.001 |
| `enable` | 1 → 1 → 0 → 1 → 1 → 0 |
| `reset` | 0 → 0 → 0 → 0 → 1 → 0 |


## SpeedLADRC

**速度自抗扰**　·　`FOC_Graphical/SpeedLADRC`　·　极高

输入上一拍可执行 Iq，输出单位 A。wc、wo 为控制与观测带宽，b0 为机械角加速度对 Iq 的输入增益。对称限流。

- 输入顺序　`ref_radps` → `meas_radps` → `iqPrev_A` → `wc` → `wo` → `b0` → `Ts_s` → `max_A` → `enable` → `reset`
- 输出顺序　`iqRef_A` → `raw_A` → `z1` → `z2` → `saturated` → `valid`
- 预期值比较　`iqRef_A`、`saturated`、`z1`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `ref_radps` | 20 → 20 → -20 → 1 → 1 |
| `meas_radps` | 0 |
| `iqPrev_A` | 1 |
| `wc` | 10 |
| `wo` | 20 |
| `b0` | 100 |
| `Ts_s` | 0.001 |
| `max_A` | 1 |
| `enable` | 1 → 1 → 1 → 0 → 1 → 1 → 0 |
| `reset` | 0 → 0 → 0 → 0 → 0 → 1 → 0 |


## PositionPD

**位置转速度**　·　`FOC_Graphical/PositionPD`　·　高

使用机械弧度。D 项独立对称限幅，合成后再限速，首个有效拍抑制微分冲击。

- 输入顺序　`ref_rad` → `pos_rad` → `kp` → `kd` → `Ts_s` → `dMax_radps` → `max_radps` → `enable` → `reset`
- 输出顺序　`speed_radps` → `error_rad` → `dTerm_radps` → `limited`
- 预期值比较　`speed_radps`、`dTerm_radps`、`limited`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `ref_rad` | 1 → 2 → 1 → 1 → -3 → 1 |
| `pos_rad` | 0 |
| `kp` | 2 |
| `kd` | 0.1 |
| `Ts_s` | 0.001 |
| `dMax_radps` | 1 |
| `max_radps` | 4 |
| `enable` | 1 → 1 → 1 → 0 → 1 → 1 |
| `reset` | 0 → 0 → 0 → 0 → 0 → 1 |


## TargetReached

**到位确认与锁存**　·　`FOC_Graphical/TargetReached`　·　高

位置与速度同时达标并持续 N 拍。latch=1 锁存至复位或失能。新目标需由调用方给复位脉冲。

- 输入顺序　`error_rad` → `speed_radps` → `tol_rad` → `max_radps` → `ticks` → `latch` → `enable` → `reset`
- 输出顺序　`reached` → `count`
- 预期值比较　`reached`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `error_rad` | 1 → 0.1 → 0.1 → 0.1 → 1 → 1 → 0.1 → 0.1 |
| `speed_radps` | 0 → 1 → 0 → 0 → 0 → 0 → 0 → 0 |
| `tol_rad` | 0.1 |
| `max_radps` | 0.2 |
| `ticks` | 2 |
| `latch` | 1 |
| `enable` | 1 |
| `reset` | 0 → 0 → 0 → 0 → 0 → 1 → 0 → 0 |


## FaultDebounce

**连续确认与恢复**　·　`FOC_Graphical/FaultDebounce`　·　高

连续异常置位，连续正常清除，异常优先。失能清除历史。按执行拍计时。

- 输入顺序　`trip` → `clearOk` → `onTicks` → `offTicks` → `enable` → `reset`
- 输出顺序　`fault` → `highCount` → `lowCount`
- 预期值比较　`fault`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `trip` | 1 → 0 → 1 → 1 → 0 → 0 → 1 → 1 |
| `clearOk` | 1 |
| `onTicks` | 2 |
| `offTicks` | 2 |
| `enable` | 1 |
| `reset` | 0 → 0 → 0 → 0 → 0 → 0 → 0 → 1 |


## OverCurrent

**相电流超限确认**　·　`FOC_Graphical/OverCurrent`　·　高

独立的软件过流判据。最大相电流绝对值达到阈值连续 N 拍置位，降至恢复阈值连续 M 拍清除。配置错误报告 valid=0。

- 输入顺序　`ia_A` → `ib_A` → `ic_A` → `limit_A` → `recover_A` → `onTicks` → `offTicks` → `enable` → `reset`
- 输出顺序　`fault` → `peak_A` → `valid`
- 预期值比较　`fault`、`peak_A`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `ia_A` | 0 |
| `ib_A` | 0 → -5 → -6 → -4 → 3 → 2 → 9 → 9 |
| `ic_A` | 1 |
| `limit_A` | 5 |
| `recover_A` | 3 |
| `onTicks` | 2 |
| `offTicks` | 2 |
| `enable` | 1 → 1 → 1 → 1 → 1 → 1 → 1 → 0 |
| `reset` | 0 |


## ShortSuspect

**严重过流疑似短路**　·　`FOC_Graphical/ShortSuspect`　·　高

固定非重叠窗口内累计越限次数，达标锁存。复位仅在越限解除时清除。只能提示严重过流，不能识别短路根因。

- 输入顺序　`ia_A` → `ib_A` → `ic_A` → `threshold_A` → `hits` → `windowTicks` → `enable` → `reset`
- 输出顺序　`suspect` → `hitCount` → `peak_A` → `valid`
- 预期值比较　`suspect`、`hitCount`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `ia_A` | 10 → 0 → 10 → 0 → 11 → 0 → 0 → 10 |
| `ib_A` | 0 |
| `ic_A` | 0 |
| `threshold_A` | 10 |
| `hits` | 2 |
| `windowTicks` | 3 |
| `enable` | 1 → 1 → 1 → 0 → 1 → 1 → 1 → 1 |
| `reset` | 0 → 0 → 0 → 0 → 1 → 1 → 0 → 0 |


## PositionJump

**位置跳变监测**　·　`FOC_Graphical/PositionJump`　·　高

单圈角取最短增量。半圈或超阈值计异常。失能及复位清历史，首拍建立基准。阈值需小于半圈。

- 输入顺序　`angle` → `period` → `maxDelta` → `onTicks` → `offTicks` → `enable` → `reset`
- 输出顺序　`fault` → `delta` → `valid`
- 预期值比较　`fault`、`delta`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `angle` | 4095 → 1 → 100 → 250 → 251 → 252 → 2300 → 2310 |
| `period` | 4096 |
| `maxDelta` | 10 |
| `onTicks` | 2 |
| `offTicks` | 2 |
| `enable` | 1 |
| `reset` | 0 |


## MotorManager

**启停握手模板**　·　`FOC_Graphical/MotorManager`　·　高

0 停机，1 等 PWM，2 等对齐，3 等运行许可，4 运行，5 故障。超时或反馈丢失锁存。停机且无故障时复位。

- 输入顺序　`request` → `pwmReady` → `alignNeeded` → `alignDone` → `runReady` → `fault` → `reset` → `timeoutTicks`
- 输出顺序　`state` → `pwmReq` → `alignReq` → `currentEn` → `speedEn` → `timeout`
- 预期值比较　`state`、`pwmReq`、`speedEn`、`currentEn`

| 输入 | 回归激励（从左到右，末值保持到第 8 拍） |
|---|---|
| `request` | 1 → 1 → 1 → 1 → 1 → 1 → 0 → 0 |
| `pwmReady` | 0 → 1 → 1 → 1 → 1 → 1 → 1 → 1 |
| `alignNeeded` | 1 |
| `alignDone` | 0 → 0 → 1 → 1 → 1 |
| `runReady` | 0 → 0 → 0 → 1 → 1 |
| `fault` | 0 → 0 → 0 → 0 → 1 → 0 → 0 → 0 |
| `reset` | 0 → 0 → 0 → 0 → 0 → 0 → 1 → 0 |
| `timeoutTicks` | 3 |
