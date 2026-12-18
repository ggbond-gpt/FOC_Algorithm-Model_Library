function [position,delta,valid] = PositionSum(angle,period,enable,reset)
%#codegen
persistent total
if isempty(total), total=0; end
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
if enable==0 || reset~=0 || period<=0, total=0; end
total=total+delta;
position=total;
end
