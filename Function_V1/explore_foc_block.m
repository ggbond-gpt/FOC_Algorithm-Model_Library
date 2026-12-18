function [out,T]=explore_foc_block(name)
% Eight-sample, in-memory linked example. Inspect outputs in SDI or table T.
% Example: [out,T]=explore_foc_block('PositionSum')
if nargin<1, name='RampRate'; end
C=foc_catalog; k=find(strcmpi({C.name},char(name)),1);
assert(~isempty(k),'Available blocks: %s',strjoin({C.name},', '));
q=C(k); name=q.name; mdl=['Explore_' name];
assert(~bdIsLoaded(mdl),'Close %s first. It will not be overwritten.',mdl);
load_system('FOC_Algorithms'); new_system(mdl);
set_param(mdl,'Solver','FixedStepDiscrete','FixedStep','0.001','StopTime','0.007','ReturnWorkspaceOutputs','on','SignalLogging','on','SignalLoggingName','logsout');
h=max(numel(q.ins),numel(q.outs))*46;
p=[mdl '/' name];
add_block(['FOC_Algorithms/' name],p,'Position',[470 125 700 125+h],'ShowPortLabels','FromPortIcon','AttributesFormatString','');
ph=get_param(p,'PortHandles');
a=Simulink.Annotation(mdl,[name '    /    ' q.title]); a.Position=[40 24]; a.FontSize=15;
a=Simulink.Annotation(mdl,q.notes); a.Position=[40 68]; a.FontSize=10;
t=(0:7)'/1000;
for j=1:numel(q.ins)
    pos=get_param(ph.Inport(j),'Position'); y=pos(2);
    tag=['in_' q.ins{j}]; mat=[t q.samples(:,j)];
    add_block('simulink/Sources/From Workspace',[mdl '/' tag],'VariableName',mat2str(mat,17),'SampleTime','0.001','Interpolate','off','OutputAfterFinalValue','Holding final value','Position',[40 y-12 240 y+12],'ShowName','off');
    ln=add_line(mdl,[tag '/1'],[name '/' num2str(j)]); set_param(ln,'Name',q.ins{j});
    z=get_param([mdl '/' tag],'PortHandles'); set_param(z.Outport(1),'DataLogging','on');
end
for j=1:numel(q.outs)
    pos=get_param(ph.Outport(j),'Position'); y=pos(2);
    tag=['out_' q.outs{j}];
    add_block('simulink/Sinks/Terminator',[mdl '/' tag],'Position',[990 y-8 1006 y+8],'ShowName','off');
    ln=add_line(mdl,[name '/' num2str(j)],[tag '/1']); set_param(ln,'Name',q.outs{j});
    set_param(ph.Outport(j),'DataLogging','on');
end
if usejava('desktop'), open_system(mdl); end
out=sim(Simulink.SimulationInput(mdl));
tags=[q.ins q.outs]; T=table(t,'VariableNames',{'time_s'});
for j=1:numel(tags)
    el=out.logsout.getElement(tags{j}); T.(tags{j})=el.Values.Data(:);
end
disp(T);
if ~usejava('desktop'), close_system(mdl,0); end
end
