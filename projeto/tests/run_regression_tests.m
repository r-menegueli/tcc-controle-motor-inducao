function T = run_regression_tests()
%RUN_REGRESSION_TESTS Testes focados dos blocos fisicos e gates de validacao.
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);
addpath(genpath(fullfile(root,'codigo_blocos')));
P = parametros_tcc();
casos = {};

% As perdas da transmissao permanecem positivas nos dois sentidos.
estado = [10;0];
[vehM,~] = bloco_dinamica_veicular(200,0,0,estado,P);
[vehR,~] = bloco_dinamica_veicular(-120,0,0,estado,P);
assert(vehM(12)>0 && vehR(12)>0,'Perda da transmissao deve ser positiva em motorizacao e regeneracao.');
casos(end+1,:) = {'Perda da transmissao nos dois sentidos','APROVADO'}; %#ok<AGROW>

omega = vehM(2);
assert(abs(vehM(14)-P.motor.atrito_Nms*omega^2)<1e-9, ...
    'Perda por atrito viscoso deve ser contabilizada separadamente.');
casos(end+1,:) = {'Perda por atrito viscoso separada','APROVADO'}; %#ok<AGROW>

% Clarke/Park, reconstrucao abc e potencia instantanea devem ser coerentes.
theta=0.37;
iabc=[3.2;-1.1;-2.1]; vabc=[120;-35;-85];
iab=bloco_foc_clarke(iabc); vab=bloco_foc_clarke(vabc);
assert(max(abs(iab-[iabc(1);(iabc(1)+2*iabc(2))/sqrt(3)]))<1e-12, ...
    'Transformada de Clarke divergiu da definicao independente.');
d=bloco_vf_diagnostico(iabc,[theta;0;0;0;0],0);
idq=d(3:4);
expected=[cos(theta)*iab(1)+sin(theta)*iab(2); ...
    -sin(theta)*iab(1)+cos(theta)*iab(2)];
assert(max(abs(idq-expected))<1e-12,'Transformada de Park divergiu da referencia.');
iab2=[cos(theta)*idq(1)-sin(theta)*idq(2); ...
    sin(theta)*idq(1)+cos(theta)*idq(2)];
irec=[iab2(1);-0.5*iab2(1)+sqrt(3)/2*iab2(2); ...
    -0.5*iab2(1)-sqrt(3)/2*iab2(2)];
assert(max(abs(irec-iabc))<1e-12,'Reconstrucao de correntes abc falhou.');
vdiag=[cos(theta)*vab(1)+sin(theta)*vab(2); ...
    -sin(theta)*vab(1)+cos(theta)*vab(2)];
pabc=sum(vabc.*iabc); pdq=1.5*dot(vdiag,idq);
assert(abs(pabc-pdq)<1e-10,'Potencia abc e dq nao se conserva.');
casos(end+1,:) = {'Clarke/Park, reconstrução abc e potência','APROVADO'}; %#ok<AGROW>

% O SOC bruto deve revelar ultrapassagem, sem clamp que esconda a falha.
P1 = P; P1.sim.Ts_s=1;
[en,~] = bloco_energia_bateria(-20e6,[0;0;0],P1);
assert(en(2)>1,'SOC bruto deve expor ultrapassagem acima de 100%.');
casos(end+1,:) = {'SOC bruto sem saturacao silenciosa','APROVADO'}; %#ok<AGROW>

rel = verificar_projeto(false);
i = find(strcmp(rel.Verificacao,'Compilacao Simulink'),1);
assert(strcmp(rel.Status{i},'NAO_EXECUTADO'), ...
    'Compilacao nao solicitada nao pode aparecer como aprovada.');
casos(end+1,:) = {'Compilacao nao executada identificada corretamente','APROVADO'}; %#ok<AGROW>

R = fixture(P);
V = validar_resultados(R,false);
assert(all(V.OK),'Fixture consistente deveria passar nas verificacoes.');
casos(end+1,:) = {'Balanco de forcas independente e gates aprovados','APROVADO'}; %#ok<AGROW>

% A validacao deve rejeitar descarga acima do limite absoluto declarado.
Rb = R; id = @(s)find(strcmp(Rb.meta.nomes_sinais,s),1);
for cc={'VF','FOC'}
    D=Rb.cenarios.teste.(cc{1}).dados;
    D(2,id('P_bateria_W'))=P.bateria.potencia_max_descarga_W+1;
    E=trapz(Rb.cenarios.teste.(cc{1}).tempo_s,D(:,id('P_bateria_W')))/3600;
    D(:,id('energia_bateria_Wh'))=[0;E];
    D(:,id('SOC'))=P.bateria.SOC_inicial-D(:,id('energia_bateria_Wh'))/P.derivados.capacidade_Wh;
    Rb.cenarios.teste.(cc{1}).dados=D;
end
falhou=false;
try
    validar_resultados(Rb,false);
catch ME
    falhou=strcmp(ME.identifier,'TCC:ValidationFailed');
end
assert(falhou,'A descarga acima do limite deve interromper a validacao.');
casos(end+1,:) = {'Descarga acima do limite bloqueada','APROVADO'}; %#ok<AGROW>

% Todos os valores registrados precisam ser finitos.
Rn=R; D=Rn.cenarios.teste.VF.dados; D(1,id('Va_V'))=NaN;
Rn.cenarios.teste.VF.dados=D;
falhou=false;
try
    validar_resultados(Rn,false);
catch ME
    falhou=strcmp(ME.identifier,'TCC:ValidationFailed');
end
assert(falhou,'Uma amostra nao finita deve bloquear a validacao.');
casos(end+1,:) = {'Amostra nao finita bloqueada','APROVADO'}; %#ok<AGROW>

T=cell2table(casos,'VariableNames',{'Teste','Resultado'});
disp(T);
end

function R = fixture(P)
nomes=nomes_sinais(); id=@(s)find(strcmp(nomes,s),1); n=numel(nomes);
t=[0;1]; D=zeros(2,n);
D(:,id('vel_ref_m_s'))=[0;1]; D(:,id('vel_m_s'))=[0;1];
D(:,id('P_bateria_W'))=0;
D(:,id('SOC'))=P.bateria.SOC_inicial;
Frol=P.veiculo.massa_kg*P.veiculo.g_m_s2*P.veiculo.Crr;
Faero=0.5*P.veiculo.rho_ar_kg_m3*P.veiculo.Cd*P.veiculo.area_frontal_m2;
D(2,id('F_rol_N'))=Frol; D(2,id('F_aero_N'))=Faero;
D(2,id('F_tracao_N'))=Frol+Faero+P.derivados.massa_equivalente_kg;
D(2,id('F_total_N'))=D(2,id('F_tracao_N'));
D(2,id('F_inercia_N'))=P.derivados.massa_equivalente_kg;
D(2,id('aceleracao_m_s2'))=1;
S.tempo_s=t; S.dados=D;
R.meta.parametros=P; R.meta.nomes_sinais=nomes;
R.cenarios.teste.VF=S; R.cenarios.teste.FOC=S;
end
