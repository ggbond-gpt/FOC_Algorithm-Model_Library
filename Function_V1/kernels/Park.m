function [d,q] = Park(alpha,beta,theta_rad)
%#codegen
d=alpha*cos(theta_rad)+beta*sin(theta_rad);
q=beta*cos(theta_rad)-alpha*sin(theta_rad);
end
