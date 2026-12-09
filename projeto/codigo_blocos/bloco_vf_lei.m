function Vpk = bloco_vf_lei(xvf,P)
% Lei V/f com voltage boost e limitacao pelo barramento CC.
f = xvf(3);
if f < 0.05
    Vpk = 0;
else
    boost = P.vf.voltage_boost_Vpico*max(0,1-f/P.vf.f_boost_fim_Hz);
    Vpk = boost + P.vf.V_por_Hz*min(f,P.motor.frequencia_nominal_Hz);
    Vpk = min(Vpk,P.derivados.Vfase_pico_max_V);
end
end
