function [udRaw_V,uqRaw_V,z1d,z2d,z1q,z2q,valid] = CurrentLADRC(idRef_A,iqRef_A,id_A,iq_A,udPrev_V,uqPrev_V,wcD,woD,bD,wcQ,woQ,bQ,Ts_s,enable,reset)
%#codegen
persistent xD vD xQ vQ ready
if isempty(ready), xD=0; xQ=0; vD=0; vQ=0; ready=false; end
valid=double(enable~=0 && reset==0 && Ts_s>0 && bD>0 && bQ>0 && wcD>0 && woD>0 && wcQ>0 && woQ>0);
udRaw_V=0; uqRaw_V=0;
if valid==0
    xD=0; xQ=0; vD=0; vQ=0; ready=false;
else
    if ~ready
        xD=id_A; xQ=iq_A; ready=true;
    else
        eD=id_A-xD; eQ=iq_A-xQ;
        xD=xD+Ts_s*(vD+bD*udPrev_V+2*woD*eD);
        xQ=xQ+Ts_s*(vQ+bQ*uqPrev_V+2*woQ*eQ);
        vD=vD+Ts_s*woD^2*eD;
        vQ=vQ+Ts_s*woQ^2*eQ;
    end
    udRaw_V=(wcD*(idRef_A-xD)-vD)/bD;
    uqRaw_V=(wcQ*(iqRef_A-xQ)-vQ)/bQ;
end
z1d=xD; z2d=vD; z1q=xQ; z2q=vQ;
end
