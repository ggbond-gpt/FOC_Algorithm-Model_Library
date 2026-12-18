function build_graphical_v2
% Rebuild in a separate MATLAB session. Replaces only the named V2 library.
C=v2_catalog; lib='FOC_Graphical';
assert(~bdIsLoaded(lib),'Close the library first.');
load_system('simulink'); load_system('sflib');
new_system(lib,'Library'); cleaner=onCleanup(@() close_system(lib,0));
set_param(lib,'Lock','off','EnableLBRepository','on','Location',[40 50 1480 925]);
note(lib,32,22,'FOC    /    GRAPHICAL LIBRARY       •       V2.0       |       Simulink R2022a',16);
note(lib,32,62,'Open a subsystem to follow the signal flow.   Blue = signal processing     Green = modulation     Gold = closed loop     Violet = supervision',10);
colors={'[0.84 0.93 1]','[0.79 0.95 0.89]','[1 0.91 0.75]','[0.91 0.87 1]'};
heads={'01     SIGNAL & MOTION','02     VECTOR CONTROL','03     REGULATORS','04     SUPERVISION'};
rows=zeros(1,4);
for j=1:4, note(lib,45+340*(j-1),110,heads{j},12); end
for k=1:numel(C)
    q=C(k); j=q.group;
    x=52+(j-1)*340; y=155+rows(j)*113; rows(j)=rows(j)+1;
    p=[lib '/' q.name];
    fprintf('Building %s\n',p);
    add_block('built-in/SubSystem',p,'Position',[x y x+243 y+72],'BackgroundColor',colors{j},'ShowName','off');
    set_param(p,'Description',sprintf('%s\n%s\n%s',q.title,q.origin,q.notes),'AttributesFormatString',q.title);
    draw(p,q.name,q.ins,q.outs);
    set_param(p,'ShowPortLabels','none','MaskDisplay',sprintf('disp(''%s'')',q.name),'ShowName','off');
end
set_param(lib,'ZoomFactor','80');
save_system(lib,fullfile(pwd,[lib '.slx']));
end

function draw(p,key,ins,outs)
[a,b,rows,links,info]=v2_networks(key);
if nargin<3, ins=strsplit(a); outs=strsplit(b); end
for j=1:numel(ins)
    y=110+55*j;
    add_block('built-in/Inport',[p '/' ins{j}],'Port',num2str(j),'Position',[35 y 65 y+14],'BackgroundColor','[0.80 0.92 1]');
end
wires={};
for j=1:numel(rows)
    col=strsplit(strtrim(rows{j})); n=col{1}; op=col{2}; refs=col(3:end);
    path=[p '/' n]; args={}; color='white'; w=55; h=42;
    switch op
        case 'sink'
            kind='Terminator'; w=20;h=20;
        case 'const'
            kind='Constant'; args={'Value',refs{1}}; refs={}; color='[0.95 0.95 0.95]';
        case 'gain'
            kind='Gain'; args={'Gain',refs{1}}; refs=refs(2:end);
        case {'+','-','++','+-','-+','+++','+--','++-','+-+'}
            kind='Sum'; args={'Inputs',op,'IconShape','rectangular'};
        case {'**','*/','***','****'}
            kind='Product'; args={'Inputs',op};
        case {'>','<','<=','>=','==','~='}
            kind='RelationalOperator'; args={'Operator',op};
        case {'AND','OR','NOT'}
            kind='Logic'; args={'Operator',op};
            if ~strcmp(op,'NOT'),args=[args {'Inputs',num2str(numel(refs))}];end
        case 'bool'
            kind='DataTypeConversion'; args={'OutDataTypeStr','boolean'};
        case 'real'
            kind='DataTypeConversion'; args={'OutDataTypeStr','double'};
        case {'min','max'}
            kind='MinMax'; args={'Function',op,'Inputs',num2str(numel(refs))};
        case {'sin','cos'}
            kind='Trigonometry'; args={'Operator',op};
        case 'mod'
            kind='Math'; args={'Operator','mod'};
        case 'ceil'
            kind='Rounding'; args={'Operator','ceil'};
        case 'abs'
            kind='Abs';
        case 'z'
            kind='UnitDelay'; args={'SampleTime','-1','InitialCondition',refs{1}};
            refs=refs(2:end); color='[1 0.87 0.64]';
        case 'sw'
            kind='Switch'; args={'Criteria','u2 ~= 0'}; color='[0.81 0.93 1]';h=58;
        otherwise
            kind='SubSystem'; w=188; h=max(78,35*numel(refs));
            color='[0.78 0.94 0.88]';
    end
    x=195+mod(j-1,5)*265; y=130+floor((j-1)/5)*415;
    if strcmp(op,'chart')
        add_block('sflib/Chart',path,'Position',[x y x+220 y+310]);
        v2_manager(path);
    elseif strcmp(op,'function')
        add_block('simulink/User-Defined Functions/MATLAB Function',path,'Position',[x y x+180 y+max(h,100)]);
        ch=find(sfroot,'-isa','Stateflow.EMChart','Path',path);
        ch.Script=fileread(fullfile(pwd,'math',[n '.m']));
    else
        add_block(['built-in/' kind],path,'Position',[x y x+w y+h],args{:},'BackgroundColor',color);
        if strcmp(kind,'SubSystem'),draw(path,op);end
    end
    for r=1:numel(refs), wires(end+1,:)={refs{r},[n '/' num2str(r)]}; end %#ok<AGROW>
end
links=strsplit(links);
assert(numel(links)==numel(outs),key);
for j=1:numel(outs)
    y=100+64*j;
    add_block('built-in/Outport',[p '/' outs{j}],'Port',num2str(j),'Position',[1600 y 1630 y+14],'BackgroundColor','[0.78 0.95 0.86]');
    wires(end+1,:)={links{j},[outs{j} '/1']}; %#ok<AGROW>
end
if strcmp(key,'Observer'),v2_place_eso(p);return;end
for j=1:size(wires,1)
    src=wires{j,1}; if ~contains(src,'/'),src=[src '/1'];end
    add_line(p,src,wires{j,2},'autorouting','off');
end
Simulink.BlockDiagram.arrangeSystem(p,'FullLayout','true');
z=find_system(p,'SearchDepth',1,'LookUnderMasks','all','Type','block');
z=z(~strcmp(z,p)); pos=cell2mat(get_param(z,'Position'));
note(p,min(pos(:,1)),min(pos(:,2))-56,[get_param(p,'Name') '    |    ' info],12);
set_param(p,'ZoomFactor','FitSystem');
end
function note(sys,x,y,str,sz)
a=Simulink.Annotation(sys,str); a.Position=[x y]; a.FontSize=sz;
end
