function [a_A,b_A,c_A,common_A] = PhaseCurrent(ia_A,ib_A,ic_A,alpha,polarity,balance,reset)
%#codegen
persistent f
raw=[ia_A ib_A ic_A]*polarity;
if isempty(f), f=raw; end
if reset~=0, f=raw; end
f=f+min(1,max(0,alpha))*(raw-f);
common_A=sum(f)/3;
v=f;
if balance~=0, v=f-common_A; end
a_A=v(1); b_A=v(2); c_A=v(3);
end
