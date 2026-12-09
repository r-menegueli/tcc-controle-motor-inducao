function gerar_figuras_sintese()
%GERAR_FIGURAS_SINTESE Regenera a arquitetura e a síntese comparativa do TCC.
raiz=fileparts(mfilename('fullpath')); dirfig=fullfile(raiz,'figuras');
if ~exist(dirfig,'dir'), mkdir(dirfig); end

% Architecture: control distinctions, shared plant, battery, and feedback.
f=figure('Color','w','Position',[80 80 1800 900]);
annotation(f,'textbox',[.02 .88 .96 .07],'String', ...
    'PLATAFORMA COMPUTACIONAL E FLUXOS DE SINAL E ENERGIA', ...
    'EdgeColor','none','FontSize',18,'FontWeight','bold', ...
    'HorizontalAlignment','center','Interpreter','none','Color',[.10 .12 .15]);
drawbox(f,[.03 .60 .14 .18],'Perfil e referência', ...
    {'v* do veículo','inclinação e carga'},'blue');
drawbox(f,[.21 .70 .18 .16],'Controle V/f', ...
    {'PI de velocidade','compensação de escorregamento','referência 160 A indireta','anti-windup'},'blue');
drawbox(f,[.21 .39 .18 .21],'FOC direto idealizado', ...
    {'PI de velocidade e malhas Id/Iq','iq*: ±100 A; T*: −180/+240 N·m','anti-windup','usa fluxo do modelo do MIT'},'blue');
drawbox(f,[.45 .58 .15 .19],'Inversor VSI', ...
    {'SVPWM médio','sem chaveamento explícito','um controle por execução'},'gray');
drawbox(f,[.65 .58 .16 .19],'Motor de indução', ...
    {'Modelo dinâmico αβ','fluxo interno do MIT'},'gray');
drawbox(f,[.85 .58 .13 .19],'Transmissão e veículo', ...
    {'relação única','dinâmica longitudinal'},'gray');
drawbox(f,[.45 .18 .15 .14],'Bateria e barramento CC', ...
    {'Vcc constante','regeneração limitada a 50 kW','descarga 120 kW: gate pós-simulação'},'green');
arrow(f,[.17 .21],[.69 .78]);
arrow(f,[.17 .21],[.65 .49]);
arrow(f,[.39 .45],[.78 .68]);
arrow(f,[.39 .45],[.48 .65]);
arrow(f,[.60 .65],[.675 .675]);
arrow(f,[.81 .85],[.675 .675]);
annotation(f,'doublearrow',[.525 .525],[.32 .58],'LineWidth',1.8,'Color',[.17 .43 .30]);
annotation(f,'textbox',[.47 .34 .12 .05],'String','energia no barramento', ...
    'EdgeColor','none','FontSize',9,'HorizontalAlignment','center','Interpreter','none','Color',[.10 .12 .15]);
% Vehicle speed feedback routed below the power chain.
line(f,[.915 .915],[.58 .10]);
line(f,[.16 .41],[.10 .10]);
line(f,[.16 .16],[.10 .70]);
arrow(f,[.16 .21],[.70 .70]);
line(f,[.41 .41],[.10 .39]);
arrow(f,[.41 .39],[.49 .49]);
annotation(f,'textbox',[.47 .075 .34 .045],'String','velocidade medida realimenta as malhas externas', ...
    'EdgeColor','none','FontSize',10,'HorizontalAlignment','center','Interpreter','none','Color',[.10 .12 .15]);
% Ideal rotor-flux feedback from the motor model to the FOC.
annotation(f,'arrow',[.65 .39],[.54 .53],'LineWidth',1.6,'LineStyle','--','Color',[.38 .28 .60]);
annotation(f,'textbox',[.43 .515 .19 .045],'String','fluxo do próprio modelo', ...
    'EdgeColor','none','FontSize',9,'HorizontalAlignment','center','Interpreter','none','Color',[.10 .12 .15]);
exportgraphics(f,fullfile(dirfig,'arquitetura_controles.png'),'Resolution',220);
close(f);

% Signed reductions: negative bars mean the FOC result was worse.
T=readtable(fullfile(raiz,'resultados','resumo_comparativo.csv'));
names={'arrancada','degrau_carga','subida_acentuada','desaceleracao'};
labels={'Arrancada','Degrau','Subida 8°','Desaceleração'};
metric={'EnergiaLiquida_Wh','CorrentePico_A','TorquePico_Nm','ErroRMS_kmh'};
titles={'Redução da energia líquida','Redução da corrente de pico', ...
    'Redução do torque de pico','Redução do erro RMS de velocidade'};
f=figure('Color','w','Position',[80 80 1450 920]);
tl=tiledlayout(f,2,2,'TileSpacing','compact','Padding','compact');
for k=1:4
    vals=zeros(1,4);
    for j=1:4
        vf=T(strcmp(T.Cenario,names{j}) & strcmp(T.Controle,'VF'),:);
        foc=T(strcmp(T.Cenario,names{j}) & strcmp(T.Controle,'FOC'),:);
        vals(j)=100*(1-foc.(metric{k})/vf.(metric{k}));
    end
    ax=nexttile(tl); b=bar(ax,vals,0.62,'FaceColor','flat');
    c=repmat([.18 .48 .65],4,1); c(vals<0,:)=repmat([.78 .29 .25],sum(vals<0),1); b.CData=c;
    yline(ax,0,'Color',[.25 .25 .25],'LineWidth',1); grid(ax,'on'); box(ax,'off');
    ax.XTick=1:4; ax.XTickLabel=labels; ax.FontSize=10; ax.TickLabelInterpreter='none';
    ax.Color='w'; ax.XColor=[.15 .17 .20]; ax.YColor=[.15 .17 .20];
    ax.GridColor=[.82 .84 .86]; ax.GridAlpha=1;
    title(ax,titles{k},'FontWeight','bold','Color',[.10 .12 .15]); ylabel(ax,'Variação (%)','Color',[.10 .12 .15]);
    ylim(ax,[min(-5,min(vals)-4),max(5,max(vals)+4)]);
    for j=1:4
        if vals(j)>=0, dy=1.2; va='bottom'; else, dy=-1.2; va='top'; end
        text(ax,j,vals(j)+dy,sprintf('%+.2f%%',vals(j)), ...
            'HorizontalAlignment','center','VerticalAlignment',va,'FontSize',9,'Clipping','off','Color',[.10 .12 .15]);
    end
end
title(tl,'Variação do FOC em relação ao V/f na configuração simulada', ...
    'FontSize',16,'FontWeight','bold','Color',[.10 .12 .15]);
exportgraphics(f,fullfile(dirfig,'sintese_comparativa.png'),'Resolution',220);
close(f);
end

function drawbox(f,pos,heading,body,kind)
colors=struct('blue',[.88 .93 .97],'gray',[.94 .95 .96],'green',[.90 .95 .90]);
bodyLines=body;
annotation(f,'textbox',pos,'String',[{heading},bodyLines],'FitBoxToText','off', ...
    'BackgroundColor',colors.(kind),'EdgeColor',[.25 .35 .45],'LineWidth',1.5, ...
    'FontSize',10,'HorizontalAlignment','center','VerticalAlignment','middle', ...
    'Interpreter','none','Margin',10,'Color',[.10 .12 .15]);
end
function arrow(f,x,y)
annotation(f,'arrow',x,y,'LineWidth',1.8,'Color',[.20 .30 .40]);
end
function line(f,x,y)
annotation(f,'line',x,y,'LineWidth',1.5,'Color',[.30 .37 .43]);
end





