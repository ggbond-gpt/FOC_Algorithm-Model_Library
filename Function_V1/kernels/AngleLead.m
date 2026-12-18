function [park_rad,ipark_rad,lead_rad] = AngleLead(theta_rad,we_radps,delay_s,bias_rad)
%#codegen
park_rad=mod(theta_rad+bias_rad,2*pi);
lead_rad=we_radps*delay_s;
ipark_rad=mod(park_rad+lead_rad,2*pi);
end
