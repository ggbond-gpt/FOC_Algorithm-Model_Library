function [step,valid,hadSample] = CircularDiff(angle,period,enable,reset)
%#codegen
% Signed shortest arc. Exactly half a turn is ambiguous.
persistent prev armed
if isempty(armed), armed=false; prev=0; end
hadSample=double(armed);
step=0; valid=0;
if enable==0 || reset~=0 || period<=0 || ~isfinite(angle)
    armed=false;
else
    if armed
        d=mod(angle-prev+period/2,period)-period/2;
        if abs(d)<period/2
            step=d; valid=1;
        end
    end
    prev=angle; armed=true;
end
end
