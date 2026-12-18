function [fault,highCount,lowCount] = FaultDebounce(trip,clearOk,onTicks,offTicks,enable,reset)
%#codegen
persistent high low tripped
if isempty(high), high=0; low=0; tripped=false; end
bad=trip~=0; good=clearOk~=0 && ~bad;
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
highCount=high; lowCount=low;
end
