# Arquitetura e metodologia

## Decisao de modelagem

A plataforma usa uma simulacao eletromagnetica discreta de fidelidade intermediaria. O motor conserva os quatro estados de fluxo psi_s_alfa, psi_s_beta, psi_r_alfa e psi_r_beta. Correntes sao recuperadas pela inversao da matriz de indutancias. Os fluxos sao integrados por Runge-Kutta de quarta ordem; Euler explicito nao e usado porque o termo j*omega*psi introduziria crescimento numerico espurio. O torque e calculado por:

    Te = 3/2 * p * (psi_s_alfa*i_s_beta - psi_s_beta*i_s_alfa)

O VSI aplica as tensoes produzidas por SVPWM medio. Essa opcao conserva a limitacao do barramento e a bidirecionalidade energetica, mas nao representa uma portadora nem calcula perdas a partir de uma frequencia de chaveamento. Assim, os mesmos modelos podem simular um percurso de minutos sem eventos individuais de comutacao.

## Fluxo do sistema

    Perfil de velocidade/inclinacao/carga
                    |
                    v
    Controle V/f OU FOC -> SVPWM/VSI -> MIT -> transmissao -> veiculo
             ^                         |                       |
             |                         +-- correntes/torque ---+
             +---------- velocidade e correntes --------------+

Bateria e energia recebem a potencia AC do MIT, perdas do inversor, perdas de nucleo estimadas e carga auxiliar. O fluxo negativo de potencia representa regeneracao.

## Dinamica longitudinal

O veiculo implementa:

    Frol    = m*g*Crr*cos(theta)
    Faero   = 1/2*rho*Cd*A*v*abs(v)
    Faclive = m*g*sin(theta)
    Finercia = m_equivalente*a
    Ftotal  = Frol + Faero + Faclive + Fextra + Finercia
    Tload   = Ftotal*r_roda/(G*eta)

A massa equivalente inclui um fator para inercia rotacional veicular e a inercia do rotor refletida pelas rodas. O rendimento da transmissao muda de sentido na regeneracao. O atrito viscoso do rotor e descontado antes da forca de tracao e sua perda e registrada separadamente da transmissao.

## Controle escalar V/f

O V/f e fechado em velocidade para permitir comparacao em ciclo de conducao. O PI produz uma frequencia de escorregamento limitada. A frequencia sincrona e:

    omega_e = pares_polos*omega_m + omega_slip

A amplitude de tensao usa V/f nominal, boost decrescente em baixa frequencia, saturacao no valor permitido pelo Vdc e enfraquecimento natural acima da frequencia nominal, pois a tensao permanece limitada.

Essa estrutura continua sendo escalar: fluxo e torque nao sao controlados por malhas ortogonais. Clarke/Park aparecem no subsistema apenas para diagnostico de Id e Iq.

## Controle vetorial FOC

Foi escolhido FOC direto orientado pelo fluxo rotorico e sensoriado em velocidade/correntes. Ia/Ib/Ic e velocidade mecanica sao medidos. Nesta primeira versao, psi_r_alfa e psi_r_beta sao calculados pelos estados eletromagneticos do MIT; o angulo usado por Park e atan2(psi_r_beta,psi_r_alfa). A frequencia sincrona usada no desacoplamento soma velocidade eletrica do rotor e velocidade de escorregamento:

    omega_slip = Lm/(Tr*psi_r) * Iq_ref
    theta_e = atan2(psi_r_beta,psi_r_alfa)

Id_ref define o fluxo. O PI externo de velocidade gera torque e Iq_ref. Os PIs internos controlam Id e Iq. Termos de velocidade desacoplam os eixos antes da Park inversa. Acima da velocidade base, psi_ref e Id_ref diminuem para representar enfraquecimento de campo.

A escolha direta evita misturar a comparacao V/f versus FOC com o desempenho de um observador sensorless e permite validar primeiro as malhas fundamentais. Em uma bancada real, um modelo de corrente, MRAS ou observador adaptativo deve substituir a leitura dos estados psi_r. Essa substituicao pode ser acrescentada depois como terceiro experimento, mantendo o FOC direto atual como referencia ideal.

## Comparacao justa

Os scripts geram duas copias da mesma planta a partir do mesmo codigo-fonte. parametros_tcc.m, criar_cenarios.m, SVPWM, MIT, veiculo, bateria e processamento de energia sao comuns. Apenas CONTROLADOR_VF ou CONTROLADOR_FOC muda. Os 56 sinais de saida tem a mesma ordem.

## Perdas e energia

- Cobre do estator: 3/2*Rs*(i_alfa^2+i_beta^2).
- Cobre do rotor: 3/2*Rr*(ir_alfa^2+ir_beta^2).
- Nucleo: estimativa proporcional a potencia AC, explicitamente separada.
- Inversor: parcela fixa mais fracoes de conducao e chaveamento.
- Transmissao: diferenca entre potencia mecanica no eixo e potencia na roda, com sinal proprio para motorizacao e regeneracao.
- Atrito viscoso: b*omega_m^2, registrado separadamente da perda de transmissao.
- Bateria: integral de Pbat; sinal negativo contabiliza energia regenerada. A carga e limitada a 50 kW e o excedente de frenagem e contabilizado como dissipacao. A potencia de descarga de 120 kW e um limite de verificacao; nao ha saturacao fisica de descarga porque nao existe um modelo dinamico do barramento CC.

Perdas magneticas e de chaveamento sao estimativas energeticas, nao uma rede termica detalhada. Nao devem ser apresentadas como resultados de um ensaio calorimetrico.

## Validacoes automaticas

validar_resultados.m verifica e interrompe a analise se uma condicao falhar:

- 100% dos dados finitos e tempo estritamente crescente;
- tensao imposta pelo barramento;
- corrente e potencia da bateria;
- residuo independente de forcas, usando aceleracao obtida pela diferenciacao da velocidade registrada;
- balanco Pac = Pmec + Pcu_s + Pcu_r + dWmag/dt;
- consistencia entre potencia integrada e energia registrada;
- limites de SOC.

O limite de corrente de 200 A e um envelope de verificacao (125% da referencia de 160 A), nao uma protecao instantanea. O limite de descarga de 120 kW tambem e verificado depois da simulacao, sem limitar a dinamica do acionamento. Os criterios nao substituem protecoes de hardware. O balanço de potencia admite tolerancia durante transientes por causa do solver discreto e do registro decimado.

## Testes de regressao e refinamento temporal

`tests/run_regression_tests.m` verifica as perdas de transmissao nos dois sentidos, o atrito viscoso separado, a preservacao do SOC bruto, a classificacao correta de compilacao nao executada e o bloqueio de dados invalidos. `tests/run_step_convergence.m` compara arrancada e desaceleracao com passos de 200, 100 e 50 microssegundos. O passo final de 50 microssegundos foi adotado porque as variacoes entre 100 e 50 microssegundos ficaram abaixo de 2% para energia, distancia, corrente e torque nos dois cenarios; as variacoes entre 200 e 100 microssegundos tambem sao registradas no CSV.
