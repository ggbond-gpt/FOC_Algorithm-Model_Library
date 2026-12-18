function torque_Nm  = TorqueSPM(iq_A,Kt_NmPerA)
%#codegen
torque_Nm=iq_A*Kt_NmPerA;
end
