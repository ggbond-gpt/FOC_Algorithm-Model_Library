function build_v2_demo
% Example with a fixed rotor angle and a discrete RL winding.
m='FOC_Graphical_Demo'; lib='FOC_Graphical';
assert(~bdIsLoaded(m),'Close the demo before rebuilding.');
load_system(lib); new_system(m);
clean=onCleanup(@() close_system(m,0));
set_param(m,'Solver','FixedStepDiscrete','FixedStep','0.0001','StopTime','0.08','ReturnWorkspaceOutputs','on','SignalLogging','on','SignalLoggingName','logsout','Location',[50 60 1530 970]);
note(40,18,'FOC   /   IQ TRACKING                                      R2022a    •    Ts = 100 us    |    Vdc = 4 V    |    fixed rotor',16);
note(40,60,'01   Reference shaping',12);
note(540,60,'02   Current control',12);
note(955,60,'03   Vector limit',12);
note(1430,60,'04   Inverse Park + modulation',12);
note(40,95,'Run, then inspect IqRef_A, IqRefAc_A and Iq_A together in Simulation Data Inspector. Compare UqRaw_V and UqLin_V during reversal.',10);
ws=get_param(m,'ModelWorkspace');
assignin(ws,'Iq_steps',[0 0;0.005 4;0.035 -3;0.065 0;0.08 0]);
C=v2_catalog;
add_block('simulink/Sources/From Workspace',[m '/Iq command'],'ShowName','off','VariableName','Iq_steps','Interpolate','off','SampleTime','0.0001','OutputAfterFinalValue','Holding final value','Position',[35 148 125 172]);
part('RampRate',[240 145 375 355]);
part('CurrentLADRC',[658 145 820 595]);
part('VoltageLimit',[1050 155 1190 365]);
part('InversePark',[1440 155 1580 260]);
part('SVPWM',[1790 155 1930 330]);
wire('Iq command',1,'RampRate',1);
params('RampRate',[NaN 1 0 5000 5000 .0001 0]);
params('CurrentLADRC',[0 NaN 0 NaN 0 NaN 1400 2500 1000 1400 2500 1000 .0001 1 0]);
params('VoltageLimit',[NaN NaN 4 .90 3]);
params('InversePark',[NaN NaN 0]);
params('SVPWM',[NaN NaN 4 1 .05]);
wire('RampRate',1,'CurrentLADRC',2);
wire('CurrentLADRC',1,'VoltageLimit',1);
wire('CurrentLADRC',2,'VoltageLimit',2);
wire('VoltageLimit',1,'InversePark',1);
wire('VoltageLimit',2,'InversePark',2);
wire('InversePark',1,'SVPWM',1);
wire('InversePark',2,'SVPWM',2);
sink('RampRate',2); for j=3:7, sink('CurrentLADRC',j); end
for j=3:6, sink('VoltageLimit',j); end
for j=1:5, sink('SVPWM',j); end
note(920,500,'05   Previous command and winding response',13);
note(920,537,'The RL winding uses UqLin, before PWM.   R = 0.4 ohm    L = 1 mH',10);
add_block('simulink/Discrete/Unit Delay',[m '/Last voltage'],'SampleTime','0.0001','InitialCondition','0','Position',[975 620 1055 664]);
add_block('simulink/Discrete/Discrete Transfer Fcn',[m '/RL winding'],'Numerator','[0.1]','Denominator','[1 -0.96]','SampleTime','0.0001','Position',[975 730 1110 790]);
add_block('simulink/Signal Routing/Goto',[m '/Store Uq'],'GotoTag','UqPrev','Position',[1260 625 1370 659]);
add_block('simulink/Signal Routing/Goto',[m '/Store Iq'],'GotoTag','IqMeasured','Position',[1260 743 1370 777]);
for name={'IqMeasured','UqPrev'}
    idx=4+2*strcmp(name{1},'UqPrev');
    [x,y]=port('CurrentLADRC',idx,1);
    add_block('simulink/Signal Routing/From',[m '/' name{1}],'GotoTag',name{1},'Position',[x-180 y-11 x-72 y+11],'ShowName','off');
    wire(name{1},1,'CurrentLADRC',idx);
end
add_block('simulink/Signal Routing/Goto',[m '/Command fanout'],'GotoTag','LimitedVoltage','Position',[1260 416 1400 444]);
wire('VoltageLimit',2,'Command fanout',1);
for j=1:2
    target={'Last voltage','RL winding'}; tag=['Applied ' num2str(j)];
    [x,y]=port(target{j},1,1);
    add_block('simulink/Signal Routing/From',[m '/' tag],'GotoTag','LimitedVoltage','Position',[x-175 y-13 x-42 y+13],'ShowName','off');
    wire(tag,1,target{j},1);
end
wire('Last voltage',1,'Store Uq',1);
wire('RL winding',1,'Store Iq',1);
record('Iq command',1,'IqRef_A'); record('RampRate',1,'IqRefAc_A');
record('RL winding',1,'Iq_A'); record('CurrentLADRC',2,'UqRaw_V');
record('VoltageLimit',2,'UqLin_V'); record('VoltageLimit',5,'Limited');
record('SVPWM',1,'DutyA'); record('SVPWM',2,'DutyB'); record('SVPWM',3,'DutyC');
note(45,685,'06   Test sequence   /   0 A  >  4 A  >  -3 A  >  0 A',13);
note(45,728,'The command changes at 5, 35 and 65 ms. The example has no inverter switching, mechanical load or back EMF.',10);
note(45,760,'All settings are local. No base-workspace data or external scheduler is required.',10);
set_param(m,'ZoomFactor','65');
save_system(m,fullfile(pwd,[m '.slx']));
    function part(n,pos)
        add_block([lib '/' n],[m '/' n],'Position',pos,'AttributesFormatString','','ShowPortLabels','FromPortIcon');
    end
    function wire(a,i,b,j)
        add_line(m,[a '/' num2str(i)],[b '/' num2str(j)],'autorouting','on');
    end
    function [x,y]=port(n,j,isIn)
        h=get_param([m '/' n],'PortHandles');
        if isIn, z=h.Inport(j); else, z=h.Outport(j); end
        xy=get_param(z,'Position'); x=xy(1); y=xy(2);
    end
    function params(n,vals)
        for ii=1:numel(vals)
            if isnan(vals(ii)), continue; end
            [xx,yy]=port(n,ii,1); src=[n '_p' num2str(ii)];
            add_block('simulink/Sources/Constant',[m '/' src],'Value',num2str(vals(ii),12),'Position',[xx-156 yy-10 xx-102 yy+10],'ShowName','off','SampleTime','0.0001');
            ln=add_line(m,[src '/1'],[n '/' num2str(ii)]);
            spec=C(strcmp({C.name},n)); set_param(ln,'Name',spec.ins{ii});
        end
    end
    function sink(n,ii)
        [xx,yy]=port(n,ii,0); dest=[n '_out' num2str(ii)];
        dx=40; if strcmp(n,'SVPWM'), dx=118; end
        add_block('simulink/Sinks/Terminator',[m '/' dest],'Position',[xx+dx yy-6 xx+dx+13 yy+6],'ShowName','off');
        wire(n,ii,dest,1);
    end
    function record(n,j,label)
        h=get_param([m '/' n],'PortHandles'); out=h.Outport(j);
        set_param(get_param(out,'Line'),'Name',label);
        set_param(out,'DataLogging','on');
    end
    function note(x,y,txt,sz)
        an=Simulink.Annotation(m,txt); an.Position=[x y]; an.FontSize=sz;
    end
end
