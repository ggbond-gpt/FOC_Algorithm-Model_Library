function verify_foc
% Validate the saved library and its demo without rebuilding either file.
root=fileparts(mfilename('fullpath'));
assert(strcmp(root,pwd),'Change Current Folder to the FOC library directory first.');
assert(strcmp(which('FOC_Algorithms.slx'),fullfile(root,'FOC_Algorithms.slx')));
assert(strcmp(which('FOC_Iq_Demo.slx'),fullfile(root,'FOC_Iq_Demo.slx')));
load_system('FOC_Algorithms');
C=foc_catalog;
for i=1:numel(C)
    n=C(i).name;
    ch=find(sfroot,'-isa','Stateflow.EMChart','Path',['FOC_Algorithms/' n '/' n]);
    assert(numel(ch)==1,n);
    assert(strcmp(strtrim(ch.Script),strtrim(fileread(fullfile(root,'kernels',[n '.m'])))),['Source mismatch ' n]);
end
R=test_foc_library;
[~,T]=run_foc_demo(false);
fprintf('Verified %d library links, %d expected values and %d demo samples.\n',numel(R),sum([R.CheckedValues]),height(T));
end
