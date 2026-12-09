function [sp,xi_next] = bloco_foc_pi_velocidade(omega_ref,omega_m,ref_fluxo,xi,P)
% PI externo: erro de velocidade -> torque -> referencia Iq.
erro = omega_ref-omega_m;
u = P.foc.Kp_vel*erro + xi;
Tmin=P.limites.torque_regenerativo_Nm;
Tmax=P.limites.torque_motorizacao_Nm;
Tref = min(max(u,Tmin),Tmax);
% Anti-windup condicional: integra somente se nao aprofundar a saturacao.
if (u<Tmax && u>Tmin) || (u>=Tmax && erro<0) || (u<=Tmin && erro>0)
    xi = xi + P.sim.Ts_s*P.foc.Ki_vel*erro;
end
Kt = 1.5*P.motor.pares_polos*(P.motor.Lm_H/P.motor.Lr_H)* ...
    max(ref_fluxo(1),P.foc.fluxo_min_controle_Wb);
iq_ref = Tref/max(Kt,0.05);
iq_ref = min(max(iq_ref,-P.foc.corrente_q_max_A),P.foc.corrente_q_max_A);
sp = [Tref;iq_ref;erro];
xi_next=xi;
end
