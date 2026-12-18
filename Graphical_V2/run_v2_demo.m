function [out,T]=run_v2_demo(showPlot)
% Run the saved demo and validate the logged Simulink signals.
if nargin<1, showPlot=true; end
m='FOC_Graphical_Demo'; load_system(m);
s=Simulink.SimulationInput(m);
out=sim(s);
names={'IqRef_A','IqRefAc_A','Iq_A','UqRaw_V','UqLin_V','Limited','DutyA','DutyB','DutyC'};
data=zeros(801,numel(names)); t=(0:800)'*1e-4;
for i=1:numel(names)
    sig=out.logsout.getElement(names{i});
    w=sig.Values;
    assert(numel(w.Time)==801 && max(abs(w.Time(:)-t))<1e-10 && all(isfinite(w.Data(:))),names{i});
    data(:,i)=w.Data(:);
end
T=array2table([t data],'VariableNames',[{'time_s'},names]);
assert(max(abs(T.Iq_A([301,601,801])-[4;-3;0]))<.01,'Tracking check failed');
assert(any(T.Limited>0) && all(abs(T.UqLin_V)<=.9*4/sqrt(3)+1e-9),'Voltage bound failed');
assert(all(all(data(:,7:9)>=.05-1e-9 & data(:,7:9)<=.95+1e-9)),'PWM bounds failed');
assert(max(abs(diff(T.IqRefAc_A)))<=0.5+1e-10);
assert(max(abs((T.DutyB-T.DutyC)*4/sqrt(3)-T.UqLin_V))<1e-9,'Modulation consistency failed');
fprintf('PASS 9 signals x 801 samples. Iq at 30,60,80 ms: %.6g %.6g %.6g A. Limited samples: %d\n',T.Iq_A(301),T.Iq_A(601),T.Iq_A(801),nnz(T.Limited));
writetable(T,'demo_waveforms.csv');
if showPlot
    figure('Name','FOC | Iq tracking','Color','w','Position',[90 70 1080 780]);
    tiledlayout(3,1,'TileSpacing','compact');
    nexttile; plot(t*1000,data(:,1:3),'LineWidth',1.4); grid on; ylabel('Current (A)'); ylim([-3.6 4.6]); legend('Command','Shaped','Measured'); title('q-axis tracking | fixed rotor, RL winding');
    nexttile; plot(t*1000,data(:,4:5),'LineWidth',1.4); grid on; ylabel('Voltage (V)'); legend('Raw','Limited');
    nexttile; plot(t*1000,data(:,7:9),'LineWidth',1.4); grid on; ylabel('Duty'); xlabel('Time (ms)'); legend('A','B','C');
end
end
