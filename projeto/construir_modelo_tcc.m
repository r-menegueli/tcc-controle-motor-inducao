function arquivo = construir_modelo_tcc(tipo)
%CONSTRUIR_MODELO_TCC Constroi programaticamente modelo VF ou FOC.
% Requer MATLAB, Simulink e o bloco MATLAB Function. Nao requer Simscape.

if ~license('test','Simulink')
    error('O Simulink nao esta licenciado nesta instalacao.');
end
tipo = upper(char(tipo));
if ~ismember(tipo,{'VF','FOC'})
    error('Tipo deve ser VF ou FOC.');
end
raiz = fileparts(mfilename('fullpath'));
old = pwd;
limpeza = onCleanup(@() cd(old));
cd(raiz);
preparar_modelo_tcc();

mdl = ['modelo_' tipo];
if bdIsLoaded(mdl)
    close_system(mdl,0);
end
new_system(mdl,'Model');
set_param(mdl,'Solver','FixedStepDiscrete','FixedStep','P.sim.Ts_s', ...
    'StopTime','P.sim.tempo_padrao_s','SaveTime','on','TimeSaveName','tout', ...
    'SignalLogging','off','ReturnWorkspaceOutputs','on', ...
    'PreLoadFcn','preparar_modelo_tcc;','InitFcn','preparar_modelo_tcc;');

%% Fontes do percurso
add_block('simulink/Sources/From Workspace',[mdl '/Vel_ref_m_s'], ...
    'VariableName','entrada_vel','Interpolate','on', ...
    'OutputAfterFinalValue','Holding final value','Position',[25 45 150 75]);
add_block('simulink/Sources/From Workspace',[mdl '/Inclinacao_deg'], ...
    'VariableName','entrada_inclinacao','Interpolate','on', ...
    'OutputAfterFinalValue','Holding final value','Position',[25 330 150 360]);
add_block('simulink/Sources/From Workspace',[mdl '/Torque_extra_Nm'], ...
    'VariableName','entrada_torque_extra','Interpolate','on', ...
    'OutputAfterFinalValue','Holding final value','Position',[25 390 150 420]);
add_block('simulink/Math Operations/Gain',[mdl '/v_para_omega_motor'], ...
    'Gain','P.transmissao.relacao/P.veiculo.raio_roda_m', ...
    'Position',[175 45 225 75]);
add_block('simulink/Math Operations/Gain',[mdl '/graus_para_rad'], ...
    'Gain','pi/180','Position',[185 330 235 360]);

%% Controlador selecionado
if strcmp(tipo,'VF')
    controle = criar_controlador_vf(mdl);
else
    controle = criar_controlador_foc(mdl);
end

%% VSI, MIT e veiculo
adicionar_bloco_codigo([mdl '/SVPWM_VSI_MEDIO'], ...
    fullfile(raiz,'codigo_blocos','bloco_svpwm_vsi.m'),[555 85 720 180]);
set_param([mdl '/SVPWM_VSI_MEDIO'],'BackgroundColor','yellow');
adicionar_bloco_codigo([mdl '/MIT_ALFA_BETA'], ...
    fullfile(raiz,'codigo_blocos','bloco_mit_fluxos.m'),[790 85 995 205]);
set_param([mdl '/MIT_ALFA_BETA'],'BackgroundColor','cyan');
criar_modelo_veiculo(mdl);
add_block('simulink/Discrete/Unit Delay',[mdl '/ESTADO_MIT_z1'], ...
    'SampleTime','P.sim.Ts_s','InitialCondition','zeros(4,1)', ...
    'Position',[820 235 955 270]);
add_block('simulink/Discrete/Unit Delay',[mdl '/ESTADO_VEICULO_z1'], ...
    'SampleTime','P.sim.Ts_s','InitialCondition','zeros(2,1)', ...
    'Position',[820 455 970 490]);

add_block('simulink/Signal Routing/Demux',[mdl '/DEMUX_MIT'], ...
    'Outputs','[3 1 1 1 1 1 1 1 1 1 1]','Position',[1025 75 1030 230]);
add_block('simulink/Signal Routing/Demux',[mdl '/DEMUX_VEICULO'], ...
    'Outputs','14','Position',[1025 300 1030 445]);
add_block('simulink/Signal Routing/Demux',[mdl '/DEMUX_CONTROLE'], ...
    'Outputs','12','Position',[520 205 525 315]);
add_block('simulink/Discrete/Unit Delay',[mdl '/Iabc_z1'], ...
    'SampleTime','P.sim.Ts_s','InitialCondition','zeros(3,1)', ...
    'Position',[1090 80 1135 115]);
add_block('simulink/Discrete/Unit Delay',[mdl '/omega_z1'], ...
    'SampleTime','P.sim.Ts_s','InitialCondition','0', ...
    'Position',[1090 320 1135 355]);

%% Potencias, energia e escorregamento
adicionar_bloco_codigo([mdl '/POTENCIAS_E_PERDAS'], ...
    fullfile(raiz,'codigo_blocos','bloco_potencias.m'),[1165 105 1350 195]);
adicionar_bloco_codigo([mdl '/ENERGIA_E_SOC'], ...
    fullfile(raiz,'codigo_blocos','bloco_energia_bateria.m'),[1420 105 1575 170]);
add_block('simulink/Discrete/Unit Delay',[mdl '/ESTADO_ENERGIA_z1'], ...
    'SampleTime','P.sim.Ts_s','InitialCondition','zeros(3,1)', ...
    'Position',[1435 200 1560 235]);
adicionar_bloco_codigo([mdl '/ESCORREGAMENTO'], ...
    fullfile(raiz,'codigo_blocos','bloco_escorregamento.m'),[575 250 715 310]);
add_block('simulink/Signal Routing/Demux',[mdl '/DEMUX_POT'], ...
    'Outputs','13','Position',[1375 85 1380 230]);
add_block('simulink/Signal Routing/Demux',[mdl '/DEMUX_EN'], ...
    'Outputs','4','Position',[1600 100 1605 175]);
add_block('simulink/Signal Routing/Demux',[mdl '/DEMUX_KIN'], ...
    'Outputs','2','Position',[745 255 750 300]);

%% Conexoes funcionais
add_line(mdl,'Vel_ref_m_s/1','v_para_omega_motor/1','autorouting','on');
add_line(mdl,'v_para_omega_motor/1',[get_param(controle,'Name') '/1'],'autorouting','on');
add_line(mdl,'omega_z1/1',[get_param(controle,'Name') '/2'],'autorouting','on');
add_line(mdl,'Iabc_z1/1',[get_param(controle,'Name') '/3'],'autorouting','on');
add_line(mdl,[get_param(controle,'Name') '/1'],'SVPWM_VSI_MEDIO/1','autorouting','on');
add_line(mdl,[get_param(controle,'Name') '/2'],'DEMUX_CONTROLE/1','autorouting','on');
add_line(mdl,'SVPWM_VSI_MEDIO/1','MIT_ALFA_BETA/1','autorouting','on');
add_line(mdl,'omega_z1/1','MIT_ALFA_BETA/2','autorouting','on');
add_line(mdl,'ESTADO_MIT_z1/1','MIT_ALFA_BETA/3','autorouting','on');
add_line(mdl,'MIT_ALFA_BETA/2','ESTADO_MIT_z1/1','autorouting','on');
add_line(mdl,'MIT_ALFA_BETA/1','DEMUX_MIT/1','autorouting','on');
add_line(mdl,'DEMUX_MIT/1','Iabc_z1/1','autorouting','on');
if strcmp(tipo,'FOC')
    add_block('simulink/Signal Routing/Mux',[mdl '/MUX_FLUXO_ROTOR'], ...
        'Inputs','2','Position',[1070 205 1075 250]);
    add_block('simulink/Discrete/Unit Delay',[mdl '/fluxo_rotor_z1'], ...
        'SampleTime','P.sim.Ts_s','InitialCondition','zeros(2,1)', ...
        'Position',[1090 210 1150 245]);
    add_line(mdl,'DEMUX_MIT/9','MUX_FLUXO_ROTOR/1','autorouting','on');
    add_line(mdl,'DEMUX_MIT/10','MUX_FLUXO_ROTOR/2','autorouting','on');
    add_line(mdl,'MUX_FLUXO_ROTOR/1','fluxo_rotor_z1/1','autorouting','on');
    add_line(mdl,'fluxo_rotor_z1/1',[get_param(controle,'Name') '/4'],'autorouting','on');
end
add_line(mdl,'DEMUX_MIT/2','DINAMICA_LONGITUDINAL_VEICULO/1','autorouting','on');
add_line(mdl,'Inclinacao_deg/1','graus_para_rad/1','autorouting','on');
add_line(mdl,'graus_para_rad/1','DINAMICA_LONGITUDINAL_VEICULO/2','autorouting','on');
add_line(mdl,'Torque_extra_Nm/1','DINAMICA_LONGITUDINAL_VEICULO/3','autorouting','on');
add_line(mdl,'ESTADO_VEICULO_z1/1','DINAMICA_LONGITUDINAL_VEICULO/4','autorouting','on');
add_line(mdl,'DINAMICA_LONGITUDINAL_VEICULO/2','ESTADO_VEICULO_z1/1','autorouting','on');
add_line(mdl,'DINAMICA_LONGITUDINAL_VEICULO/1','DEMUX_VEICULO/1','autorouting','on');
add_line(mdl,'DEMUX_VEICULO/2','omega_z1/1','autorouting','on');
add_line(mdl,'SVPWM_VSI_MEDIO/1','POTENCIAS_E_PERDAS/1','autorouting','on');
add_line(mdl,'MIT_ALFA_BETA/1','POTENCIAS_E_PERDAS/2','autorouting','on');
add_line(mdl,'DINAMICA_LONGITUDINAL_VEICULO/1','POTENCIAS_E_PERDAS/3','autorouting','on');
add_line(mdl,'POTENCIAS_E_PERDAS/1','DEMUX_POT/1','autorouting','on');
add_line(mdl,'DEMUX_POT/3','ENERGIA_E_SOC/1','autorouting','on');
add_line(mdl,'ESTADO_ENERGIA_z1/1','ENERGIA_E_SOC/2','autorouting','on');
add_line(mdl,'ENERGIA_E_SOC/2','ESTADO_ENERGIA_z1/1','autorouting','on');
add_line(mdl,'ENERGIA_E_SOC/1','DEMUX_EN/1','autorouting','on');
add_line(mdl,[get_param(controle,'Name') '/2'],'ESCORREGAMENTO/1','autorouting','on');
add_line(mdl,'DEMUX_VEICULO/2','ESCORREGAMENTO/2','autorouting','on');
add_line(mdl,'ESCORREGAMENTO/1','DEMUX_KIN/1','autorouting','on');

%% Vetor padronizado de 56 sinais
fontes = { ...
    'v_para_omega_motor/1','DEMUX_VEICULO/2','Vel_ref_m_s/1','DEMUX_VEICULO/1', ...
    'DEMUX_CONTROLE/8','DEMUX_MIT/2','DEMUX_VEICULO/5','DEMUX_MIT/1', ...
    'DEMUX_POT/11','DEMUX_POT/12','SVPWM_VSI_MEDIO/2','DEMUX_CONTROLE/1', ...
    'DEMUX_POT/1','DEMUX_POT/2','DEMUX_POT/3','DEMUX_POT/4','DEMUX_POT/5', ...
    'DEMUX_POT/6','DEMUX_POT/7','DEMUX_POT/8','DEMUX_POT/9','DEMUX_POT/10', ...
    'DEMUX_EN/1','DEMUX_EN/2','DEMUX_KIN/1','DEMUX_KIN/2','Inclinacao_deg/1', ...
    'DEMUX_VEICULO/3','DEMUX_VEICULO/4','DEMUX_VEICULO/6','DEMUX_VEICULO/7', ...
    'DEMUX_VEICULO/8','DEMUX_VEICULO/9','DEMUX_VEICULO/10','DEMUX_VEICULO/11', ...
    'DEMUX_CONTROLE/3','DEMUX_CONTROLE/4','DEMUX_CONTROLE/5','DEMUX_CONTROLE/6', ...
    'DEMUX_CONTROLE/7','DEMUX_MIT/5','DEMUX_CONTROLE/9','DEMUX_CONTROLE/10', ...
    'SVPWM_VSI_MEDIO/3','DEMUX_CONTROLE/11','DEMUX_EN/3','DEMUX_EN/4','DEMUX_MIT/11', ...
    'DEMUX_VEICULO/13','DEMUX_POT/13'};
add_block('simulink/Signal Routing/Mux',[mdl '/MUX_RESULTADOS'], ...
    'Inputs',num2str(numel(fontes)),'Position',[1660 80 1665 500]);
for k = 1:numel(fontes)
    add_line(mdl,fontes{k},sprintf('MUX_RESULTADOS/%d',k),'autorouting','on');
end
add_block('simulink/Sinks/To Workspace',[mdl '/SALVAR_SIMOUT'], ...
    'VariableName','simout','SaveFormat','Timeseries','MaxDataPoints','inf', ...
    'Decimation','P.sim.decimacao_log', ...
    'Position',[1725 260 1845 295]);
add_line(mdl,'MUX_RESULTADOS/1','SALVAR_SIMOUT/1','autorouting','on');

nota = sprintf(['TCC MIT-VE | %s\nBateria -> SVPWM/VSI medio -> MIT alfa-beta -> transmissao/veiculo\n' ...
    'Abra o controlador para visualizar as etapas. Parametros em parametros_tcc.m.'],tipo);
a = Simulink.Annotation(mdl,nota);
a.Position = [30 470 620 540];
a.FontSize = 12;

set_param(mdl,'Location',[30 60 1500 850]);
set_param(mdl,'SimulationCommand','update');
arquivo = fullfile(raiz,[mdl '.slx']);
save_system(mdl,arquivo);
open_system(mdl);
fprintf('Criado e verificado: %s\n',arquivo);
clear limpeza
end
