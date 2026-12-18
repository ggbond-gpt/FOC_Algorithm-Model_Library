function [inputs,outputs,rows,links,info]=v2_networks(key)
% Each row defines one named Simulink block, its operation and source ports.
% The last line selects the wires going to the Outports, in interface order.
switch key
case 'Park'
    inputs=''; outputs='';
    info='电角度 rad   |   d = α cosθ + β sinθ     q = β cosθ − α sinθ';
    rows={
        'Cos cos theta_rad'
        'Sin sin theta_rad'
        'AlphaCos ** alpha Cos'
        'BetaSin ** beta Sin'
        'BetaCos ** beta Cos'
        'AlphaSin ** alpha Sin'
        'Direct ++ AlphaCos BetaSin'
        'Quadrature +- BetaCos AlphaSin'
    };
    links='Direct Quadrature';
case 'AngleWrap'
    inputs=''; outputs='';
    info='单圈范围  [0, period)   |   无效周期置零';
    rows={
        'Zero const 0'
        'One const 1'
        'MaxFloat const realmax'
        'Magnitude abs angle'
        'AngleOK <= Magnitude MaxFloat'
        'Positive > period Zero'
        'Bounded <= period MaxFloat'
        'Safe AND Positive Bounded AngleOK'
        'Divisor sw period Safe One'
        'Modulo mod angle Divisor'
        'Result sw Modulo Safe Zero'
        'Flag real Safe'
    };
    links='Result Flag';
case 'TorqueSPM'
    inputs=''; outputs='';
    info='Te = Kt × Iq';
    rows={
        'Torque ** iq_A Kt_NmPerA'
    };
    links='Torque';
case 'SignalSelect'
    inputs=''; outputs='';
    info='测试申请和许可须同时满足';
    rows={
        'Requested bool request'
        'Permission bool permit'
        'Allowed AND Requested Permission'
        'Override sw testValue Allowed normal'
        'Flag real Allowed'
    };
    links='Override Flag';
case 'Clamp'
    inputs='signal bound'; outputs='result';
    info='上下限对称限幅';
    rows={
        'Low gain -1 bound'
        'Upper min signal bound'
        'Lower max Upper Low'
    };
    links='Lower';
case 'PositionPD'
    inputs=''; outputs='';
    info='位置误差 → 比例和差分 → 分级限速';
    rows={
        'On bool enable'
        'Zero const 0'
        'One const 1'
        'Positive > Ts_s Zero'
        'Bounds >= dMax_radps Zero'
        'SpeedOK >= max_radps Zero'
        'ArmedInput bool reset'
        'Armed NOT ArmedInput'
        'Running AND On Armed Positive Bounds SpeedOK'
        'Interval sw Ts_s Positive One'
        'Error +- ref_rad pos_rad'
        'P ** kp Error'
        'D Derivative Error Interval kd dMax_radps Running'
        'Request ++ P D'
        'SpeedLimit Clamp Request max_radps'
        'Output sw SpeedLimit Running Zero'
        'Clamped ~= Request SpeedLimit'
        'Active AND Running Clamped'
        'Flag real Active'
    };
    links='Output Error D Flag';
case 'Derivative'
    inputs='err Ts Kd cap Enabled'; outputs='dTerm';
    info='首个有效拍抑制微分冲击   |   Kd × Δe / Ts';
    rows={
        'LastError z 0 err'
        'LastEnable z 0 Enabled'
        'Ready AND LastEnable Enabled'
        'Change +- err LastError'
        'Rate */ Change Ts'
        'Weighted ** Kd Rate'
        'DLimit Clamp Weighted cap'
        'Zero const 0'
        'NoKick sw DLimit Ready Zero'
    };
    links='NoKick';
case 'Observer'
    inputs='y uPrev wo b0 Ts enabled'; outputs='Z1 Z2';
    info='离散扩张状态观测器   |   橙色延时块保存上一拍状态';
    rows={
        'Xprev z 0 Xnext'
        'Vprev z 0 Vnext'
        'Armed z 0 enabled'
        'Active AND Armed enabled'
        'Residual +- y Xprev'
        'Injection ** wo Residual'
        'Correction gain 2 Injection'
        'Forced ** b0 uPrev'
        'Xdot +++ Vprev Forced Correction'
        'Vdot ** wo Injection'
        'DX ** Xdot Ts'
        'DV ** Vdot Ts'
        'Xsum ++ Xprev DX'
        'Vsum ++ Vprev DV'
        'Zero const 0'
        'Initialize sw Xsum Armed y'
        'Xnext sw Initialize enabled Zero'
        'Vnext sw Vsum Active Zero'
    };
    links='Xnext Vnext';
case 'LADRC'
    inputs='reference meas previous wc wo b0 Ts run'; outputs='raw Z1 Z2';
    info='线性自抗扰控制   |   观测值反馈和扰动补偿';
    rows={
        'ESO Observer meas previous wo b0 Ts run'
        'Tracking +- reference ESO'
        'Control ** wc Tracking'
        'Reject +- Control ESO/2'
        'One const 1'
        'Zero const 0'
        'Divisor sw b0 run One'
        'Command */ Reject Divisor'
        'Gate sw Command run Zero'
    };
    links='Gate ESO ESO/2';
case 'GainsOK'
    inputs='wc wo b0'; outputs='ok';
    info='检查带宽和输入增益';
    rows={
        'Zero const 0'
        'Positive min wc wo b0'
        'Check > Positive Zero'
    };
    links='Check';
case 'CurrentLADRC'
    inputs=''; outputs='';
    info='双轴电流环   |   D、Q 轴独立观测，Prev 输入接上一拍受限电压';
    rows={
        'On bool enable'
        'Dparams GainsOK wcD woD bD'
        'Qparams GainsOK wcQ woQ bQ'
        'Zero const 0'
        'Sampling > Ts_s Zero'
        'ClearInput bool reset'
        'Clear NOT ClearInput'
        'Permit AND On Clear Sampling Dparams Qparams'
        'DAxis LADRC idRef_A id_A udPrev_V wcD woD bD Ts_s Permit'
        'QAxis LADRC iqRef_A iq_A uqPrev_V wcQ woQ bQ Ts_s Permit'
        'Status real Permit'
    };
    links='DAxis QAxis DAxis/2 DAxis/3 QAxis/2 QAxis/3 Status';
case 'SpeedLADRC'
    inputs=''; outputs='';
    info='机械角速度 → LADRC → 电流请求   |   显式反馈前一拍可执行 Iq';
    rows={
        'On bool enable'
        'Params GainsOK wc wo b0'
        'Zero const 0'
        'Positive min Ts_s max_A'
        'Range > Positive Zero'
        'ClearInput bool reset'
        'Clear NOT ClearInput'
        'Permit AND On Clear Range Params'
        'Regulator LADRC ref_radps meas_radps iqPrev_A wc wo b0 Ts_s Permit'
        'Bound max Zero max_A'
        'CurrentLimit Clamp Regulator Bound'
        'Compare ~= Regulator CurrentLimit'
        'Limited real Compare'
        'Status real Permit'
    };
    links='CurrentLimit Regulator Regulator/2 Regulator/3 Limited Status';
case 'InversePark'
    inputs=''; outputs='';
    info='用电压实际生效角作逆变换';
    rows={
        'Cos cos theta_rad'
        'Sin sin theta_rad'
        'Dcos ** d Cos'
        'Qsin ** q Sin'
        'Qcos ** q Cos'
        'Dsin ** d Sin'
        'Alpha +- Dcos Qsin'
        'Beta ++ Dsin Qcos'
    };
    links='Alpha Beta';
case 'Clarke'
    inputs=''; outputs='';
    info='ABC → αβ   |   幅值不变，消除公共分量';
    rows={
        'Twice gain 2 a'
        'Difference +-- Twice b c'
        'AxisA gain 1/3 Difference'
        'Offset +- b c'
        'AxisB gain 1/sqrt(3) Offset'
    };
    links='AxisA AxisB';
case 'AngleLead'
    inputs=''; outputs='';
    info='采样角与电压生效角   |   电角速度 × 执行延时';
    rows={
        'FullTurn const 2*pi'
        'Aligned ++ theta_rad bias_rad'
        'AtSample mod Aligned FullTurn'
        'Advance ** we_radps delay_s'
        'Predicted ++ AtSample Advance'
        'AtPWM mod Predicted FullTurn'
    };
    links='AtSample AtPWM Advance';
case 'VoltageLimit'
    inputs=''; outputs='';
    info='电压矢量同比缩放   |   m = √3 × hypot(Ud,Uq) / Udc';
    rows={
        'Check VoltageOK ud_V uq_V bus_V margin minBus_V'
        'Magnitude StableNorm ud_V uq_V'
        'Normalize ScaleFactor Magnitude bus_V margin Check'
        'Direct ScaleOutput ud_V Normalize Check'
        'Quadrature ScaleOutput uq_V Normalize Check'
        'Ratio ** Normalize/2 Normalize'
        'ValidFlag real Check'
    };
    links='Direct Quadrature Normalize/2 Ratio Normalize/3 ValidFlag';
case 'VoltageOK'
    inputs='d q bus reserve minimum'; outputs='ok';
    info='检查母线、裕量和数值范围';
    rows={
        'Zero const 0'
        'One const 1'
        'MaxFloat const realmax'
        'Bus >= bus minimum'
        'Lower min bus reserve'
        'Positive > Lower Zero'
        'Upper <= reserve One'
        'Ad abs d'
        'Aq abs q'
        'Fd <= Ad MaxFloat'
        'Fq <= Aq MaxFloat'
        'Fb <= bus MaxFloat'
        'Check AND Bus Positive Upper Fd Fq Fb'
    };
    links='Check';
case 'StableNorm'
    inputs='x y'; outputs='length_V';
    info='缩放后求模，避免先平方造成溢出';
    rows={
        'Hypot function x y'
    };
    links='Hypot';
case 'ScaleFactor'
    inputs='magnitude bus margin ok'; outputs='scale mRaw limited';
    info='调制度大于裕量时等比例缩小   |   零电压向量不参与除法';
    rows={
        'One const 1'
        'Zero const 0'
        'SafeBus sw bus ok One'
        'Root3 gain sqrt(3) magnitude'
        'Ratio */ Root3 SafeBus'
        'Modulation sw Ratio ok Zero'
        'Beyond > Modulation margin'
        'Limit AND ok Beyond'
        'SafeRatio sw Modulation Limit One'
        'Shrink */ margin SafeRatio'
        'Factor sw Shrink Limit One'
        'Flag real Limit'
    };
    links='Factor Modulation Flag';
case 'ScaleOutput'
    inputs='u gainK ok'; outputs='limited_V';
    info='同比缩放及无效母线处理';
    rows={
        'Scaled ** u gainK'
        'Zero const 0'
        'Gate sw Scaled ok Zero'
    };
    links='Gate';
case 'SVPWM'
    inputs=''; outputs='';
    info='逆 Clarke → 极值中点注入 → 对称调制   |   输出范围 0 … 1';
    rows={
        'Phases PhaseVoltages alpha_V beta_V'
        'Envelope CenterSpan Phases Phases/2 Phases/3'
        'Limits DutyBounds alpha_V beta_V bus_V enable minDuty'
        'Modulator PWMScale Envelope/2 bus_V minDuty Limits'
        'PhaseA MakeDuty Phases Envelope Modulator Limits'
        'PhaseB MakeDuty Phases/2 Envelope Modulator Limits'
        'PhaseC MakeDuty Phases/3 Envelope Modulator Limits'
        'ValidFlag real Limits'
    };
    links='PhaseA PhaseB PhaseC Modulator/2 ValidFlag';
case 'PhaseVoltages'
    inputs='alpha beta'; outputs='va vb vc';
    info='逆 Clarke   |   Va = α';
    rows={
        'Half gain -0.5 alpha'
        'Root gain sqrt(3)/2 beta'
        'B ++ Half Root'
        'C +- Half Root'
    };
    links='alpha B C';
case 'CenterSpan'
    inputs='a b c'; outputs='center span';
    info='中心对称调制的公共偏移与线电压跨度';
    rows={
        'Upper max a b c'
        'Lower min a b c'
        'Sum ++ Upper Lower'
        'Mean gain 0.5 Sum'
        'Difference +- Upper Lower'
    };
    links='Mean Difference';
case 'DutyBounds'
    inputs='alpha beta bus enable duty'; outputs='ok';
    info='输入有效性   |   0 ≤ minDuty < 0.5';
    rows={
        'On bool enable'
        'Zero const 0'
        'Half const 0.5'
        'MaxFloat const realmax'
        'A abs alpha'
        'B abs beta'
        'Fa <= A MaxFloat'
        'Fb <= B MaxFloat'
        'BusOK <= bus MaxFloat'
        'Powered > bus Zero'
        'Nonnegative >= duty Zero'
        'Smaller < duty Half'
        'Armed AND On Fa Fb BusOK Powered Nonnegative Smaller'
    };
    links='Armed';
case 'PWMScale'
    inputs='span bus duty ok'; outputs='gainK clipped';
    info='将三相电压范围限制到可用占空比区间';
    rows={
        'Zero const 0'
        'One const 1'
        'Guard gain 2 duty'
        'Available +- One Guard'
        'Allowed ** bus Available'
        'Large > span Allowed'
        'Limit AND Large ok'
        'SafeSpan sw span Limit One'
        'Scale */ Allowed SafeSpan'
        'Factor sw Scale Limit One'
        'SafeBus sw bus ok One'
        'Normalize */ Factor SafeBus'
        'Clip real Limit'
    };
    links='Normalize Clip';
case 'MakeDuty'
    inputs='phase center factor ok'; outputs='duty';
    info='d = 0.5 + (Vphase − Vcenter) × K';
    rows={
        'Half const 0.5'
        'Zero const 0'
        'Relative +- phase center'
        'Scaled ** Relative factor'
        'Modulated ++ Half Scaled'
        'Gate sw Modulated ok Zero'
    };
    links='Gate';
case 'MotorManager'
    inputs=''; outputs='';
    info='启动握手与保护   |   双击 Sequence 查看 Stateflow 状态与转移条件';
    rows={
        'Requested bool request'
        'Resetting bool reset'
        'ClearInput bool Resetting'
        'Clear NOT ClearInput'
        'Go AND Requested Clear'
        'Start real Go'
        'OffInput bool Requested'
        'Off NOT OffInput'
        'Acknowledge AND Off Resetting'
        'Ack real Acknowledge'
        'Previous z 0 Sequence'
        'Safety Interlocks Previous Go pwmReady alignDone runReady fault timeoutTicks Ack'
        'Sequence chart Start pwmReady alignNeeded alignDone runReady Safety Ack'
        'Outputs Permissions Sequence'
    };
    links='Sequence Outputs Outputs/2 Outputs/3 Outputs/4 Safety/2';
case 'Permissions'
    inputs='mode'; outputs='pwm align current speed';
    info='根据状态分配 PWM、对齐、电流环与速度环控制权限';
    rows={
        'Idle const 0'
        'Align const 2'
        'Armed const 3'
        'Run const 4'
        'Active > mode Idle'
        'OK <= mode Run'
        'PWM AND Active OK'
        'Aligning == mode Align'
        'Current >= mode Armed'
        'Closed AND Current OK'
        'Running == mode Run'
        'P real PWM'
        'A real Aligning'
        'I real Closed'
        'S real Running'
    };
    links='P A I S';
case 'Interlocks'
    inputs='prior go pwm aligned run external ticks ack'; outputs='fault expired';
    info='反馈丢失与等待超时分开判定   |   进入故障后停机复位';
    rows={
        'Faulted bool external'
        'Lost FeedbackLoss prior pwm run'
        'Timer Watchdog prior pwm aligned run ticks'
        'Abort OR Lost Timer'
        'Trip AND go Abort'
        'Shutdown OR Faulted Trip'
        'Output real Shutdown'
        'NoFaultInput bool Faulted'
        'NoFault NOT NoFaultInput'
        'Timeout AND Timer go NoFault'
        'Last z 0 Hold'
        'Remember OR Timeout Last'
        'NotAckInput bool ack'
        'NotAck NOT NotAckInput'
        'Keep OR NotAck Faulted'
        'Hold AND Remember Keep'
        'Flag real Hold'
    };
    links='Output Flag';
case 'FeedbackLoss'
    inputs='mode pwm ready'; outputs='abort';
    info='进入对齐后检查 PWM 反馈，进入运行后检查运行许可';
    rows={
        'Two const 2'
        'Four const 4'
        'Watching >= mode Two'
        'Running == mode Four'
        'NoPWMInput bool pwm'
        'NoPWM NOT NoPWMInput'
        'NoRunInput bool ready'
        'NoRun NOT NoRunInput'
        'Dropped AND Watching NoPWM'
        'Blocked AND Running NoRun'
        'Lost OR Dropped Blocked'
    };
    links='Lost';
case 'Watchdog'
    inputs='previous pwm aligned run ticks'; outputs='timeout';
    info='仅在等待对应反馈期间累加   |   反馈先到则清除计时';
    rows={
        'One const 1'
        'Two const 2'
        'Three const 3'
        'Zero const 0'
        'WaitPWM == previous One'
        'WaitAlign == previous Two'
        'WaitRun == previous Three'
        'NoPWMInput bool pwm'
        'NoPWM NOT NoPWMInput'
        'NoAlignInput bool aligned'
        'NoAlign NOT NoAlignInput'
        'NoRunInput bool run'
        'NoRun NOT NoRunInput'
        'A AND WaitPWM NoPWM'
        'B AND WaitAlign NoAlign'
        'C AND WaitRun NoRun'
        'Pending OR A B C'
        'PreviousCount z 0 Count'
        'Next ++ PreviousCount One'
        'Count sw Next Pending Zero'
        'Limit max One ticks'
        'Expired >= Count Limit'
    };
    links='Expired';
case 'RampRate'
    inputs=''; outputs='';
    info='双向斜坡   |   根据目标方向配置每拍增量上、下限';
    rows={
        'On bool enable'
        'ClearInput bool reset'
        'Clear NOT ClearInput'
        'Run AND On Clear'
        'Zero const 0'
        'TimeOK > Ts_s Zero'
        'MinRate min accel decel'
        'RatesOK >= MinRate Zero'
        'OK AND Run TimeOK RatesOK'
        'Positive >= ref Zero'
        'Up sw accel Positive decel'
        'Down sw decel Positive accel'
        'Shape SlewStep ref Up Down Ts_s initial OK'
        'NotYet ~= Shape ref'
        'Moving AND Run NotYet'
        'Flag real Moving'
    };
    links='Shape Flag';
case 'SlewStep'
    inputs='request up down Ts initial active'; outputs='actual';
    info='每拍更新一次   |   失能、复位时回到初值';
    rows={
        'One const 1'
        'Started z 0 One'
        'Memory z 0 Output'
        'Last sw Memory Started initial'
        'Delta +- request Last'
        'MaxStep ** up Ts'
        'Decel ** down Ts'
        'MinStep gain -1 Decel'
        'Upper min Delta MaxStep'
        'Limit max Upper MinStep'
        'Next ++ Last Limit'
        'Output sw Next active initial'
    };
    links='Output';
case 'Delta'
    inputs='angle period enable reset'; outputs='step valid hadSample';
    info='最短跨圈增量，半圈歧义置无效   |   首拍仅建立基准';
    rows={
        'CircularDiff function angle period enable reset'
    };
    links='CircularDiff CircularDiff/2 CircularDiff/3';
case 'PositionSum'
    inputs=''; outputs='';
    info='跨圈增量 → 离散位置累计   |   禁用或复位时清零';
    rows={
        'Increment Delta angle period enable reset'
        'Unused sink Increment/3'
        'Prev z 0 Total'
        'Add ++ Prev Increment'
        'Zero const 0'
        'ValidPeriod > period Zero'
        'On bool enable'
        'KeepInput bool reset'
        'Keep NOT KeepInput'
        'Active AND On Keep ValidPeriod'
        'Total sw Add Active Zero'
    };
    links='Total Increment Increment/2';
case 'AngleSpeed'
    inputs=''; outputs='';
    info='校正跨圈增量 → 角速度 → 一阶滤波 → 零速带';
    rows={
        'Increment Delta angle period enable reset'
        'Unused sink Increment/3'
        'Options SpeedValid enable reset period Ts_s alpha Increment/2'
        'Estimator Velocity Increment period Ts_s alpha Options Options/2'
        'Zero const 0'
        'Magnitude abs Estimator'
        'Slow < Magnitude dead_radps'
        'Deadband sw Zero Slow Estimator'
        'Flag real Options'
    };
    links='Deadband Increment Flag';
case 'SpeedValid'
    inputs='en rst period Ts alpha ready'; outputs='valid continueFilter';
    info='检查采样周期、滤波权重及首拍有效性';
    rows={
        'Zero const 0'
        'One const 1'
        'On bool en'
        'ClearInput bool rst'
        'Clear NOT ClearInput'
        'Minimum min period Ts'
        'Positive > Minimum Zero'
        'Keep AND On Clear Positive'
        'Lower >= alpha Zero'
        'Upper <= alpha One'
        'Data bool ready'
        'Update AND Keep Lower Upper Data'
    };
    links='Update Keep';
case 'Velocity'
    inputs='increment period Ts alpha update retain'; outputs='speed';
    info='ω = Δθ × 2π / (周期 × Ts)   |   无效拍保持前值';
    rows={
        'Zero const 0'
        'One const 1'
        'TimeBase ** period Ts'
        'Denominator sw TimeBase update One'
        'Rad gain 2*pi increment'
        'Raw */ Rad Denominator'
        'Prev z 0 Output'
        'Residual +- Raw Prev'
        'Filtered ** alpha Residual'
        'Next ++ Prev Filtered'
        'IfValid sw Next update Prev'
        'Output sw IfValid retain Zero'
    };
    links='Output';
case 'PhaseCurrent'
    inputs=''; outputs='';
    info='三相输入 → 极性及低通滤波 → 可选公共分量扣除';
    rows={
        'PhaseA FilterPhase ia_A polarity alpha reset'
        'PhaseB FilterPhase ib_A polarity alpha reset'
        'PhaseC FilterPhase ic_A polarity alpha reset'
        'Sum +++ PhaseA PhaseB PhaseC'
        'Mean gain 1/3 Sum'
        'Zero const 0'
        'Offset sw Mean balance Zero'
        'Ia +- PhaseA Offset'
        'Ib +- PhaseB Offset'
        'Ic +- PhaseC Offset'
    };
    links='Ia Ib Ic Mean';
case 'FilterPhase'
    inputs='current polarity alpha reset'; outputs='filtered';
    info='带首拍初始化的离散一阶滤波   |   y = yPrev + α × (x − yPrev)';
    rows={
        'Zero const 0'
        'One const 1'
        'Init z 0 One'
        'Ready bool Init'
        'HoldInput bool reset'
        'Hold NOT HoldInput'
        'UseHistory AND Ready Hold'
        'Input ** current polarity'
        'Previous z 0 Next'
        'Last sw Previous UseHistory Input'
        'Error +- Input Last'
        'Low max Zero alpha'
        'Weight min One Low'
        'Step ** Error Weight'
        'Next ++ Last Step'
    };
    links='Next';
case 'QualifiedSelect'
    inputs=''; outputs='';
    info='测试注入须持续获许可，撤销申请或复位立即回到正常信号';
    rows={
        'Ask bool request'
        'Allowed bool permit'
        'KeepInput bool reset'
        'Keep NOT KeepInput'
        'Sample AND Ask Allowed Keep'
        'Counter CountTo Sample delayTicks'
        'Unused sink Counter/2'
        'Gate sw testValue Counter normal'
        'Flag real Counter'
    };
    links='Gate Flag';
case 'CountTo'
    inputs='condition ticks'; outputs='done count';
    info='连续计数，达到阈值后饱和';
    rows={
        'Zero const 0'
        'One const 1'
        'Ticks ceil ticks'
        'Limit max One Ticks'
        'Previous z 0 Current'
        'Step ++ Previous One'
        'Clamp min Step Limit'
        'Current sw Clamp condition Zero'
        'Ready >= Current Limit'
    };
    links='Ready Current';
case 'TargetReached'
    inputs=''; outputs='';
    info='位置和速度同时达标   |   确认窗口与可选锁存';
    rows={
        'Position abs error_rad'
        'Speed abs speed_radps'
        'Near <= Position tol_rad'
        'Slow <= Speed max_radps'
        'Armed bool enable'
        'NotResetInput bool reset'
        'NotReset NOT NotResetInput'
        'Run AND Armed NotReset'
        'Valid AND Near Slow Run'
        'Hold Arrival Valid Run latch ticks'
    };
    links='Hold Hold/2';
case 'Arrival'
    inputs='condition run latch cycles'; outputs='reached count';
    info='锁存状态下保持已确认拍数，解除使能时清除';
    rows={
        'Zero const 0'
        'One const 1'
        'Ticks ceil cycles'
        'Limit max One Ticks'
        'Previous z 0 Current'
        'Latched z 0 Reached'
        'Latch bool latch'
        'Keep AND Latched Latch run'
        'Step ++ Previous One'
        'Clamp min Step Limit'
        'Count sw Clamp condition Zero'
        'Current sw Previous Keep Count'
        'Done >= Current Limit'
        'Reached OR Done Keep'
        'Status real Reached'
    };
    links='Status Current';
case 'FaultDebounce'
    inputs=''; outputs='';
    info='确认和恢复采用独立的连续计数   |   异常优先';
    rows={
        'Trip bool trip'
        'Clear bool clearOk'
        'CleanInput bool Trip'
        'Clean NOT CleanInput'
        'Recover AND Clear Clean'
        'Timing Debounce Trip Recover onTicks offTicks enable reset'
    };
    links='Timing Timing/2 Timing/3';
case 'Debounce'
    inputs='bad good onTicks offTicks enable reset'; outputs='fault highCount lowCount';
    info='异常累计，故障锁存，连续恢复   |   禁用或复位时清零';
    rows={
        'On bool enable'
        'KeepInput bool reset'
        'Keep NOT KeepInput'
        'Run AND On Keep'
        'WasFault z 0 NextFault'
        'NormalInput bool WasFault'
        'Normal NOT NormalInput'
        'Confirm AND bad Run Normal'
        'Recover AND good Run WasFault'
        'High CountTo Confirm onTicks'
        'Low CountTo Recover offTicks'
        'StayInput bool Low'
        'Stay NOT StayInput'
        'Holding AND WasFault Stay Run'
        'NextFault OR High Holding'
        'Zero const 0'
        'LastCount z 0 HoldCount'
        'HoldCount sw LastCount Holding High/2'
        'Status real NextFault'
        'Recovery sw Low/2 Holding Zero'
    };
    links='Status HoldCount Recovery';
case 'Peak'
    inputs='a b c'; outputs='peak_A valid';
    info='计算三相绝对值最大值及信号有效性';
    rows={
        'A abs a'
        'B abs b'
        'C abs c'
        'Full const realmax'
        'ValidA <= A Full'
        'ValidB <= B Full'
        'ValidC <= C Full'
        'Peak max A B C'
        'OK AND ValidA ValidB ValidC'
    };
    links='Peak OK';
case 'OverCurrent'
    inputs=''; outputs='';
    info='软件过流判据   |   上下阈值滞回及连续计数';
    rows={
        'Current Peak ia_A ib_A ic_A'
        'Zero const 0'
        'Hysteresis > limit_A recover_A'
        'Positive >= recover_A Zero'
        'Config AND Hysteresis Positive Current/2'
        'InvalidInput bool Config'
        'Invalid NOT InvalidInput'
        'High >= Current limit_A'
        'Low <= Current recover_A'
        'Fault OR High Invalid'
        'Normal AND Low Config'
        'Window Debounce Fault Normal onTicks offTicks enable reset'
        'CountA sink Window/2'
        'CountB sink Window/3'
        'Status real Config'
    };
    links='Window Current Status';
case 'PositionJump'
    inputs=''; outputs='';
    info='跨圈跳变检测   |   首拍置基准，半圈方向不明确';
    rows={
        'Step Delta angle period enable reset'
        'Reject JumpCheck Step Step/2 Step/3 angle period maxDelta'
        'Window Debounce Reject Reject/2 onTicks offTicks enable reset'
        'CountA sink Window/2'
        'CountB sink Window/3'
    };
    links='Window Step Step/2';
case 'JumpCheck'
    inputs='delta valid armed angle period cap'; outputs='bad good';
    info='校验单拍角增量及半圈歧义';
    rows={
        'Zero const 0'
        'Full const realmax'
        'Half gain 0.5 period'
        'Negative < cap Zero'
        'TooBig >= cap Half'
        'NoPeriod <= period Zero'
        'Reading abs angle'
        'Finite <= Reading Full'
        'InvalidInput bool Finite'
        'Invalid NOT InvalidInput'
        'Setup OR Negative TooBig NoPeriod Invalid'
        'Sample bool valid'
        'Previous bool armed'
        'NoStepInput bool Sample'
        'NoStep NOT NoStepInput'
        'Magnitude abs delta'
        'Excess > Magnitude cap'
        'Bad OR NoStep Excess'
        'Outlier AND Previous Bad'
        'Reject OR Outlier Setup'
        'NormalInput bool Reject'
        'Normal NOT NormalInput'
        'Healthy AND Sample Normal'
    };
    links='Reject Healthy';
case 'ShortSuspect'
    inputs=''; outputs='';
    info='固定窗口内累计严重过流次数   |   仅用于软件提示';
    rows={
        'Current Peak ia_A ib_A ic_A'
        'Zero const 0'
        'One const 1'
        'Threshold > threshold_A Zero'
        'Lower >= hits One'
        'Upper <= hits windowTicks'
        'OK AND Threshold Lower Upper Current/2'
        'High >= Current threshold_A'
        'InvalidInput bool OK'
        'Invalid NOT InvalidInput'
        'Trip OR Invalid High'
        'Window HitWindow Trip Invalid hits windowTicks enable reset'
        'Status real OK'
    };
    links='Window Window/2 Current Status';
case 'HitWindow'
    inputs='trip invalid hits width enable reset'; outputs='suspect count';
    info='非重叠窗口   |   触发后保持，复位时须无越限';
    rows={
        'One const 1'
        'Zero const 0'
        'Active bool enable'
        'Reset bool reset'
        'HealthyInput bool trip'
        'Healthy NOT HealthyInput'
        'Clear AND Reset Healthy'
        'KeepInput bool Clear'
        'Keep NOT KeepInput'
        'Latched z 0 Fault'
        'FollowingInput bool Latched'
        'Following NOT FollowingInput'
        'Advance AND Active Following Keep'
        'PrevN z 0 Total'
        'PrevAge z 0 Clock'
        'Length ceil width'
        'Start >= PrevAge Length'
        'Base sw Zero Start PrevN'
        'Age sw Zero Start PrevAge'
        'Hit real trip'
        'Added ++ Base Hit'
        'Increment ++ Age One'
        'Held sw Added Advance PrevN'
        'Continue AND Keep Active'
        'Total sw Held Continue Zero'
        'Clock sw Increment Advance Zero'
        'Need ceil hits'
        'Reached >= Total Need'
        'Exceeded OR Reached invalid'
        'Confirm AND Exceeded Advance'
        'Hold AND Keep Latched'
        'Fault OR Confirm Hold'
        'Flag real Fault'
    };
    links='Flag Total';
otherwise
    error('Unknown subsystem %s',key);
end
end
