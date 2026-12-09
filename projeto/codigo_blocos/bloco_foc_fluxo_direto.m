function est = bloco_foc_fluxo_direto(iab,omega_m,sp,psi_r_ab,P)
% FOC direto: orientacao pelo fluxo rotorico calculado no modelo MIT.
psi=max(hypot(psi_r_ab(1),psi_r_ab(2)),P.foc.fluxo_min_controle_Wb);
theta=atan2(psi_r_ab(2),psi_r_ab(1));
c = cos(theta); s = sin(theta);
id = c*iab(1)+s*iab(2);
iq = -s*iab(1)+c*iab(2);
psi_den = max(abs(psi),P.foc.fluxo_min_controle_Wb);
omega_slip = (P.motor.Lm_H/(P.derivados.Tr_s*psi_den))*sp(2);
omega_e = P.motor.pares_polos*omega_m+omega_slip;
est = [theta;psi;omega_slip;id;iq;omega_e];
end
