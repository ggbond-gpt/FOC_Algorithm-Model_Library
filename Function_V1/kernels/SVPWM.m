function [dutyA,dutyB,dutyC,clipped,valid] = SVPWM(alpha_V,beta_V,bus_V,enable,minDuty)
%#codegen
dutyA=0; dutyB=0; dutyC=0; clipped=0;
valid=double(enable~=0 && bus_V>0 && isfinite(bus_V) && minDuty>=0 && minDuty<0.5 && isfinite(alpha_V) && isfinite(beta_V));
if valid~=0
    p=[alpha_V, -0.5*alpha_V+sqrt(3)/2*beta_V, -0.5*alpha_V-sqrt(3)/2*beta_V];
    span=max(p)-min(p); gain=1;
    if span>bus_V*(1-2*minDuty)
        gain=bus_V*(1-2*minDuty)/span; clipped=1;
    end
    d=0.5+(p-0.5*(max(p)+min(p)))*gain/bus_V;
    dutyA=d(1); dutyB=d(2); dutyC=d(3);
end
end
