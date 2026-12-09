function preparar_modelo_tcc()
%PREPARAR_MODELO_TCC Carrega parametros e um cenario default no workspace.
tem_override = evalin('base','exist(''TCC_TS_OVERRIDE'',''var'')') && ...
    ~isempty(evalin('base','TCC_TS_OVERRIDE'));
if tem_override
    P = parametros_tcc(evalin('base','TCC_TS_OVERRIDE'));
else
    P = parametros_tcc();
end
assignin('base','P',P);
faltam = ~evalin('base','exist(''entrada_vel'',''var'')') || ...
    ~evalin('base','exist(''entrada_inclinacao'',''var'')') || ...
    ~evalin('base','exist(''entrada_torque_extra'',''var'')');
if faltam
    C = criar_cenarios(P);
    S = C.arrancada;
    assignin('base','entrada_vel',[S.tempo_s S.vel_ref_m_s]);
    assignin('base','entrada_inclinacao',[S.tempo_s S.inclinacao_deg]);
    assignin('base','entrada_torque_extra',[S.tempo_s S.torque_extra_Nm]);
end
end
