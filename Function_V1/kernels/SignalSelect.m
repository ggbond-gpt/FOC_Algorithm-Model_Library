function [value,active] = SignalSelect(normal,testValue,request,permit)
%#codegen
active=double(request~=0 && permit~=0);
value=normal;
if active~=0, value=testValue; end
end
