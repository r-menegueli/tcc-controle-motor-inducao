function [x,estado_next] = bloco_vf_dinamica(omega_ref,omega_m,iabc,estado,P)
% Controle de velocidade escalar por compensacao de escorregamento.
xi=estado(1); theta=estado(2);
erro = omega_ref-omega_m;
u = P.vf.Kp_vel*erro + xi;
lim = 2*pi*P.vf.f_escorregamento_max_Hz;
slip0 = min(max(u,-lim),lim);
Irms = sqrt((iabc(1)^2+iabc(2)^2+iabc(3)^2)/3);
Ipico = max(abs(iabc(1)),max(abs(iabc(2)),abs(iabc(3))));
fatorI = min(1,P.limites.corrente_pico_A/max(Ipico,P.limites.corrente_pico_A));
slip = slip0*fatorI;
xi = xi + P.sim.Ts_s*(P.vf.Ki_vel*erro + P.vf.Kaw_vel*(slip-u));
omega_e = P.motor.pares_polos*omega_m + slip;
lim_e = 2*pi*P.limites.frequencia_eletrica_max_Hz;
omega_e = min(max(omega_e,-lim_e),lim_e);
theta = mod(theta + P.sim.Ts_s*omega_e,2*pi);
x = [theta;omega_e;abs(omega_e)/(2*pi);erro;slip;Irms];
estado_next=[xi;theta];
end
