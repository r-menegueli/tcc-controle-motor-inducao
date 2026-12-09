function S = importar_ciclo_padronizado(arquivo,unidade_velocidade,dt)
%IMPORTAR_CICLO_PADRONIZADO Importa CSV/MAT com tempo e velocidade.
% CSV: coluna 1 tempo [s], coluna 2 velocidade, coluna 3 inclinacao [graus]
% opcional. MAT: primeira matriz numerica com o mesmo formato.
if nargin < 2 || isempty(unidade_velocidade), unidade_velocidade = 'km/h'; end
if nargin < 3 || isempty(dt), dt = 0.05; end
[~,nome,ext] = fileparts(arquivo);
if strcmpi(ext,'.mat')
    q = load(arquivo);
    f = fieldnames(q);
    M = [];
    for k = 1:numel(f)
        if isnumeric(q.(f{k})) && size(q.(f{k}),2) >= 2
            M = q.(f{k}); break;
        end
    end
    if isempty(M), error('Nenhuma matriz numerica com duas colunas em %s.',arquivo); end
else
    try
        M = readmatrix(arquivo);
    catch
        M = dlmread(arquivo,',');
    end
end
M = M(all(isfinite(M(:,1:2)),2),:);
if any(diff(M(:,1)) <= 0), error('O tempo do ciclo deve ser estritamente crescente.'); end
switch lower(strrep(unidade_velocidade,' ',''))
    case {'km/h','kmh'}, fator = 1/3.6;
    case {'mph'}, fator = 0.44704;
    case {'m/s','mps'}, fator = 1;
    otherwise, error('Unidade de velocidade nao reconhecida: %s.',unidade_velocidade);
end
tq = (M(1,1):dt:M(end,1)).';
S.descricao = ['Ciclo padronizado importado: ' nome];
S.padrao_oficial = true;
S.tempo_s = tq;
S.vel_ref_m_s = interp1(M(:,1),M(:,2)*fator,tq,'linear');
if size(M,2) >= 3
    S.inclinacao_deg = interp1(M(:,1),M(:,3),tq,'previous');
else
    S.inclinacao_deg = zeros(size(tq));
end
S.torque_extra_Nm = zeros(size(tq));
end
