function R=compare_v2_with_v1(selection)
% In-memory test model. Every output comes from a linked Simulink block.
C=v2_catalog; lib='FOC_Graphical'; mdl='FOC_V2_Comparison';
folder=fullfile(fileparts(pwd),'Function_V1','kernels');
assert(isfolder(folder),'The optional comparison uses the sibling V1 kernels folder.');
savePath=path;pathGuard=onCleanup(@() path(savePath));addpath(folder,'-begin');
N=96;
if nargin>0, C=C(ismember({C.name},selection));end
assert(~bdIsLoaded(mdl),'Close FOC_V2_Comparison before testing.');
load_system(lib); new_system(mdl);
clean=onCleanup(@() close_system(mdl,0));
set_param(mdl,'Solver','FixedStepDiscrete','FixedStep','0.001','StopTime','0.095','ReturnWorkspaceOutputs','on','SaveTime','on','SignalLogging','off');
for k=1:numel(C)
    C(k).samples=stimuli(C(k),N);q=C(k); p=[mdl '/' q.name]; y=25+(k-1)*540;
    add_block([lib '/' q.name],p,'Position',[420 y 610 y+440]);
    assert(strcmp(get_param(p,'LinkStatus'),'resolved'),q.name);
    for n=1:numel(q.ins)
        src=[q.name '_x' num2str(n)]; yy=y+28*(n-1);
        mat=[(0:N-1)'/1000 q.samples(:,n)];
        add_block('simulink/Sources/From Workspace',[mdl '/' src],'VariableName',mat2str(mat,17),'SampleTime','0.001','Interpolate','off','OutputAfterFinalValue','Holding final value','Position',[30 yy 220 yy+18]);
        add_line(mdl,[src '/1'],[q.name '/' num2str(n)]);
    end
    for n=1:numel(q.outs)
        tag=[q.name '_y' num2str(n)]; yy=y+32*(n-1);
        add_block('simulink/Sinks/To Workspace',[mdl '/' tag],'VariableName',tag,'SaveFormat','Array','Position',[790 yy 990 yy+20]);
        add_line(mdl,[q.name '/' num2str(n)],[tag '/1']);
    end
end
out=sim(Simulink.SimulationInput(mdl));
R=struct([]);
for k=1:numel(C)
    q=C(k); M=numel(q.outs);
    clear(q.name);
    assert(strcmpi(which(q.name),fullfile(folder,[q.name '.m'])));
    y=cell(1,M); gold=zeros(N,M); actual=gold;
    for i=1:N
        u=num2cell(q.samples(i,:));
        [y{:}]=feval(q.name,u{:}); gold(i,:)=cell2mat(y);
    end
    for j=1:M
        a=out.get([q.name '_y' num2str(j)]);actual(:,j)=a(:);
    end
    errors=abs(actual-gold); [peak,idx]=max(errors(:));[i,j]=ind2sub(size(errors),idx);
    bad=nnz(~isfinite(errors) | errors>1e-8);
    R(k).Block=q.name; R(k).Values=N*M;R(k).Mismatches=bad;R(k).MaxAbsError=peak;
    if bad
        fprintf('DIFF %s.%s at %d: %.12g vs %.12g (%d mismatches)\n',q.name,q.outs{j},i,actual(i,j),gold(i,j),bad);
    end
end
if nargin==0, writetable(struct2table(R),'comparison.csv');end
fprintf('V1 comparison: %d values, %d mismatches\n',sum([R.Values]),sum([R.Mismatches]));
assert(~any([R.Mismatches]));
end
function v=stimuli(q,N)
i=(0:N-1)'; v=repmat(q.samples,N/8,1);
theta=i*.37; x=sin(theta); y=cos(theta);
switch q.name
case 'MotorManager'
    v=ones(N,8); v(:,[3,6,7])=0; v(:,8)=3;
    v(6,2)=0; v(10,[1,7])=[0 1];v(11:16,2)=0;
    v(17,[1,7])=[0 1];v(18:25,3)=1;v(18:25,4)=0;
    v(26,[1,7])=[0 1];v(27:34,5)=0;
    v(35,[1,7])=[0 1];v(36:40,3)=1;
    v(41,5)=0;v(42:44,6)=1;v(45,[1,7])=[0 1];
    v(52,1)=0;v(57,7)=1;v(64,6)=1;v(70,[1,7])=[0 1];
case 'RampRate'
    v(:,1)=4*x;v(:,7)=.2;
case 'CurrentLADRC'
    v(:,1:6)=[x y 0.5*x -0.25*y 2*x 1.2*y];v(:,14)=mod(i,25)~=20;v(:,15)=i==61;
case 'SpeedLADRC'
    v(:,1:3)=[20*x 5*y x];v(:,9)=mod(i,21)~=16;v(:,10)=i==31;
case 'PositionPD'
    v(:,1:2)=[3*x y];
case {'Park','InversePark','Clarke'}
    v(:,1:3)=[3*x 4*y theta];
case 'SVPWM'
    v(:,1:2)=[10*x 10*y];v(:,3)=6+8*abs(x);v(:,4)=i>1;
case 'VoltageLimit'
    v(:,1:3)=[6*x 7*y 5+10*abs(y)];
case 'PhaseCurrent'
    v(:,1:3)=[x y -x-y+0.05];
case {'AngleSpeed','PositionSum','PositionJump'}
    v(:,1)=mod(round(23*sin(i/5)),v(:,2));
case {'OverCurrent','ShortSuspect'}
    v(:,1:3)=[11*x 4*y -3*x];
end
end
