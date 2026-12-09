function V = validar_resultados(R,salvar_csv)
%VALIDAR_RESULTADOS Verificacoes numericas e fisicas apos simulacao.
% Falhas bloqueiam o pos-processamento; limites nao substituem protecoes de hardware.
if nargin < 2, salvar_csv = false; end
if ischar(R) || (isstring(R) && isscalar(R))
    q = load(char(R),'R'); R = q.R;
end
P = R.meta.parametros;
n = R.meta.nomes_sinais;
id = @(s) find(strcmp(n,s),1);
linhas = {};
cen = fieldnames(R.cenarios);
for k = 1:numel(cen)
    for cc = {'VF','FOC'}
        c = cc{1}; S = R.cenarios.(cen{k}).(c);
        t = S.tempo_s(:); D = S.dados;
        finitos = all(isfinite(t)) && all(isfinite(D(:)));
        linhas(end+1,:) = reg(cen{k},c,'dados_100_porcento_finitos', ...
            double(finitos),1,double(finitos)); %#ok<AGROW>
        monotono = numel(t)>1 && all(diff(t)>0);
        linhas(end+1,:) = reg(cen{k},c,'tempo_estritamente_crescente', ...
            double(monotono),1,double(monotono)); %#ok<AGROW>
        if ~finitos || ~monotono
            continue;
        end
        Vmag = sqrt(D(:,id('Va_V')).^2 + ...
            ((D(:,id('Va_V'))+2*D(:,id('Vb_V')))/sqrt(3)).^2);
        vmax = max(Vmag);
        limV = 1.02*P.derivados.Vfase_pico_max_V;
        linhas(end+1,:) = reg(cen{k},c,'limite_tensao_V', ...
            vmax,limV,double(vmax<=limV)); %#ok<AGROW>

        ip = max(D(:,id('I_pico_inst_A')));
        limI = P.limites.corrente_verificacao_A;
        linhas(end+1,:) = reg(cen{k},c,'envelope_corrente_verificacao_A', ...
            ip,limI,double(ip<=limI)); %#ok<AGROW>

        pb = D(:,id('P_bateria_W'));
        pmax = max(pb); pregen = max(0,-min(pb));
        limDesc = P.bateria.potencia_max_descarga_W;
        limCarga = P.bateria.potencia_max_carga_W;
        linhas(end+1,:) = reg(cen{k},c,'potencia_descarga_dentro_limite_W', ...
            pmax,limDesc,double(pmax<=limDesc*(1+1e-9))); %#ok<AGROW>
        linhas(end+1,:) = reg(cen{k},c,'potencia_carga_dentro_limite_W', ...
            pregen,limCarga,double(pregen<=limCarga*(1+1e-9))); %#ok<AGROW>

        % Residuo independente: diferenciar a velocidade registrada e comparar
        % m_eq*a com as forcas registradas, excluindo o repouso com travamento.
        v = D(:,id('vel_m_s'));
        afd = [NaN; diff(v)./diff(t)];
        mascara = isfinite(afd) & v>=0.10;
        if any(mascara)
            fres = D(mascara,id('F_tracao_N')) - ...
                D(mascara,id('F_rol_N')) - D(mascara,id('F_aero_N')) - ...
                D(mascara,id('F_aclive_N')) - D(mascara,id('F_extra_N')) - ...
                P.derivados.massa_equivalente_kg*afd(mascara);
            baseF = max(100,sqrt(mean(D(mascara,id('F_tracao_N')).^2)));
            erroF = sqrt(mean(fres.^2))/baseF;
        else
            erroF = Inf;
        end
        linhas(end+1,:) = reg(cen{k},c,'balanco_forcas_independente_rel', ...
            erroF,0.05,double(erroF<=0.05)); %#ok<AGROW>

        Wm = D(:,id('W_magnetica_J'));
        dWdt = gradient(Wm,t);
        resP = D(:,id('P_ac_W'))-D(:,id('P_mec_motor_W'))- ...
            D(:,id('P_cu_estator_W'))-D(:,id('P_cu_rotor_W'))-dWdt;
        baseP = max(1000,sqrt(mean(D(:,id('P_ac_W')).^2)));
        erroP = sqrt(mean(resP.^2))/baseP;
        linhas(end+1,:) = reg(cen{k},c,'balanco_motor_rel_RMS', ...
            erroP,0.15,double(erroP<=0.15)); %#ok<AGROW>

        Ecalc = trapz(t,pb)/3600;
        Elog = D(end,id('energia_bateria_Wh'));
        erroE = abs(Ecalc-Elog)/max(1,abs(Elog));
        linhas(end+1,:) = reg(cen{k},c,'integracao_energia_rel', ...
            erroE,0.02,double(erroE<=0.02)); %#ok<AGROW>

        soc = D(:,id('SOC'));
        oksoc = all(soc>=-1e-6 & soc<=1+1e-6);
        linhas(end+1,:) = reg(cen{k},c,'SOC_bruto_entre_0_e_1', ...
            min(soc),1,double(oksoc)); %#ok<AGROW>
    end
end
V = cell2table(linhas,'VariableNames', ...
    {'Cenario','Controle','Teste','Valor','Limite','OK'});
disp(V);
if salvar_csv
    raiz = fileparts(mfilename('fullpath'));
    if ~exist(fullfile(raiz,'resultados'),'dir'), mkdir(fullfile(raiz,'resultados')); end
    writetable(V,fullfile(raiz,'resultados','validacao_fisica.csv'));
end
if any(~V.OK)
    falhas = V(~V.OK,{'Cenario','Controle','Teste','Valor','Limite'});
    disp(falhas);
    error('TCC:ValidationFailed', ...
        'A validacao falhou. Pos-processamento interrompido; consulte validacao_fisica.csv.');
end
end

function r = reg(cen,ctrl,teste,valor,limite,ok)
r = {cen,ctrl,teste,valor,limite,logical(ok)};
end
