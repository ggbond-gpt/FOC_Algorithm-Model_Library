function [reached,count] = TargetReached(error_rad,speed_radps,tol_rad,max_radps,ticks,latch,enable,reset)
%#codegen
persistent n done
if isempty(n), n=0; done=false; end
if enable==0 || reset~=0
    n=0; done=false;
elseif ~(done && latch~=0)
    if abs(error_rad)<=tol_rad && abs(speed_radps)<=max_radps
        n=min(n+1,max(1,ceil(ticks)));
    else
        n=0;
    end
    done=n>=max(1,ceil(ticks));
end
reached=double(done); count=n;
end
