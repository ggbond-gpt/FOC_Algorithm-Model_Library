function [fault,peak_A,valid] = OverCurrent(ia_A,ib_A,ic_A,limit_A,recover_A,onTicks,offTicks,enable,reset)
%#codegen
persistent high low tripped
if isempty(high), high=0; low=0; tripped=false; end
peak_A=max(abs([ia_A ib_A ic_A]));
valid=double(limit_A>recover_A && recover_A>=0 && all(isfinite([ia_A ib_A ic_A])));
bad=peak_A>=limit_A || valid==0; good=peak_A<=recover_A && valid~=0;
if reset~=0 || enable==0
    high=0; low=0; tripped=false;
elseif ~tripped
    low=0;
    if bad, high=high+1; else, high=0; end
    if high>=max(1,ceil(onTicks)), tripped=true; end
else
    if good, low=low+1; else, low=0; end
    if low>=max(1,ceil(offTicks)), tripped=false; high=0; low=0; end
end
fault=double(tripped);
end
