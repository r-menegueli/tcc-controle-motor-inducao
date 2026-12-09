function adicionar_bloco_codigo(destino,arquivo,posicao)
%ADICIONAR_BLOCO_CODIGO Adiciona MATLAB Function e carrega o codigo fonte.
add_block('simulink/User-Defined Functions/MATLAB Function',destino, ...
    'Position',posicao);
bd = get_param(bdroot(destino),'Object');
chart = find(bd,'-isa','Stateflow.EMChart','Path',destino);
if isempty(chart)
    chart = find(sfroot,'-isa','Stateflow.EMChart','Path',destino);
end
if isempty(chart)
    error('Nao foi possivel acessar o MATLAB Function block %s.',destino);
end
chart.Script = fileread(arquivo);
chart.Description = ['Codigo-fonte: ' arquivo];
if contains(chart.Script,'P.')
    dp=find(chart,'-isa','Stateflow.Data','Name','P');
    if isempty(dp), dp=Stateflow.Data(chart); dp.Name='P'; end
    dp(1).Scope='Parameter';
    dp(1).Tunable=false; % estruturas so sao aceitas como parametros nao ajustaveis
end
[~,nome] = fileparts(arquivo);
especificar_tamanhos(chart,nome);
end

function especificar_tamanhos(chart,nome)
% R2026a mantem -1 (herdado) em blocos criados pela API; declarar as
% dimensoes evita ambiguidades de propagacao atraves de Demux/feedback.
switch nome
    case 'bloco_vf_dinamica'
        spec={'omega_ref','1';'omega_m','1';'iabc','[3 1]';'estado','[2 1]'; ...
            'x','[6 1]';'estado_next','[2 1]'};
    case 'bloco_vf_lei'
        spec={'xvf','[6 1]';'Vpk','1'};
    case 'bloco_vf_gerador'
        spec={'Vpk','1';'xvf','[6 1]';'vab','[2 1]'};
    case 'bloco_vf_diagnostico'
        spec={'iabc','[3 1]';'xvf','[6 1]';'Vpk','1';'diag','[12 1]'};
    case 'bloco_foc_clarke'
        spec={'iabc','[3 1]';'iab','[2 1]'};
    case 'bloco_foc_referencia_fluxo'
        spec={'omega_m','1';'ref','[2 1]'};
    case 'bloco_foc_pi_velocidade'
        spec={'omega_ref','1';'omega_m','1';'ref_fluxo','[2 1]';'xi','1'; ...
            'sp','[3 1]';'xi_next','1'};
    case 'bloco_foc_fluxo_direto'
        spec={'iab','[2 1]';'omega_m','1';'sp','[3 1]';'psi_r_ab','[2 1]'; ...
            'est','[6 1]'};
    case 'bloco_foc_pi_correntes'
        spec={'ref_fluxo','[2 1]';'sp','[3 1]';'est','[6 1]';'omega_m','1'; ...
            'estado','[2 1]';'vab','[2 1]';'diag','[12 1]';'estado_next','[2 1]'};
    case 'bloco_svpwm_vsi'
        spec={'vab_ref','[2 1]';'vab','[2 1]';'vabc','[3 1]';'duty','[3 1]';'mi','1'};
    case 'bloco_mit_fluxos'
        spec={'vab','[2 1]';'omega_m','1';'estado','[4 1]'; ...
            'mit','[13 1]';'estado_next','[4 1]'};
    case 'bloco_dinamica_veicular'
        spec={'Te','1';'inclinacao_rad','1';'torque_extra','1';'estado','[2 1]'; ...
            'veh','[14 1]';'estado_next','[2 1]'};
    case 'bloco_potencias'
        spec={'vab','[2 1]';'mit','[13 1]';'veh','[14 1]';'pot','[13 1]'};
    case 'bloco_energia_bateria'
        spec={'Pbat','1';'estado','[3 1]';'en','[4 1]';'estado_next','[3 1]'};
    case 'bloco_escorregamento'
        spec={'diag','[12 1]';'omega_m','1';'y','[2 1]'};
    otherwise
        spec=cell(0,2);
end
for k=1:size(spec,1)
    d=find(chart,'-isa','Stateflow.Data','Name',spec{k,1});
    if ~isempty(d), d(1).Props.Array.Size=spec{k,2}; end
end
end
