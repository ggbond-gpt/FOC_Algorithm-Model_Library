function build_foc_library
% Rebuild only this library. Run from its folder, with the library closed.
root=fileparts(mfilename('fullpath'));
assert(strcmp(pwd,root),'Run from the library folder.');
lib='FOC_Algorithms';
assert(~bdIsLoaded(lib),'Close FOC_Algorithms before rebuilding.');
C=foc_catalog;
load_system('simulink');
new_system(lib,'Library');
clean=onCleanup(@() close_system(lib,0));
set_param(lib,'Lock','off','EnableLBRepository','on','Location',[40 50 1500 910]);
note(lib,35,22,'FOC  /  ALGORITHM LIBRARY     •     R2022a     |     01   Signal & motion      02   Vector control      03   Regulators      04   Supervision',14);
note(lib,35,56,'Drag a block into a discrete model. Double-click to view its ports and kernel.   |   See README.md for units, assumptions and tests.',10);
colors={'[0.84 0.93 1]','[0.79 0.95 0.89]','[1 0.91 0.75]','[0.91 0.87 1]'};
rows=zeros(1,4);
heads={'01     SIGNAL & MOTION','02     VECTOR CONTROL','03     REGULATORS','04     SUPERVISION'};
for j=1:4, note(lib,45+(j-1)*350,100,heads{j},12); end
for k=1:numel(C)
    q=C(k); j=q.group;
    x=60+(j-1)*350; y=148+rows(j)*113; rows(j)=rows(j)+1;
    p=[lib '/' q.name];
    add_block('built-in/Subsystem',p,'Position',[x y x+235 y+66],'BackgroundColor',colors{j},'ShowName','on');
    set_param(p,'Description',sprintf('%s\n%s\n%s',q.title,q.origin,q.notes),'AttributesFormatString',q.title);
    f=[p '/' q.name];
    ni=numel(q.ins); no=numel(q.outs); h=44*max(ni,no);
    add_block('simulink/User-Defined Functions/MATLAB Function',f,'Position',[350 120 675 120+h]);
    chart=find(sfroot,'-isa','Stateflow.EMChart','Path',f);
    chart.Script=fileread(fullfile(root,'kernels',[q.name '.m']));
    ports=get_param(f,'Ports');
    assert(ports(1)==ni && ports(2)==no,q.name);
    note(p,36,20,[q.name '    /    ' q.title],14);
    note(p,36,58,q.notes,10);
    for n=1:ni
        cy=round(120+h*(n-.5)/ni);
        add_block('built-in/Inport',[p '/' q.ins{n}],'Position',[106 cy-7 136 cy+7],'Port',num2str(n));
        add_line(p,[q.ins{n} '/1'],[q.name '/' num2str(n)],'autorouting','on');
    end
    for n=1:no
        cy=round(120+h*(n-.5)/no);
        add_block('built-in/Outport',[p '/' q.outs{n}],'Position',[880 cy-7 910 cy+7],'Port',num2str(n));
        add_line(p,[q.name '/' num2str(n)],[q.outs{n} '/1'],'autorouting','on');
    end
    set_param(p,'ZoomFactor','90','ShowPortLabels','none');
    set_param(p,'MaskDisplay',sprintf('disp(''%s'')',q.name),'ShowName','off');
    fprintf('Built %s\n',q.name);
end
set_param(lib,'ZoomFactor','85');
save_system(lib,fullfile(root,[lib '.slx']));
end
function note(sys,x,y,str,sz)
a=Simulink.Annotation(sys,str);
a.Position=[x y]; a.FontSize=sz;
end
