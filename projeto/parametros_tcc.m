function P = parametros_tcc(Ts_override)
%PARAMETROS_TCC Parametros centralizados da plataforma MIT-veiculo.
% Edite somente este arquivo para alterar motor, veiculo, bateria e controle.
%
% Os valores de referencia e suas origens estao descritos na Tabela 1 do TCC.
% Transmissao, bateria, perdas agregadas e ganhos sao hipoteses declaradas.

P.meta.projeto = 'TCC - MIT em tracao veicular: V/f versus FOC';
P.meta.versao = '1.1';
P.meta.data = '2026-10-28';
P.meta.origem_principal = 'Monografia PFC fornecida pelo autor';
P.meta.parametros_numericos_do_pdf = true;

%% Motor de inducao trifasico - benchmark MathWorks de 50 hp (PROVISORIO)
P.motor.potencia_nominal_W = 37.3e3;
P.motor.tensao_ll_rms_V = 460;
P.motor.frequencia_nominal_Hz = 60;
P.motor.numero_polos = 4;
P.motor.pares_polos = P.motor.numero_polos/2;
P.motor.Rs_Ohm = 0.087;
P.motor.Rr_Ohm = 0.228;       % referido ao estator
P.motor.Lls_H = 0.8e-3;
P.motor.Llr_H = 0.8e-3;
P.motor.Lm_H = 34.7e-3;
P.motor.Ls_H = P.motor.Lls_H + P.motor.Lm_H;
P.motor.Lr_H = P.motor.Llr_H + P.motor.Lm_H;
P.motor.inercia_kgm2 = 1.662;
P.motor.atrito_Nms = 0.10;
P.motor.velocidade_nominal_rpm = 1780;
P.motor.velocidade_nominal_rad_s = P.motor.velocidade_nominal_rpm*2*pi/60;
P.motor.torque_nominal_Nm = P.motor.potencia_nominal_W/P.motor.velocidade_nominal_rad_s;
P.motor.velocidade_max_rad_s = 2*pi*5000/60;
P.motor.fluxo_nominal_Wb = 0.90;
P.motor.temperatura_ref_C = 25;

%% Veiculo - pequeno automovel de referencia MathWorks (PROVISORIO)
P.veiculo.massa_kg = 1100;
P.veiculo.fator_massa_rotacional = 1.04;
P.veiculo.Cd = 0.30;
P.veiculo.area_frontal_m2 = 2.153;
P.veiculo.Crr = 0.013;
P.veiculo.raio_roda_m = 0.30;
P.veiculo.rho_ar_kg_m3 = 1.184;
P.veiculo.g_m_s2 = 9.80665;
P.veiculo.velocidade_max_m_s = 36.11; % 130 km/h, limite de referencia

%% Transmissao de relacao unica (PROVISORIO)
P.transmissao.relacao = 4.10;          % omega_motor/omega_roda
P.transmissao.rendimento = 0.95;

%% Bateria, barramento CC e inversor (PROVISORIO)
P.bateria.tensao_nominal_V = 780;
P.bateria.capacidade_kWh = 50;
P.bateria.SOC_inicial = 0.90;
P.bateria.SOC_minimo = 0.10;
P.bateria.potencia_max_descarga_W = 120e3;
P.bateria.potencia_max_carga_W = 50e3;
P.bateria.potencia_auxiliar_W = 300;
P.bateria.regeneracao_habilitada = true;
% O limite de descarga e verificado no pos-processamento; o modelo nao
% possui barramento CC dinamico nem saturacao fisica de potencia de saida.

P.inversor.Vdc_V = P.bateria.tensao_nominal_V;
P.inversor.indice_modulacao_max = 0.95;
P.inversor.perda_fixa_W = 120;
P.inversor.fracao_perda_conducao = 0.015;
P.inversor.fracao_perda_chaveamento = 0.006;
P.inversor.fracao_perda_nucleo_estimada = 0.012;

%% Simulacao - modelo medio de SVPWM
P.sim.Ts_s = 5e-5;
P.sim.passo_cenario_s = 0.05;
P.sim.tempo_padrao_s = 20;
P.sim.decimacao_log = 20;      % grava a cada 1 ms com Ts=50 us
P.sim.solver = 'FixedStepDiscrete';
P.sim.modelo_inversor = 'SVPWM medio (razoes ciclicas e tensoes medias)';
P.sim.salvar_fig = false;
if nargin >= 1 && ~isempty(Ts_override)
    validateattributes(Ts_override,{'numeric'},{'scalar','real','finite','positive'});
    P.sim.Ts_s = Ts_override;
    P.sim.decimacao_log = max(1,round(1e-3/Ts_override));
end

%% Limites comuns
P.limites.corrente_pico_A = 160;
P.limites.corrente_verificacao_A = 1.25*P.limites.corrente_pico_A;
P.limites.torque_motorizacao_Nm = 240;
P.limites.torque_regenerativo_Nm = -180;
P.limites.frequencia_eletrica_max_Hz = 180;

%% Controle escalar V/f com compensacao de escorregamento
P.vf.Kp_vel = 0.35;
P.vf.Ki_vel = 0.80;
P.vf.Kaw_vel = 5.0;
P.vf.f_escorregamento_max_Hz = 15;
P.vf.voltage_boost_Vpico = 25;
P.vf.f_boost_fim_Hz = 8;
P.vf.tensao_fase_pico_nominal_V = sqrt(2)*P.motor.tensao_ll_rms_V/sqrt(3);
P.vf.V_por_Hz = (P.vf.tensao_fase_pico_nominal_V-P.vf.voltage_boost_Vpico) / ...
    P.motor.frequencia_nominal_Hz;

%% FOC direto orientado pelo fluxo do rotor calculado no modelo, sensoriado
P.foc.Kp_vel = 20.0;
P.foc.Ki_vel = 1.0;
P.foc.Kp_id = 0.70;
P.foc.Ki_id = 40;
P.foc.Kp_iq = 0.70;
P.foc.Ki_iq = 40;
P.foc.Kaw_corrente = 100;
P.foc.corrente_q_max_A = 100;
P.foc.fluxo_min_controle_Wb = 0.08;
P.foc.habilitar_enfraquecimento_campo = true;
P.foc.inicio_enfraquecimento_pu = 0.95; % reserva de tensao para o escorregamento

%% Valores derivados e verificacoes locais
P.derivados.omega_eletrica_nominal_rad_s = 2*pi*P.motor.frequencia_nominal_Hz;
P.derivados.omega_sincrona_mec_rad_s = ...
    P.derivados.omega_eletrica_nominal_rad_s/P.motor.pares_polos;
P.derivados.velocidade_sincrona_rpm = ...
    P.derivados.omega_sincrona_mec_rad_s*60/(2*pi);
P.derivados.escorregamento_nominal = ...
    (P.derivados.velocidade_sincrona_rpm-P.motor.velocidade_nominal_rpm) / ...
    P.derivados.velocidade_sincrona_rpm;
P.derivados.Tr_s = P.motor.Lr_H/P.motor.Rr_Ohm;
P.derivados.sigma = 1-P.motor.Lm_H^2/(P.motor.Ls_H*P.motor.Lr_H);
P.derivados.Lsigma_H = P.derivados.sigma*P.motor.Ls_H;
P.derivados.massa_equivalente_kg = ...
    P.veiculo.fator_massa_rotacional*P.veiculo.massa_kg + ...
    P.motor.inercia_kgm2*(P.transmissao.relacao/P.veiculo.raio_roda_m)^2;
P.derivados.capacidade_Wh = 1000*P.bateria.capacidade_kWh;
P.derivados.Vfase_pico_max_V = P.inversor.indice_modulacao_max* ...
    P.inversor.Vdc_V/sqrt(3);

end
