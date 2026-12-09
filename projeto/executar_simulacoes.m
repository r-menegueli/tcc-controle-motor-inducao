function [R,arquivo] = executar_simulacoes(selecao,Ts_override)
%EXECUTAR_SIMULACOES Executa os mesmos cenarios nos modelos V/f e FOC.
% Exemplos:
%   R = executar_simulacoes({'arrancada','degrau_carga'});
%   R = executar_simulacoes(); % todos os cenarios disponiveis

if nargin < 2, Ts_override = []; end
raiz = fileparts(mfilename('fullpath'));
old = pwd; limpeza = onCleanup(@() cd(old)); cd(raiz);
if isempty(Ts_override)
    P = parametros_tcc();
    assignin('base','TCC_TS_OVERRIDE',[]);
else
    P = parametros_tcc(Ts_override);
    assignin('base','TCC_TS_OVERRIDE',Ts_override);
end
assignin('base','P',P);
C = criar_cenarios(P);
if nargin < 1 || isempty(selecao)
    selecao = fieldnames(C).';
elseif ischar(selecao) || (isstring(selecao) && isscalar(selecao))
    selecao = {char(selecao)};
elseif isstring(selecao)
    selecao = cellstr(selecao);
end
for k = 1:numel(selecao)
    if ~isfield(C,selecao{k})
        error('Cenario inexistente: %s.',selecao{k});
    end
end
if ~exist('modelo_VF.slx','file') || ~exist('modelo_FOC.slx','file')
    criar_todos_modelos();
end
load_system('modelo_VF');
load_system('modelo_FOC');

R = struct();
R.meta.data = datestr(now,31);
R.meta.parametros = P;
R.meta.nomes_sinais = nomes_sinais();
R.meta.cenarios = selecao;
R.cenarios = struct();

for k = 1:numel(selecao)
    nome = selecao{k};
    S = C.(nome);
    assignin('base','entrada_vel',[S.tempo_s S.vel_ref_m_s]);
    assignin('base','entrada_inclinacao',[S.tempo_s S.inclinacao_deg]);
    assignin('base','entrada_torque_extra',[S.tempo_s S.torque_extra_Nm]);
    tf = S.tempo_s(end);
    fprintf('\n[%d/%d] %s (%.1f s)\n',k,numel(selecao),S.descricao,tf);
    R.cenarios.(nome).descricao = S.descricao;
    R.cenarios.(nome).entrada = S;
    for controle = {'VF','FOC'}
        c = controle{1}; mdl = ['modelo_' c];
        fprintf('  Simulando %s... ',c); tic;
        out = sim(mdl,'StopTime',num2str(tf,16), ...
            'ReturnWorkspaceOutputs','on','CaptureErrors','off');
        [tempo,dados] = extrair_simout(out);
        if size(dados,2) ~= numel(R.meta.nomes_sinais)
            error('%s retornou %d colunas; esperadas %d.',mdl,size(dados,2), ...
                numel(R.meta.nomes_sinais));
        end
        R.cenarios.(nome).(c).tempo_s = tempo;
        R.cenarios.(nome).(c).dados = dados;
        fprintf('concluido em %.1f s.\n',toc);
    end
end

if ~exist('resultados','dir'), mkdir('resultados'); end
arquivo = fullfile(raiz,'resultados', ...
    ['resultados_' datestr(now,'yyyymmdd_HHMMSS') '.mat']);
save(arquivo,'R','-v7.3');
fprintf('\nResultados salvos em %s\n',arquivo);
clear limpeza
end

function [t,d] = extrair_simout(out)
try
    ts = out.get('simout');
catch
    ts = out.simout;
end
if isa(ts,'timeseries')
    t = ts.Time(:); d = ts.Data;
elseif isstruct(ts) && isfield(ts,'time')
    t = ts.time(:); d = ts.signals.values;
else
    error('Formato de simout nao reconhecido. Use Timeseries ou Structure With Time.');
end
d = squeeze(d);
if size(d,1) ~= numel(t) && size(d,2) == numel(t)
    d = d.';
end
end
