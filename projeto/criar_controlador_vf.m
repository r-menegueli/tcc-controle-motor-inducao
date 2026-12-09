function bloco = criar_controlador_vf(mdl)
%CRIAR_CONTROLADOR_VF Constroi a estrutura visivel do controle escalar.
raiz = fileparts(mfilename('fullpath'));
bloco = [mdl '/CONTROLADOR_VF'];
add_block('built-in/SubSystem',bloco,'Position',[245 65 485 265]);
set_param(bloco,'BackgroundColor','lightBlue');
add_block('simulink/Sources/In1',[bloco '/omega_ref'],'Position',[20 40 50 60]);
add_block('simulink/Sources/In1',[bloco '/omega_m'],'Position',[20 90 50 110],'Port','2');
add_block('simulink/Sources/In1',[bloco '/iabc'],'Position',[20 140 50 160],'Port','3');
adicionar_bloco_codigo([bloco '/PI_slip_e_angulo'], ...
    fullfile(raiz,'codigo_blocos','bloco_vf_dinamica.m'),[90 40 235 115]);
add_block('simulink/Discrete/Unit Delay',[bloco '/estado_VF_z1'], ...
    'SampleTime','P.sim.Ts_s','InitialCondition','zeros(2,1)', ...
    'Position',[95 210 225 240]);
adicionar_bloco_codigo([bloco '/Lei_Vf_com_boost'], ...
    fullfile(raiz,'codigo_blocos','bloco_vf_lei.m'),[285 35 410 85]);
adicionar_bloco_codigo([bloco '/Gerador_alfa_beta'], ...
    fullfile(raiz,'codigo_blocos','bloco_vf_gerador.m'),[455 35 590 90]);
adicionar_bloco_codigo([bloco '/Clarke_Park_diagnostico'], ...
    fullfile(raiz,'codigo_blocos','bloco_vf_diagnostico.m'),[455 125 610 195]);
add_block('simulink/Sinks/Out1',[bloco '/vab_ref'],'Position',[660 45 690 65]);
add_block('simulink/Sinks/Out1',[bloco '/diag'],'Position',[660 145 690 165],'Port','2');
add_line(bloco,'omega_ref/1','PI_slip_e_angulo/1','autorouting','on');
add_line(bloco,'omega_m/1','PI_slip_e_angulo/2','autorouting','on');
add_line(bloco,'iabc/1','PI_slip_e_angulo/3','autorouting','on');
add_line(bloco,'estado_VF_z1/1','PI_slip_e_angulo/4','autorouting','on');
add_line(bloco,'PI_slip_e_angulo/2','estado_VF_z1/1','autorouting','on');
add_line(bloco,'PI_slip_e_angulo/1','Lei_Vf_com_boost/1','autorouting','on');
add_line(bloco,'Lei_Vf_com_boost/1','Gerador_alfa_beta/1','autorouting','on');
add_line(bloco,'PI_slip_e_angulo/1','Gerador_alfa_beta/2','autorouting','on');
add_line(bloco,'Gerador_alfa_beta/1','vab_ref/1','autorouting','on');
add_line(bloco,'iabc/1','Clarke_Park_diagnostico/1','autorouting','on');
add_line(bloco,'PI_slip_e_angulo/1','Clarke_Park_diagnostico/2','autorouting','on');
add_line(bloco,'Lei_Vf_com_boost/1','Clarke_Park_diagnostico/3','autorouting','on');
add_line(bloco,'Clarke_Park_diagnostico/1','diag/1','autorouting','on');
set_param(bloco,'ZoomFactor','FitSystem');
end
