function [value,active] = QualifiedSelect(normal,testValue,request,permit,delayTicks,reset)
%#codegen
persistent n
if isempty(n), n=0; end
if request~=0 && permit~=0 && reset==0
    n=min(n+1,max(1,ceil(delayTicks)));
else
    n=0;
end
active=double(n>=max(1,ceil(delayTicks)));
value=normal;
if active~=0, value=testValue; end
end
