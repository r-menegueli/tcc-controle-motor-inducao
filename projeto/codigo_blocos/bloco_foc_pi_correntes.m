function [vab,diag,estado_next] = bloco_foc_pi_correntes(ref_fluxo,sp,est,omega_m,estado,P)
% PIs internos Id/Iq, desacoplamento dq e Park inversa.
xid=estado(1); xiq=estado(2);
id_ref = ref_fluxo(2);
iq_ref = sp(2);
id = est(4); iq = est(5);
ed = id_ref-id; eq = iq_ref-iq;
vd_pi = P.foc.Kp_id*ed+xid;
vq_pi = P.foc.Kp_iq*eq+xiq;
omega_e = est(6);
vd_u = vd_pi-omega_e*P.derivados.Lsigma_H*iq;
vq_u = vq_pi+omega_e*(P.derivados.Lsigma_H*id+ ...
    (P.motor.Lm_H/P.motor.Lr_H)*est(2));
Vmax = P.derivados.Vfase_pico_max_V;
mag = hypot(vd_u,vq_u);
escala = min(1,Vmax/max(mag,1e-9));
vd = vd_u*escala; vq = vq_u*escala;
xid = xid+P.sim.Ts_s*(P.foc.Ki_id*ed+P.foc.Kaw_corrente*(vd-vd_u));
xiq = xiq+P.sim.Ts_s*(P.foc.Ki_iq*eq+P.foc.Kaw_corrente*(vq-vq_u));
c = cos(est(1)); s = sin(est(1));
vab = [c*vd-s*vq;s*vd+c*vq];
freq = abs(omega_e)/(2*pi);
diag = [freq;est(1);id;iq;id_ref;iq_ref;est(2);sp(3);ed;eq;hypot(vd,vq);est(3)];
estado_next=[xid;xiq];
end
