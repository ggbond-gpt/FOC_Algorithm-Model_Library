function v2_manager(path)
% Six-mode supervisory chart. Explicit transitions, plus a parent for drive states.
c=find(sfroot,'-isa','Stateflow.Chart','Path',path);
c.ActionLanguage='MATLAB';
names={'start','pwmOK','align','aligned','ready','trip','ack'};
for i=1:numel(names)
    d=Stateflow.Data(c); d.Name=names{i}; d.Scope='Input'; d.DataType='double';d.Port=i;
end
d=Stateflow.Data(c); d.Name='mode'; d.Scope='Output'; d.DataType='double';d.Port=1;
idle=make(c,'Idle',[70 238 146 81],0);
drive=make(c,'Drive',[480 150 840 505],-1);
bad=make(c,'Fault',[68 535 150 84],5);
wait=make(drive,'WaitPWM',[528 245 157 85],1);
align=make(drive,'AlignRotor',[1040 245 167 85],2);
permit=make(drive,'WaitRun',[1040 491 167 85],3);
run=make(drive,'Running',[528 491 157 85],4);
j=Stateflow.Junction(c); j.Position.Center=[143 70];j.Position.Radius=7;
initial(c,j);
edge(c,j,9,bad,9,'[trip ~= 0]',[-164 208],1,[-202 240]);
edge(c,j,3,drive,11,'[start ~= 0]',[403 34],2,[555 70]);
edge(c,j,6,idle,0,'',[0 0],3,[]);
edge(c,idle,4,drive,9,'[start ~= 0 && trip == 0]',[240 336],1,[345 359]);
edge(c,idle,6,bad,0,'[trip ~= 0]',[158 421],2,[]);
edge(c,drive,10,idle,2,'[start == 0 && trip == 0]',[240 179],1,[362 212]);
edge(c,drive,8,bad,3,'[trip ~= 0]',[354 556],2,[]);
edge(c,bad,10,idle,9,'[ack ~= 0 && trip == 0]',[16 375],1,[-5 430]);
initial(drive,wait);
edge(drive,wait,3,align,9,'[pwmOK ~= 0 && align ~= 0]',[758 246],1,[]);
edge(drive,wait,6,permit,9,'[pwmOK ~= 0 && align == 0]',[721 413],2,[771 469]);
edge(drive,align,6,permit,0,'[aligned ~= 0]',[1132 395],1,[]);
edge(drive,permit,8,run,4,'[ready ~= 0]',[809 569],1,[]);
end
function s=make(parent,name,pos,id)
s=Stateflow.State(parent);
if id<0, s.LabelString=name; else, s.LabelString=sprintf('%s\nentry: mode = %d;',name,id); end
s.Position=pos;
end
function initial(parent,b)
t=Stateflow.Transition(parent);t.Destination=b;t.DestinationOClock=0;
v=t.DestinationEndpoint;t.SourceEndpoint=v-[0 38];t.MidPoint=v-[0 19];
end
function edge(parent,a,i,b,j,expr,xy,order,mid)
t=Stateflow.Transition(parent);t.Source=a;t.Destination=b;
t.SourceOClock=i;t.DestinationOClock=j;
if ~isempty(mid),t.MidPoint=mid;end
if ~isempty(expr), t.LabelString=expr; pos=t.LabelPosition;pos(1:2)=xy;t.LabelPosition=pos;end
t.ExecutionOrder=order;
end
