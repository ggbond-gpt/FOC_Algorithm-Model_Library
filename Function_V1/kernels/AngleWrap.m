function [wrapped,valid] = AngleWrap(angle,period)
%#codegen
valid=double(period>0 && isfinite(period) && isfinite(angle));
wrapped=0;
if valid~=0, wrapped=mod(angle,period); end
end
