function [T,relatorio] = analisar_resultados(R,gerar_figuras)
%ANALISAR_RESULTADOS Metricas, tabelas e graficos comparativos V/f x FOC.
if nargin < 2, gerar_figuras = true; end
if ischar(R) || (isstring(R) && isscalar(R))
    q = load(char(R),'R'); R = q.R;
end
raiz = fileparts(mfilename('fullpath'));
dirres = fullfile(raiz,'resultados'); dirfig = fullfile(raiz,'figuras');
if ~exist(dirres,'dir'), mkdir(dirres); end
if ~exist(dirfig,'dir'), mkdir(dirfig); end
P = R.meta.parametros;
nomes = R.meta.nomes_sinais;
linhas = {};
cenarios = fieldnames(R.cenarios);
for k = 1:numel(cenarios)
    nome = cenarios{k};
    for cc = {'VF','FOC'}
        c = cc{1};
        M = metricas(R.cenarios.(nome).(c),nomes,P);
        linhas(end+1,:) = {nome,c,M.energia_liquida_Wh,M.energia_descarga_Wh, ...
            M.energia_regen_Wh,M.indice_motorizacao_pct,M.erro_medio_kmh, ...
            M.erro_rms_kmh,M.corrente_pico_A,M.torque_pico_Nm, ...
            M.perdas_Wh,M.distancia_km,M.Wh_km,M.autonomia_km, ...
            M.velocidade_final_kmh,M.energia_cinetica_equivalente_final_J}; %#ok<AGROW>
    end
    if gerar_figuras
        graficos_cenario(nome,R.cenarios.(nome),nomes,dirfig,P);
    end
end
T = cell2table(linhas,'VariableNames',{ ...
    'Cenario','Controle','EnergiaLiquida_Wh','EnergiaDescarga_Wh', ...
    'EnergiaRegenerada_Wh','IndiceMotorizacao_pct','ErroMedio_kmh', ...
    'ErroRMS_kmh','CorrentePico_A','TorquePico_Nm','Perdas_Wh', ...
    'Distancia_km','Wh_km','AutonomiaTeorica_km','VelocidadeFinal_kmh', ...
    'EnergiaCineticaEquivalenteFinal_J'});
writetable(T,fullfile(dirres,'resumo_comparativo.csv'));
relatorio = fullfile(dirres,'resumo_comparativo.md');
escrever_markdown(relatorio,T,P);
disp(T);
fprintf('Tabela: %s\nRelatorio: %s\n',fullfile(dirres,'resumo_comparativo.csv'),relatorio);
end

function M = metricas(S,n,P)
t = S.tempo_s; D = S.dados; id = @(s) find(strcmp(n,s),1);
vref = D(:,id('vel_ref_m_s')); v = D(:,id('vel_m_s'));
erro = (vref-v)*3.6;
M.erro_medio_kmh = mean(abs(erro));
M.erro_rms_kmh = sqrt(mean(erro.^2));
M.corrente_pico_A = max(D(:,id('I_pico_inst_A')));
M.torque_pico_Nm = max(abs(D(:,id('Te_Nm'))));
M.energia_liquida_Wh = D(end,id('energia_bateria_Wh'));
M.energia_regen_Wh = D(end,id('energia_regenerada_Wh'));
M.energia_descarga_Wh = D(end,id('energia_descarga_Wh'));
M.perdas_Wh = trapz(t,max(D(:,id('P_perdas_total_W')),0))/3600;
M.distancia_km = D(end,id('distancia_m'))/1000;
if M.distancia_km > 0.05
    M.Wh_km = M.energia_liquida_Wh/M.distancia_km;
else
    M.Wh_km = NaN;
end
cap_util = P.bateria.capacidade_kWh*1000* ...
    (P.bateria.SOC_inicial-P.bateria.SOC_minimo);
M.autonomia_km = cap_util/M.Wh_km;
Ein = trapz(t,max(D(:,id('P_bateria_W')),0));
Eout = trapz(t,max(D(:,id('P_mec_motor_W')),0));
M.indice_motorizacao_pct = 100*Eout/max(Ein,1);
M.velocidade_final_kmh = v(end)*3.6;
M.energia_cinetica_equivalente_final_J = ...
    0.5*P.derivados.massa_equivalente_kg*v(end)^2;
end

function graficos_cenario(nome,S,n,dirfig,P)
id = @(s) find(strcmp(n,s),1);
A=S.VF; B=S.FOC; tA=A.tempo_s; tB=B.tempo_s; DA=A.dados; DB=B.dados;

f=figure('Visible','off','Color','w','Name',[nome ' dinamica']);
tl=tiledlayout(3,2,'TileSpacing','compact','Padding','compact');
ax=nexttile; plot(ax,tA,DA(:,id('vel_ref_m_s'))*3.6,'k--',tA,DA(:,id('vel_m_s'))*3.6,'b',tB,DB(:,id('vel_m_s'))*3.6,'r'); grid(ax,'on'); ylabel(ax,'km/h'); title(ax,'Velocidade'); legend(ax,'Ref.','V/f','FOC','Location','best');
ax=nexttile; par(ax,tA,(DA(:,id('vel_ref_m_s'))-DA(:,id('vel_m_s')))*3.6,tB,(DB(:,id('vel_ref_m_s'))-DB(:,id('vel_m_s')))*3.6); ylabel(ax,'km/h'); title(ax,'Erro de velocidade');
ax=nexttile; par(ax,tA,DA(:,id('Te_Nm')),tB,DB(:,id('Te_Nm'))); ylabel(ax,'N m'); title(ax,'Torque eletromagnetico');
ax=nexttile; par(ax,tA,DA(:,id('Tload_Nm')),tB,DB(:,id('Tload_Nm'))); ylabel(ax,'N m'); title(ax,'Torque resistente refletido');
ax=nexttile; par(ax,tA,DA(:,id('I_rms_A')),tB,DB(:,id('I_rms_A'))); ylabel(ax,'A'); title(ax,'Corrente RMS'); xlabel(ax,'Tempo (s)');
ax=nexttile; plot(ax,tA,DA(:,id('inclinacao_deg')),'k','LineWidth',1.1); grid(ax,'on'); ylabel(ax,'graus'); title(ax,'Inclinacao da pista'); xlabel(ax,'Tempo (s)');
h=title(tl,['Dinamica - ' strrep(nome,'_',' ')]); h.Color=[0.08 0.08 0.08]; h.FontWeight='bold'; h.FontSize=13;
salvar_fig(f,fullfile(dirfig,[nome '_dinamica.png']),P); close(f);

f=figure('Visible','off','Color','w','Name',[nome ' energia']);
tl=tiledlayout(3,2,'TileSpacing','compact','Padding','compact');
ax=nexttile; par(ax,tA,DA(:,id('P_bateria_W'))/1000,tB,DB(:,id('P_bateria_W'))/1000); ylabel(ax,'kW'); title(ax,'Potencia da bateria');
ax=nexttile; par(ax,tA,DA(:,id('P_mec_motor_W'))/1000,tB,DB(:,id('P_mec_motor_W'))/1000); ylabel(ax,'kW'); title(ax,'Potencia mecanica');
ax=nexttile; par(ax,tA,100*DA(:,id('eficiencia_inst')),tB,100*DB(:,id('eficiencia_inst'))); ylabel(ax,'%'); ylim(ax,[0 105]); title(ax,'Razao instantanea nos trechos ativos');
ax=nexttile; par(ax,tA,DA(:,id('energia_bateria_Wh')),tB,DB(:,id('energia_bateria_Wh'))); ylabel(ax,'Wh'); title(ax,'Energia liquida acumulada');
ax=nexttile; par(ax,tA,DA(:,id('P_perdas_total_W'))/1000,tB,DB(:,id('P_perdas_total_W'))/1000); ylabel(ax,'kW'); title(ax,'Perdas totais estimadas'); xlabel(ax,'Tempo (s)');
ax=nexttile; par(ax,tA,100*DA(:,id('SOC')),tB,100*DB(:,id('SOC'))); ylabel(ax,'%'); title(ax,'Estado de carga'); xlabel(ax,'Tempo (s)');
h=title(tl,['Energia - ' strrep(nome,'_',' ')]); h.Color=[0.08 0.08 0.08]; h.FontWeight='bold'; h.FontSize=13;
salvar_fig(f,fullfile(dirfig,[nome '_energia.png']),P); close(f);

f=figure('Visible','off','Color','w','Name',[nome ' percurso']);
tl=tiledlayout(2,2,'TileSpacing','compact','Padding','compact');
dA=DA(:,id('distancia_m'))/1000; dB=DB(:,id('distancia_m'))/1000;
ax=nexttile; plot(ax,dA,DA(:,id('vel_m_s'))*3.6,'b',dB,DB(:,id('vel_m_s'))*3.6,'r'); grid(ax,'on'); xlabel(ax,'Distancia (km)'); ylabel(ax,'km/h'); title(ax,'Velocidade x distancia'); legend(ax,'V/f','FOC');
ax=nexttile; plot(ax,dA,DA(:,id('energia_bateria_Wh')),'b',dB,DB(:,id('energia_bateria_Wh')),'r'); grid(ax,'on'); xlabel(ax,'Distancia (km)'); ylabel(ax,'Wh'); title(ax,'Consumo acumulado x distancia');
ax=nexttile; par(ax,tA,DA(:,id('F_tracao_N')),tB,DB(:,id('F_tracao_N'))); ylabel(ax,'N'); xlabel(ax,'Tempo (s)'); title(ax,'Forca de tracao');
ax=nexttile; par(ax,tA,DA(:,id('escorregamento')),tB,DB(:,id('escorregamento'))); ylabel(ax,'pu'); xlabel(ax,'Tempo (s)'); title(ax,'Escorregamento');
h=title(tl,['Percurso - ' strrep(nome,'_',' ')]); h.Color=[0.08 0.08 0.08]; h.FontWeight='bold'; h.FontSize=13;
salvar_fig(f,fullfile(dirfig,[nome '_percurso.png']),P); close(f);

f=figure('Visible','off','Color','w','Name',[nome ' FOC']);
tl=tiledlayout(2,2,'TileSpacing','compact','Padding','compact');
ax=nexttile; plot(ax,tB,DB(:,id('Id_A')),'b',tB,DB(:,id('Id_ref_A')),'k--'); grid(ax,'on'); ylabel(ax,'A'); title(ax,'Malha Id'); legend(ax,'Id','Id*');
ax=nexttile; plot(ax,tB,DB(:,id('Iq_A')),'r',tB,DB(:,id('Iq_ref_A')),'k--'); grid(ax,'on'); ylabel(ax,'A'); title(ax,'Malha Iq'); legend(ax,'Iq','Iq*');
ax=nexttile; plot(ax,tB,DB(:,id('fluxo_rotor_controlador_Wb')),'m',tB,DB(:,id('fluxo_rotor_modelo_Wb')),'k--'); grid(ax,'on'); ylabel(ax,'Wb'); xlabel(ax,'Tempo (s)'); title(ax,'Fluxo rotorico'); legend(ax,'Sinal usado pelo FOC','Estado do modelo MIT');
ax=nexttile; plot(ax,tB,DB(:,id('erro_Id_A')),'b',tB,DB(:,id('erro_Iq_A')),'r'); grid(ax,'on'); ylabel(ax,'A'); xlabel(ax,'Tempo (s)'); title(ax,'Erros dos PIs de corrente'); legend(ax,'e Id','e Iq');
h=title(tl,['FOC - ' strrep(nome,'_',' ')]); h.Color=[0.08 0.08 0.08]; h.FontWeight='bold'; h.FontSize=13;
salvar_fig(f,fullfile(dirfig,[nome '_foc.png']),P); close(f);
end

function par(ax,t1,y1,t2,y2)
plot(ax,t1,y1,'b',t2,y2,'r','LineWidth',1.0); grid(ax,'on'); legend(ax,'V/f','FOC','Location','best');
end

function salvar_fig(f,arquivo,P)
% Exportacao independente do tema escuro configurado no MATLAB.
set(f,'Color','w','InvertHardcopy','off');
axs=findall(f,'Type','axes');
for k=1:numel(axs)
    set(axs(k),'Color','w','XColor',[0.10 0.10 0.10], ...
        'YColor',[0.10 0.10 0.10],'GridColor',[0.55 0.55 0.55], ...
        'GridAlpha',0.25,'FontSize',10,'LineWidth',0.8);
    axs(k).Title.Color=[0.08 0.08 0.08];
    axs(k).XLabel.Color=[0.08 0.08 0.08];
    axs(k).YLabel.Color=[0.08 0.08 0.08];
end
texts=findall(f,'Type','text');
if ~isempty(texts), set(texts,'Color',[0.08 0.08 0.08]); end
legends=findall(f,'Type','legend');
if ~isempty(legends)
    set(legends,'TextColor',[0.08 0.08 0.08],'Color','w', ...
        'EdgeColor',[0.45 0.45 0.45]);
end
try
    exportgraphics(f,arquivo,'Resolution',220);
catch
    print(f,arquivo,'-dpng','-r220');
end
if P.sim.salvar_fig
    try, savefig(f,strrep(arquivo,'.png','.fig')); catch, end
end
end

function escrever_markdown(arquivo,T,P)
fid=fopen(arquivo,'w'); if fid<0, return; end
cl=onCleanup(@() fclose(fid));
fprintf(fid,'# Resumo comparativo V/f versus FOC\n\n');
fprintf(fid,['O indice de motorizacao e a razao entre a energia mecanica positiva no eixo ' ...
    'e a energia positiva retirada da bateria; nao e uma eficiencia regenerativa. ' ...
    'Wh/km usa a distancia efetivamente percorrida por cada controlador.\n\n']);
fprintf(fid,['| Cenario | Controle | E liquida (Wh) | E regenerada (Wh) | Distancia (km) | ' ...
    'Wh/km | v final (km/h) | E cinetica final (J) | Indice motorizacao (%%) | ' ...
    'Erro RMS (km/h) | I pico (A) | T pico (N m) |\n']);
fprintf(fid,'|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|\n');
for k=1:height(T)
    fprintf(fid,'| %s | %s | %.2f | %.2f | %.3f | %.2f | %.2f | %.2f | %.2f | %.2f | %.2f | %.2f |\n', ...
        T.Cenario{k},T.Controle{k},T.EnergiaLiquida_Wh(k), ...
        T.EnergiaRegenerada_Wh(k),T.Distancia_km(k),T.Wh_km(k), ...
        T.VelocidadeFinal_kmh(k),T.EnergiaCineticaEquivalenteFinal_J(k), ...
        T.IndiceMotorizacao_pct(k),T.ErroRMS_kmh(k), ...
        T.CorrentePico_A(k),T.TorquePico_Nm(k));
end
fprintf(fid,'\nCapacidade nominal da bateria: %.1f kWh; faixa de SOC usada na autonomia: %.0f%% a %.0f%%.\n', ...
    P.bateria.capacidade_kWh,100*P.bateria.SOC_inicial,100*P.bateria.SOC_minimo);
clear cl
end
