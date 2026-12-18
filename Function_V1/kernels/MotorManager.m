function [state,pwmReq,alignReq,currentEn,speedEn,timeout] = MotorManager(request,pwmReady,alignNeeded,alignDone,runReady,fault,reset,timeoutTicks)
%#codegen
persistent s age expired
if isempty(s), s=0; age=0; expired=false; end
old=s;
if fault~=0
    s=5;
elseif s==5
    if request==0 && reset~=0, s=0; expired=false; end
elseif request==0 || reset~=0
    s=0;
elseif s>=2 && pwmReady==0
    s=5;
elseif s==0
    s=1;
elseif s==1 && pwmReady~=0
    if alignNeeded~=0, s=2; else, s=3; end
elseif s==2 && alignDone~=0
    s=3;
elseif s==3 && runReady~=0
    s=4;
elseif s==4 && runReady==0
    s=5;
end
if old~=s || s==0 || s>=4
    age=0;
else
    age=age+1;
    if age>=max(1,ceil(timeoutTicks)), s=5; expired=true; end
end
state=s; pwmReq=double(s>=1 && s<=4); alignReq=double(s==2);
currentEn=double(s==3 || s==4); speedEn=double(s==4); timeout=double(expired);
end
