function rel = verificar_projeto(executar_compilacao)
%VERIFICAR_PROJETO Auditoria de arquivos, parametros e compilacao opcional.
if nargin < 1, executar_compilacao = false; end
raiz = fileparts(mfilename('fullpath'));
obrig = {'parametros_tcc.m','criar_cenarios.m','construir_modelo_tcc.m', ...
    'criar_modelo_vf.m','criar_modelo_foc.m','executar_simulacoes.m', ...
    'analisar_resultados.m','validar_resultados.m','README.md'};
ausentes = {};
for k=1:numel(obrig)
    if ~exist(fullfile(raiz,obrig{k}),'file'), ausentes{end+1}=obrig{k}; end %#ok<AGROW>
end
P = parametros_tcc();
testes = {};
testes(end+1,:) = reg('Arquivos obrigatorios',isempty(ausentes),strjoin(ausentes,', '));
D = P.motor.Ls_H*P.motor.Lr_H-P.motor.Lm_H^2;
testes(end+1,:) = reg('Matriz de indutancias positiva',D>0,sprintf('D=%.4g',D));
testes(end+1,:) = reg('Passo menor que 1/80 do periodo nominal', ...
    P.sim.Ts_s < 1/(80*P.motor.frequencia_nominal_Hz),sprintf('Ts=%g s',P.sim.Ts_s));
testes(end+1,:) = reg('Barramento suporta tensao nominal de fase', ...
    P.derivados.Vfase_pico_max_V>=P.vf.tensao_fase_pico_nominal_V, ...
    sprintf('Vmax=%.1f V, Vnom=%.1f V',P.derivados.Vfase_pico_max_V,P.vf.tensao_fase_pico_nominal_V));
testes(end+1,:) = reg('Escorregamento nominal plausivel', ...
    P.derivados.escorregamento_nominal>0 && P.derivados.escorregamento_nominal<0.10, ...
    sprintf('snom=%.4f',P.derivados.escorregamento_nominal));
testes(end+1,:) = reg('SOC inicial valido', ...
    P.bateria.SOC_inicial>P.bateria.SOC_minimo && P.bateria.SOC_inicial<=1, ...
    sprintf('SOC0=%.2f',P.bateria.SOC_inicial));
testes(end+1,:) = reg('56 nomes de sinais',numel(nomes_sinais())==56, ...
    sprintf('n=%d',numel(nomes_sinais())));

if executar_compilacao
    try
        criar_todos_modelos();
        set_param('modelo_VF','SimulationCommand','update');
        set_param('modelo_FOC','SimulationCommand','update');
        ok=true; msg='modelos compilados';
    catch ME
        ok=false; msg=ME.getReport('basic','hyperlinks','off');
    end
    testes(end+1,:) = reg('Compilacao Simulink',ok,msg);
else
    testes(end+1,:) = {'Compilacao Simulink','NAO_EXECUTADO', ...
        'Compilacao nao solicitada; execute verificar_projeto(true).'};
end
rel = cell2table(testes,'VariableNames',{'Verificacao','Status','Detalhe'});
disp(rel);
if any(strcmp(rel.Status,'FALHA'))
    error('O projeto falhou em uma ou mais verificacoes. Consulte a tabela acima.');
end
end

function r = reg(nome,ok,detalhe)
if ok, status='APROVADO'; else, status='FALHA'; end
r={nome,status,detalhe};
end
