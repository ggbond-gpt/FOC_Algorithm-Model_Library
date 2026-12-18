function [suspect,hitCount,peak_A,valid] = ShortSuspect(ia_A,ib_A,ic_A,threshold_A,hits,windowTicks,enable,reset)
%#codegen
persistent n tick latched
if isempty(n), n=0; tick=0; latched=false; end
peak_A=max(abs([ia_A ib_A ic_A]));
valid=double(threshold_A>0 && hits>=1 && hits<=windowTicks && all(isfinite([ia_A ib_A ic_A])));
bad=peak_A>=threshold_A || valid==0;
if reset~=0 && ~bad
    n=0; tick=0; latched=false;
elseif enable==0
    n=0; tick=0;
elseif ~latched
    if tick>=ceil(windowTicks), tick=0; n=0; end
    tick=tick+1;
    if bad, n=n+1; end
    if n>=ceil(hits) || valid==0, latched=true; end
end
suspect=double(latched); hitCount=n;
end
