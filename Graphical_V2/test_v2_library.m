function R=test_v2_library(selection)
% In-memory test model. Every output comes from a linked Simulink block.
C=v2_catalog; lib='FOC_Graphical'; mdl='FOC_V2_Validation';
if nargin>0, C=C(ismember({C.name},selection));end
assert(~bdIsLoaded(mdl),'Close FOC_V2_Validation before testing.');
load_system(lib); new_system(mdl);
clean=onCleanup(@() close_system(mdl,0));
set_param(mdl,'Solver','FixedStepDiscrete','FixedStep','0.001','StopTime','0.007','ReturnWorkspaceOutputs','on','SaveTime','on','SignalLogging','off');
for k=1:numel(C)
    q=C(k); p=[mdl '/' q.name]; y=25+(k-1)*540;
    add_block([lib '/' q.name],p,'Position',[420 y 610 y+440]);
    assert(strcmp(get_param(p,'LinkStatus'),'resolved'),q.name);
    for n=1:numel(q.ins)
        src=[q.name '_x' num2str(n)]; yy=y+28*(n-1);
        mat=[(0:7)'/1000 q.samples(:,n)];
        add_block('simulink/Sources/From Workspace',[mdl '/' src],'VariableName',mat2str(mat,17),'SampleTime','0.001','Interpolate','off','OutputAfterFinalValue','Holding final value','Position',[30 yy 220 yy+18]);
        add_line(mdl,[src '/1'],[q.name '/' num2str(n)]);
    end
    for n=1:numel(q.outs)
        tag=[q.name '_y' num2str(n)]; yy=y+32*(n-1);
        add_block('simulink/Sinks/To Workspace',[mdl '/' tag],'VariableName',tag,'SaveFormat','Array','Position',[790 yy 990 yy+20]);
        add_line(mdl,[q.name '/' num2str(n)],[tag '/1']);
    end
end
s=Simulink.SimulationInput(mdl); out=sim(s);
assert(numel(out.tout)==8);
R=struct([]);
for k=1:numel(C)
    q=C(k); count=0; err=0;
    for n=1:numel(q.outs)
        tag=[q.name '_y' num2str(n)]; a=out.get(tag); a=a(:);
        assert(numel(a)==8 && all(isfinite(a)),tag);
        if isfield(q.expected,q.outs{n})
            b=q.expected.(q.outs{n}); d=max(abs(a-b(:))); err=max(err,d);
            assert(d<1e-8,'%s / %s: actual %s expected %s',q.name,q.outs{n},mat2str(a'),mat2str(b));
            count=count+numel(b);
        end
    end
    assert(count>0);
    R(k).Block=q.name; R(k).Samples=8; R(k).CheckedValues=count; R(k).MaxAbsError=err; R(k).Status='PASS';
    fprintf('PASS %-24s %3d checks, max error %.3g\n',q.name,count,err);
end
writetable(struct2table(R),'block_results.csv');
end
