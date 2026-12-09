# Fontes e rastreabilidade dos parametros

## Fonte principal do escopo

TCC.pdf fornecido pelo autor, 20 paginas. O documento define o problema, as equacoes de tracao, o circuito de Steinmetz, VSI/SVPWM, V/f, FOC, MATLAB/Simulink, WLTP e as grandezas de comparacao. Nao ha tabelas numericas completas.

## Motor provisório

O conjunto de 50 hp, 460 V, 60 Hz, quatro polos, Rs=0,087 ohm, Rr=0,228 ohm, Lls=Llr=0,8 mH e Lm=34,7 mH e o benchmark historico power_acdrive da documentacao SimPowerSystems/Simscape Electrical da MathWorks. A documentacao atual das equacoes e parametrizacao da gaiola esta em:

https://www.mathworks.com/help/sps/ref/inductionmachinesquirrelcage.html

O exemplo historico de acionamento vetorial usa tambem barramento de 780 V. Inercia, atrito e metadados nominais permanecem marcados como provisórios e devem ser confirmados contra o preset instalado ou o motor real.

## Veiculo provisório

Massa 1100 kg, raio 0,30 m, Crr=0,013, Cd=0,30 e area 2,153 m2 correspondem ao conjunto Typical small car documentado pela MathWorks no bloco Longitudinal Vehicle:

https://www.mathworks.com/help/sdl/ref/longitudinalvehicle.html

A formulacao de arrasto e rolamento tambem e documentada nessa pagina. A densidade 1,184 kg/m3 e a hipotese do bloco para ar seco a uma atmosfera.

Como referencia independente de ordem de grandeza, relatorios NREL usam massa, area, Cd e Crr em modelos de veiculos de passeio:

https://www.nrel.gov/docs/fy06osti/40504.pdf

## Valores escolhidos por projeto, nao retirados do PDF

- relacao 4,10 e rendimento 0,95 da transmissao;
- bateria de 50 kWh, SOC inicial 90%, SOC minimo 10%;
- perdas do inversor, nucleo e auxiliares;
- limites de torque/corrente/potencia;
- todos os ganhos PI;
- graus e duracoes dos cenarios sinteticos.

Esses valores sao hipoteses de engenharia para a primeira implementacao e estao centralizados para substituicao.

## Simulink e ciclos padronizados

API usada para criar e salvar modelos:

https://www.mathworks.com/help/simulink/slref/new_system.html
https://www.mathworks.com/help/simulink/slref/add_block.html
https://www.mathworks.com/help/simulink/slref/save_system.html

Configuracao programatica dos MATLAB Function blocks:

https://www.mathworks.com/help/simulink/slref/stateflow.emchart.html

Drive Cycle Source e suporte a WLTP, quando Powertrain Blockset e o pacote de dados estiverem instalados:

https://www.mathworks.com/help/autoblks/ref/drivecyclesource.html
