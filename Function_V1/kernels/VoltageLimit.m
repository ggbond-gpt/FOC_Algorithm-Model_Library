function [udLin_V,uqLin_V,mIn,mOut,limited,valid] = VoltageLimit(ud_V,uq_V,bus_V,margin,minBus_V)
%#codegen
udLin_V=0; uqLin_V=0; mIn=0; mOut=0; limited=0;
valid=double(bus_V>=minBus_V && bus_V>0 && margin>0 && margin<=1 && isfinite(bus_V) && isfinite(ud_V) && isfinite(uq_V));
if valid~=0
    mIn=sqrt(3)*hypot(ud_V,uq_V)/bus_V;
    gain=1;
    if mIn>margin, gain=margin/mIn; limited=1; end
    udLin_V=ud_V*gain; uqLin_V=uq_V*gain; mOut=mIn*gain;
end
end
