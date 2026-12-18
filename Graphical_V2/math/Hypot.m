function r = Hypot(x,y)
%#codegen
% Scaled Euclidean norm. Keep all modulation choices in the surrounding graph.
r=hypot(x,y);
end
