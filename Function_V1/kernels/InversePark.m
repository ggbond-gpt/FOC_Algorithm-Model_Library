function [alpha,beta] = InversePark(d,q,theta_rad)
%#codegen
alpha=d*cos(theta_rad)-q*sin(theta_rad);
beta=d*sin(theta_rad)+q*cos(theta_rad);
end
