function [fault,delta,valid] = PositionJump(angle,period,maxDelta,onTicks,offTicks,enable,reset)
%#codegen
persistent high low tripped
if isempty(high), high=0; low=0; tripped=false; end
persistent last ready
if isempty(last), last=0; ready=false; end
delta=0; valid=0; hadSample=ready;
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
bad=period<=0 || maxDelta<0 || maxDelta>=period/2 || ~isfinite(angle) || (hadSample && (valid==0 || abs(delta)>maxDelta));
good=valid~=0 && ~bad;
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
