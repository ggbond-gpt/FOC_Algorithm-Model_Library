function [omega_radps,delta,valid] = AngleSpeed(angle,period,enable,reset,Ts_s,alpha,dead_radps)
%#codegen
persistent w
if isempty(w), w=0; end
persistent last ready
if isempty(last), last=0; ready=false; end
delta=0; valid=0;
if enable==0 || reset~=0 || period<=0 || ~isfinite(angle)
    ready=false;
else
    if ready
        delta=mod(angle-last+period/2,period)-period/2;
        valid=double(abs(delta)<period/2);
        if valid==0, delta=0; end
    end
    last=angle; ready=true;
end
if Ts_s<=0 || alpha<0 || alpha>1, valid=0; end
if enable==0 || reset~=0 || period<=0 || Ts_s<=0
    w=0;
elseif valid~=0
    w=w+alpha*(delta*2*pi/(period*Ts_s)-w);
end
omega_radps=w;
if abs(w)<dead_radps, omega_radps=0; end
end
