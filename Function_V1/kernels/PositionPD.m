function [speed_radps,error_rad,dTerm_radps,limited] = PositionPD(ref_rad,pos_rad,kp,kd,Ts_s,dMax_radps,max_radps,enable,reset)
%#codegen
persistent prev ready
if isempty(ready), prev=0; ready=false; end
error_rad=ref_rad-pos_rad; dTerm_radps=0; speed_radps=0; limited=0;
if enable==0 || reset~=0 || Ts_s<=0 || max_radps<0 || dMax_radps<0
    ready=false;
else
    if ready
        dTerm_radps=min(dMax_radps,max(-dMax_radps,kd*(error_rad-prev)/Ts_s));
    end
    prev=error_rad; ready=true;
    request=kp*error_rad+dTerm_radps;
    speed_radps=min(max_radps,max(-max_radps,request));
    limited=double(speed_radps~=request);
end
end
