function [iqRef_A,raw_A,z1,z2,saturated,valid] = SpeedLADRC(ref_radps,meas_radps,iqPrev_A,wc,wo,b0,Ts_s,max_A,enable,reset)
%#codegen
persistent x v ready
if isempty(ready), x=0; v=0; ready=false; end
valid=double(enable~=0 && reset==0 && Ts_s>0 && b0>0 && wc>0 && wo>0 && max_A>0);
raw_A=0; iqRef_A=0;
if valid==0
    x=0; v=0; ready=false;
else
    if ~ready
        x=meas_radps; ready=true;
    else
        e=meas_radps-x;
        x=x+Ts_s*(v+b0*iqPrev_A+2*wo*e);
        v=v+Ts_s*wo^2*e;
    end
    raw_A=(wc*(ref_radps-x)-v)/b0;
    iqRef_A=min(max_A,max(-max_A,raw_A));
end
z1=x; z2=v; saturated=double(raw_A~=iqRef_A);
end
