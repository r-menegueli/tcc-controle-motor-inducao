function T = run_step_convergence()
%RUN_STEP_CONVERGENCE Refina o passo nos quatro cenarios e dois controles.
root = fileparts(fileparts(mfilename('fullpath')));
old = pwd; cleanup = onCleanup(@() cd(old)); cd(root);
addpath(root);
passos = [2e-4 1e-4 5e-5];
cenarios = {'arrancada','degrau_carga','subida_acentuada','desaceleracao'};
linhas = {};
for k = 1:numel(passos)
    Ts = passos(k);
    assignin('base','TCC_TS_OVERRIDE',Ts);
    criar_todos_modelos();
    [R,arquivo] = executar_simulacoes(cenarios,Ts);
    V = validar_resultados(R,false);
    assert(all(V.OK),'Falha na validacao durante o estudo de convergencia.');
    nomes = R.meta.nomes_sinais;
    id = @(s)find(strcmp(nomes,s),1);
    for j = 1:numel(cenarios)
        nome = cenarios{j};
        for cc = {'VF','FOC'}
            c = cc{1}; S = R.cenarios.(nome).(c); D = S.dados;
            vf = D(end,id('vel_m_s'));
            Ekin = 0.5*R.meta.parametros.derivados.massa_equivalente_kg*vf^2;
            linhas(end+1,:) = {nome,c,Ts,D(end,id('energia_bateria_Wh')), ...
                D(end,id('energia_regenerada_Wh')),D(end,id('distancia_m'))/1000, ...
                vf*3.6,Ekin,max(D(:,id('I_pico_inst_A'))), ...
                max(abs(D(:,id('Te_Nm'))))}; %#ok<AGROW>
        end
    end
    if exist(arquivo,'file'), delete(arquivo); end
end
T = cell2table(linhas,'VariableNames',{'Cenario','Controle','Passo_s', ...
    'EnergiaLiquida_Wh','EnergiaRegenerada_Wh','Distancia_km', ...
    'VelocidadeFinal_kmh','EnergiaCineticaEquivalenteFinal_J', ...
    'CorrentePico_A','TorquePico_Nm'});
ordem = {'arrancada','degrau_carga','subida_acentuada','desaceleracao'};
T.Cenario = categorical(T.Cenario,ordem,ordem,'Ordinal',true);
T = sortrows(T,{'Cenario','Controle','Passo_s'},{'ascend','ascend','descend'});
T.Cenario = cellstr(T.Cenario);

% Record both absolute changes and relative changes; use explicit tolerances.
n = height(T);
T.Comparacao = repmat({'Nao avaliada'},n,1);
T.DeltaEnergiaLiquida_Wh = nan(n,1);
T.VariacaoEnergiaLiquida_pct = nan(n,1);
T.DeltaEnergiaRegenerada_Wh = nan(n,1);
T.VariacaoEnergiaRegenerada_pct = nan(n,1);
T.DeltaDistancia_m = nan(n,1);
T.VariacaoDistancia_pct = nan(n,1);
T.DeltaVelocidadeFinal_kmh = nan(n,1);
T.DeltaEnergiaCineticaFinal_J = nan(n,1);
T.VariacaoCorrentePico_pct = nan(n,1);
T.VariacaoTorquePico_pct = nan(n,1);
T.AtendeEnergiaLiquida = false(n,1);
T.AtendeEnergiaRegenerada = false(n,1);
T.AtendeDistancia = false(n,1);
T.AtendeVelocidadeFinal = false(n,1);
T.AtendeEnergiaCineticaFinal = false(n,1);
T.AtendeCorrentePico = false(n,1);
T.AtendeTorquePico = false(n,1);
T.Convergencia_criterios = false(n,1);
for j = 1:numel(ordem)
    for cc = {'VF','FOC'}
        ids = find(strcmp(T.Cenario,ordem{j}) & strcmp(T.Controle,cc{1}));
        ids = ids(:)';
        for q = 2:numel(ids)
            prev = ids(q-1); cur = ids(q);
            T.Comparacao{cur} = sprintf('%.0f para %.0f us',T.Passo_s(prev)*1e6,T.Passo_s(cur)*1e6);
            de = abs(T.EnergiaLiquida_Wh(cur)-T.EnergiaLiquida_Wh(prev));
            dr = abs(T.EnergiaRegenerada_Wh(cur)-T.EnergiaRegenerada_Wh(prev));
            dd = abs(T.Distancia_km(cur)-T.Distancia_km(prev))*1000;
            dv = abs(T.VelocidadeFinal_kmh(cur)-T.VelocidadeFinal_kmh(prev));
            dk = abs(T.EnergiaCineticaEquivalenteFinal_J(cur)-T.EnergiaCineticaEquivalenteFinal_J(prev));
            pi = pct(T.CorrentePico_A(cur),T.CorrentePico_A(prev));
            pt = pct(T.TorquePico_Nm(cur),T.TorquePico_Nm(prev));
            T.DeltaEnergiaLiquida_Wh(cur)=de;
            T.VariacaoEnergiaLiquida_pct(cur)=pct(T.EnergiaLiquida_Wh(cur),T.EnergiaLiquida_Wh(prev));
            T.DeltaEnergiaRegenerada_Wh(cur)=dr;
            T.VariacaoEnergiaRegenerada_pct(cur)=pct(T.EnergiaRegenerada_Wh(cur),T.EnergiaRegenerada_Wh(prev));
            T.DeltaDistancia_m(cur)=dd;
            T.VariacaoDistancia_pct(cur)=pct(T.Distancia_km(cur),T.Distancia_km(prev));
            T.DeltaVelocidadeFinal_kmh(cur)=dv;
            T.DeltaEnergiaCineticaFinal_J(cur)=dk;
            T.VariacaoCorrentePico_pct(cur)=pi;
            T.VariacaoTorquePico_pct(cur)=pt;
            T.AtendeEnergiaLiquida(cur)=T.VariacaoEnergiaLiquida_pct(cur)<=2;
            % The 0.10 Wh floor prevents a tiny recovered-energy endpoint from
            % failing only because its relative percentage is ill-conditioned.
            limRegen=max(0.02*max(abs(T.EnergiaRegenerada_Wh(cur)),abs(T.EnergiaRegenerada_Wh(prev))),0.10);
            T.AtendeEnergiaRegenerada(cur)=dr<=limRegen;
            T.AtendeDistancia(cur)=T.VariacaoDistancia_pct(cur)<=0.1;
            T.AtendeVelocidadeFinal(cur)=dv<=0.1;
            % For kinetic energy, use 2% with a 0.10 J floor near standstill.
            limK=max(0.02*max(abs(T.EnergiaCineticaEquivalenteFinal_J(cur)),abs(T.EnergiaCineticaEquivalenteFinal_J(prev))),0.10);
            T.AtendeEnergiaCineticaFinal(cur)=dk<=limK;
            T.AtendeCorrentePico(cur)=pi<=2;
            T.AtendeTorquePico(cur)=pt<=2;
            T.Convergencia_criterios(cur)=all([T.AtendeEnergiaLiquida(cur), ...
                T.AtendeEnergiaRegenerada(cur),T.AtendeDistancia(cur), ...
                T.AtendeVelocidadeFinal(cur),T.AtendeEnergiaCineticaFinal(cur), ...
                T.AtendeCorrentePico(cur),T.AtendeTorquePico(cur)]);
            if T.Convergencia_criterios(cur), T.Comparacao{cur}=[T.Comparacao{cur} ' - atende']; ...
            else, T.Comparacao{cur}=[T.Comparacao{cur} ' - nao atende']; end
        end
    end
end
writetable(T,fullfile(root,'resultados','convergencia_passo.csv'));
disp(T);
clear cleanup
end

function x = pct(a,b)
x = 100*abs(a-b)/max([abs(a),abs(b),1e-9]);
end

