function [cmd,ramping] = RampRate(ref,enable,reset,accel,decel,Ts_s,initial)
%#codegen
persistent x
if isempty(x), x=initial; end
if enable==0 || reset~=0 || Ts_s<=0 || accel<0 || decel<0
    x=initial;
else
    rise=accel; fall=decel;
    if ref<0, rise=decel; fall=accel; end
    x=x+min(rise*Ts_s,max(-fall*Ts_s,ref-x));
end
cmd=x;
ramping=double(enable~=0 && reset==0 && x~=ref);
end
