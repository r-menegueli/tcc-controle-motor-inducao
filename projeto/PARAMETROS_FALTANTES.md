# Dados ainda necessarios para validacao fisica

O TCC e `parametros_tcc.m` definem um conjunto numerico de referencia. Ele combina dados benchmark e hipoteses de engenharia, sem corresponder a um conjunto medido de componentes. Para uma validacao fisica ou para afirmar desempenho de um veiculo especifico, os seguintes dados ainda precisam ser confirmados.

## Motor

- fabricante, modelo e ligacao estrela/delta do motor realmente ensaiado;
- potencia, tensao e corrente nominais definitivas;
- frequencia, polos, velocidade e torque nominais;
- Rs corrigido para temperatura;
- Rr referido ao estator;
- Lls, Llr e Lm, ou ensaios a vazio/rotor bloqueado para identifica-los;
- inercia e atrito;
- curva de saturacao e perdas no ferro;
- limites termicos, corrente de pico e velocidade maxima;
- mapa de eficiencia, se houver.

## Veiculo e transmissao

- massa em ordem de marcha e carga util;
- Cd e area frontal;
- Crr e pneu;
- raio dinamico da roda;
- relacao e rendimento da transmissao;
- inercias das rodas/eixos;
- limite de aderencia e estrategia de freio mecanico;
- perfil real de inclinacao ou percurso.

## Bateria e inversor

- tensao nominal, minima e maxima;
- capacidade em Ah/kWh e faixa util de SOC;
- resistencia interna e curva OCV versus SOC;
- limites de descarga/carga e temperatura;
- topologia, semicondutor, dead time e frequencia de chaveamento do inversor real;
- curvas de perdas de conducao/chaveamento;
- eficiencia do carregamento regenerativo;
- carga auxiliar.

## Controle e ensaio

- sensor/encoder e resolucao;
- frequencias reais das malhas;
- ganhos finais dos PIs e metodo de sintonia;
- rampas de referencia e limites de jerk;
- criterio de acomodacao e janelas de medicao;
- classe WLTP aplicavel ao veiculo.

Os limites de 120 kW para descarga e 50 kW para carga sao criterios no modelo energetico; apenas a carga regenerativa e saturada na dinamica. A descarga acima de 120 kW reprova a validacao posterior, mas nao e limitada por um modelo dinamico do barramento. A frequencia de chaveamento nao e um parametro ativo do VSI medio. Nenhum dos dados benchmark deve ser apresentado como medido no veiculo.
