function verify_v2
% Check block hierarchy, interfaces, numerical tests and the q-axis demo.
lib='FOC_Graphical'; C=v2_catalog;
assert(strcmp(pwd,fileparts(mfilename('fullpath'))),'Change folder to Graphical_V2.');
load_system(lib);
assert(strcmpi(get_param(lib,'FileName'),fullfile(pwd,[lib '.slx'])));
charts=find(sfroot,'-isa','Stateflow.EMChart');
paths=string({charts.Path});
paths=paths(startsWith(paths,[lib '/']));
assert(numel(paths)==4 && nnz(endsWith(paths,'/CircularDiff'))==3 && nnz(endsWith(paths,'/Hypot'))==1);
seq=find(sfroot,'-isa','Stateflow.Chart','Path',[lib '/MotorManager/Sequence']);
assert(numel(seq)==1);
states=seq.find('-isa','Stateflow.State');
assert(numel(states)==7 && all(ismember({'Idle','Drive','WaitPWM','AlignRotor','WaitRun','Running','Fault'},{states.Name})));
for k=1:numel(C)
    p=[lib '/' C(k).name];
    inputs=byport(p,'Inport'); outputs=byport(p,'Outport');
    assert(isequal(C(k).ins,inputs) && isequal(C(k).outs,outputs),p);
end
fprintf('PASS 23 interfaces, %d Stateflow states, %d localized MATLAB Function instances.\n',numel(states),numel(paths));
R=test_v2_library;
[~,T]=run_v2_demo(false);
fprintf('PASS %d values, %d demo samples.\n',sum([R.CheckedValues]),height(T));
end
function ports=byport(p,t)
blks=find_system(p,'SearchDepth',1,'LookUnderMasks','all','BlockType',t);
ports=cell(1,numel(blks));
for j=1:numel(blks)
    ports{str2double(get_param(blks{j},'Port'))}=get_param(blks{j},'Name');
end
end
