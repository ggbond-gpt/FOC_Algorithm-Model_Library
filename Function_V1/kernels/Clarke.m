function [alpha,beta] = Clarke(a,b,c)
%#codegen
alpha=(2*a-b-c)/3;
beta=(b-c)/sqrt(3);
end
