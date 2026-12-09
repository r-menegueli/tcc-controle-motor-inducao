function bloco = criar_controlador_foc(mdl)
%CRIAR_CONTROLADOR_FOC Constroi Clarke, Park, estimador e PIs visiveis.
raiz = fileparts(mfilename('fullpath'));
bloco = [mdl '/CONTROLADOR_FOC'];
add_block('built-in/SubSystem',bloco,'Position',[245 65 500 280]);
set_param(bloco,'BackgroundColor','green');
add_block('simulink/Sources/In1',[bloco '/omega_ref'],'Position',[20 35 50 55]);
add_block('simulink/Sources/In1',[bloco '/omega_m'],'Position',[20 90 50 110],'Port','2');
add_block('simulink/Sources/In1',[bloco '/iabc'],'Position',[20 155 50 175],'Port','3');
add_block('simulink/Sources/In1',[bloco '/psi_r_ab'],'Position',[20 205 50 225],'Port','4');
adicionar_bloco_codigo([bloco '/Clarke_abc_ab'], ...
    fullfile(raiz,'codigo_blocos','bloco_foc_clarke.m'),[85 145 210 195]);
adicionar_bloco_codigo([bloco '/Fluxo_ref_e_Id_ref'], ...
    fullfile(raiz,'codigo_blocos','bloco_foc_referencia_fluxo.m'),[85 65 225 115]);
adicionar_bloco_codigo([bloco '/PI_velocidade_Iq_ref'], ...
    fullfile(raiz,'codigo_blocos','bloco_foc_pi_velocidade.m'),[270 25 420 85]);
adicionar_bloco_codigo([bloco '/Calculo_fluxo_angulo_Park'], ...
    fullfile(raiz,'codigo_blocos','bloco_foc_fluxo_direto.m'),[270 125 445 195]);
adicionar_bloco_codigo([bloco '/PI_Id_Iq_desacoplamento_Park_inv'], ...
    fullfile(raiz,'codigo_blocos','bloco_foc_pi_correntes.m'),[500 70 700 155]);
add_block('simulink/Discrete/Unit Delay',[bloco '/xi_vel_z1'], ...
    'SampleTime','P.sim.Ts_s','InitialCondition','0','Position',[275 220 390 250]);
add_block('simulink/Discrete/Unit Delay',[bloco '/xi_dq_z1'], ...
    'SampleTime','P.sim.Ts_s','InitialCondition','zeros(2,1)', ...
    'Position',[555 220 675 250]);
add_block('simulink/Sinks/Out1',[bloco '/vab_ref'],'Position',[750 85 780 105]);
add_block('simulink/Sinks/Out1',[bloco '/diag'],'Position',[750 135 780 155],'Port','2');
add_line(bloco,'omega_m/1','Fluxo_ref_e_Id_ref/1','autorouting','on');
add_line(bloco,'omega_ref/1','PI_velocidade_Iq_ref/1','autorouting','on');
add_line(bloco,'omega_m/1','PI_velocidade_Iq_ref/2','autorouting','on');
add_line(bloco,'Fluxo_ref_e_Id_ref/1','PI_velocidade_Iq_ref/3','autorouting','on');
add_line(bloco,'xi_vel_z1/1','PI_velocidade_Iq_ref/4','autorouting','on');
add_line(bloco,'PI_velocidade_Iq_ref/2','xi_vel_z1/1','autorouting','on');
add_line(bloco,'iabc/1','Clarke_abc_ab/1','autorouting','on');
add_line(bloco,'Clarke_abc_ab/1','Calculo_fluxo_angulo_Park/1','autorouting','on');
add_line(bloco,'omega_m/1','Calculo_fluxo_angulo_Park/2','autorouting','on');
add_line(bloco,'PI_velocidade_Iq_ref/1','Calculo_fluxo_angulo_Park/3','autorouting','on');
add_line(bloco,'psi_r_ab/1','Calculo_fluxo_angulo_Park/4','autorouting','on');
add_line(bloco,'Fluxo_ref_e_Id_ref/1','PI_Id_Iq_desacoplamento_Park_inv/1','autorouting','on');
add_line(bloco,'PI_velocidade_Iq_ref/1','PI_Id_Iq_desacoplamento_Park_inv/2','autorouting','on');
add_line(bloco,'Calculo_fluxo_angulo_Park/1','PI_Id_Iq_desacoplamento_Park_inv/3','autorouting','on');
add_line(bloco,'omega_m/1','PI_Id_Iq_desacoplamento_Park_inv/4','autorouting','on');
add_line(bloco,'xi_dq_z1/1','PI_Id_Iq_desacoplamento_Park_inv/5','autorouting','on');
add_line(bloco,'PI_Id_Iq_desacoplamento_Park_inv/3','xi_dq_z1/1','autorouting','on');
add_line(bloco,'PI_Id_Iq_desacoplamento_Park_inv/1','vab_ref/1','autorouting','on');
add_line(bloco,'PI_Id_Iq_desacoplamento_Park_inv/2','diag/1','autorouting','on');
set_param(bloco,'ZoomFactor','FitSystem');
end
