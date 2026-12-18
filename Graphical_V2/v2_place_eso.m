function v2_place_eso(p)
% The two recurrences read left to right. Each history has one local tag.
note(25,20,'ESO   /   离散扩张状态观测器     ·     y 为实测反馈，uPrev 为上一拍受限控制量',15);
note(25,72,'01    采样和状态管理      |      首个有效拍取 Z1 = y、Z2 = 0，停机时清零',11);
for i=1:4
    in={'y','wo','Ts','enabled'};tags={'Feedback','ObserverBW','Step','Enable'};
    x=40+(i-1)*255;
    at(in{i},x,137,35,16);
    send(in{i},tags{i},x+86,137);
end
fetch('Enable','Now',1080,140);
at('Armed',1240,140,60,46);
wire('Now','Armed',1);
send('Armed','PreviousEnable',1380,140);
note(25,213,'02    共用误差注入与上一拍控制输入      |      e = y − Z1[k−1]',11);
fetch('Feedback','Measurement',35,286);
fetch('LastZ1','Estimate',35,343);
at('Residual',210,315,55,60);wire('Measurement','Residual',1);wire('Estimate','Residual',2);
fetch('ObserverBW','Bandwidth',318,271);
at('Injection',480,305,60,58);wire('Bandwidth','Injection',1);wire('Residual','Injection',2);
send('Injection','WoError',610,305);
at('b0',866,274,35,16);at('uPrev',866,338,35,16);
at('Forced',1030,305,60,58);wire('b0','Forced',1);wire('uPrev','Forced',2);
send('Forced','PlantInput',1170,305);
note(25,407,'03    被控量估计 Z1     |     Z1[k] = Z1[k−1] + Ts × ( Z2[k−1] + b0 × uPrev + 2 × wo × e )',11);
fetch('LastZ2','State2',198,499);
fetch('PlantInput','Plant',198,556);
fetch('WoError','WeightedError',35,611);
at('Correction',224,611,68,42);wire('WeightedError','Correction',1);
at('Xdot',385,556,56,88);wire('State2','Xdot',1);wire('Plant','Xdot',2);wire('Correction','Xdot',3);
fetch('Step','StepX',485,608);
at('DX',646,566,60,55);wire('Xdot','DX',1);wire('StepX','DX',2);
fetch('LastZ1','BaseX',720,494);
at('Xsum',890,537,56,57);wire('BaseX','Xsum',1);wire('DX','Xsum',2);
fetch('PreviousEnable','KeepHistory',961,575);
fetch('Feedback','InitialValue',961,642);
at('Initialize',1128,575,62,78);wire('Xsum','Initialize',1);wire('KeepHistory','Initialize',2);wire('InitialValue','Initialize',3);
fetch('Enable','RunX',1215,617);
at('Zero',1254,677,40,30);
at('Xnext',1382,615,63,80);wire('Initialize','Xnext',1);wire('RunX','Xnext',2);wire('Zero','Xnext',3);
at('Z1',1655,615,35,16);wire('Xnext','Z1',1);
at('Xprev',1490,709,60,46);wire('Xnext','Xprev',1);send('Xprev','LastZ1',1600,709);
note(25,789,'04    总扰动估计 Z2     |     Z2[k] = Z2[k−1] + Ts × wo² × e',11);
fetch('ObserverBW','GainV',198,876);
fetch('WoError','ErrorV',198,944);
at('Vdot',385,906,60,55);wire('GainV','Vdot',1);wire('ErrorV','Vdot',2);
fetch('Step','StepV',485,971);
at('DV',646,934,60,55);wire('Vdot','DV',1);wire('StepV','DV',2);
fetch('LastZ2','BaseV',720,865);
at('Vsum',890,906,56,57);wire('BaseV','Vsum',1);wire('DV','Vsum',2);
fetch('PreviousEnable','LastRun',966,939);
fetch('Enable','RunV',966,999);
at('Active',1150,962,66,54);wire('LastRun','Active',1);wire('RunV','Active',2);
add_block('built-in/Constant',[p '/ClearV'],'Value','0');
at('ClearV',1254,1030,40,30);
at('Vnext',1382,962,63,80);wire('Vsum','Vnext',1);wire('Active','Vnext',2);wire('ClearV','Vnext',3);
at('Z2',1655,962,35,16);wire('Vnext','Z2',1);
at('Vprev',1490,1052,60,46);wire('Vnext','Vprev',1);send('Vprev','LastZ2',1600,1052);
set_param(p,'ZoomFactor','70');
    function at(name,x,y,w,h)
        set_param([p '/' name],'Position',round([x y-h/2 x+w y+h/2]));
    end
    function fetch(tag,name,x,y)
        add_block('built-in/From',[p '/' name],'GotoTag',tag,'ShowName','off','BackgroundColor','[0.92 0.95 1]');
        at(name,x,y,128,26);
    end
    function send(source,tag,x,y)
        tgt=['To' tag];
        add_block('built-in/Goto',[p '/' tgt],'GotoTag',tag,'TagVisibility','local','ShowName','off','BackgroundColor','[0.82 0.94 0.88]');
        at(tgt,x,y,128,26);wire(source,tgt,1);
    end
    function wire(source,dst,port)
        add_line(p,[source '/1'],[dst '/' num2str(port)],'autorouting','on');
    end
    function note(x,y,str,sz)
        a=Simulink.Annotation(p,str);a.Position=[x y];a.FontSize=sz;
    end
end
