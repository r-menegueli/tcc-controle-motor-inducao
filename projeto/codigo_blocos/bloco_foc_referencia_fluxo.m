function ref = bloco_foc_referencia_fluxo(omega_m,P)
% Id controla o fluxo. Acima da velocidade base ocorre enfraquecimento.
omega_e = abs(P.motor.pares_polos*omega_m);
fator = 1;
if P.foc.habilitar_enfraquecimento_campo
    % A reserva abaixo de 1 pu acomoda a frequencia de escorregamento sob
    % carga; usar apenas p*omega_m faria a saturacao chegar antes do previsto.
    base_fw = P.foc.inicio_enfraquecimento_pu*P.derivados.omega_eletrica_nominal_rad_s;
    fator = min(1,base_fw/max(omega_e,1));
end
psi_ref = P.motor.fluxo_nominal_Wb*fator;
id_ref = psi_ref/P.motor.Lm_H;
ref = [psi_ref;id_ref];
end
