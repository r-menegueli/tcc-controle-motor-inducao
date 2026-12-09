# Resultados da verificação computacional — MATLAB R2026a

## Campanha final

Os modelos V/f e FOC foram construídos, tiveram os diagramas atualizados e compilaram no MATLAB R2026a. A campanha final executou arrancada, degrau de carga, subida de 8° e desaceleração regenerativa, com passo fixo de 50 µs e registro a cada 1 ms. As 80 verificações (10 critérios em cada um dos oito pares cenário-controlador) passaram. O MAT com as séries temporais é `resultados/resultados_20261028_022427.mat`; as tabelas foram derivadas desse arquivo.

| Cenário | Controle | Energia líquida (Wh) | Regen. (Wh) | Distância (km) | Erro RMS (km/h) | I pico (A) | T pico (N·m) | Wh/km |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Arrancada | V/f | 89,18 | 1,34 | 0,2141 | 2,80 | 172,09 | 399,98 | 416,51 |
| Arrancada | FOC | 80,46 | 0,00 | 0,2088 | 1,83 | 94,57 | 240,08 | 385,42 |
| Degrau | V/f | 193,07 | 3,89 | 0,3731 | 2,51 | 162,09 | 377,89 | 517,48 |
| Degrau | FOC | 183,57 | 0,00 | 0,3677 | 1,27 | 98,57 | 229,57 | 499,20 |
| Subida 8° | V/f | 224,06 | 3,62 | 0,3675 | 2,03 | 164,13 | 311,03 | 609,76 |
| Subida 8° | FOC | 214,43 | 0,00 | 0,3602 | 1,11 | 75,95 | 188,55 | 595,30 |
| Desaceleração | V/f | 100,55 | 52,54 | 0,2622 | 4,22 | 180,64 | 444,86 | 383,44 |
| Desaceleração | FOC | 66,09 | 49,51 | 0,2441 | 5,96 | 102,71 | 244,98 | 270,82 |

## Critérios e máximos observados

- Todos os sinais registrados foram finitos e todos os vetores de tempo foram estritamente crescentes.
- Tensão máxima de fase e envelope de corrente ficaram abaixo dos gates definidos. V/f excedeu a referência de 160 A por aproximadamente 1,032 s na arrancada, 0,146 s no degrau, 0,143 s na subida e 2,652 s na desaceleração, medidos na grade de log de 1 ms.
- Descarga máxima observada: 80,40 kW no V/f e 55,29 kW no FOC, abaixo do gate de 120 kW. Esse gate não limita a dinâmica; uma extrapolação que o exceda reprova a validação.
- Regeneração limitada a 50 kW. O V/f atingiu esse limite na desaceleração; o pico de carga registrado no FOC foi 32,04 kW.
- Maior resíduo relativo do balanço independente de forças: 0,221%. Maior erro RMS do balanço de potência do motor: 0,589%. Maior erro de integração de energia: 0,000341%.
- SOC bruto, sem saturação, permaneceu entre 0 e 1.

## Convergência temporal

A rotina executou 24 simulações: quatro cenários, dois controles e três passos (200, 100 e 50 µs). Cada conjunto foi submetido às verificações de campanha antes da extração dos indicadores. Os valores de cada execução e das comparações estão em resultados/convergencia_passo.csv.

Na comparação de 100 para 50 µs, os oito pares atenderam simultaneamente a: variação de energia líquida ≤2%; diferença de energia regenerada ≤max(2% do maior valor comparado, 0,10 Wh); variação de distância ≤0,1%; diferença de velocidade final ≤0,1 km/h; diferença de energia cinética final ≤max(2% do maior valor comparado, 0,10 J); variação dos picos de corrente e torque ≤2%. As maiores diferenças observadas foram 1,070% na energia líquida, 0,260 Wh na regeneração, 0,01161% na distância, 0,002850 km/h na velocidade final, 8,714 J na energia cinética final, 0,1059% na corrente de pico e 0,1723% no torque de pico. A regeneração na arrancada variou 0,060 Wh (4,445% sobre valor pequeno), permanecendo abaixo do piso absoluto de 0,10 Wh.

Quatro pares não atenderam à comparação de 200 para 100 µs: V/f na arrancada, no degrau e na subida, e FOC na desaceleração. A configuração final de 50 µs é, portanto, sustentada pelo refinamento de 100 para 50 µs nos indicadores escalares definidos. A rotina não compara convergência de formas de onda. A energia cinética residual é informada e submetida ao critério combinado, sem usar apenas variação percentual quando o estado terminal está próximo de zero.

## Limites da interpretação

A campanha comprova coerência interna dos modelos e dos dados gerados, não correspondência experimental. A bateria usa barramento CC constante, não há limitação dinâmica de descarga a 120 kW, o VSI é médio, as perdas são aproximadas e o FOC usa o fluxo do próprio motor. Os picos de corrente e torque refletem limites distintos dos controladores. Os pares também percorrem distâncias e terminam em velocidades diferentes; os resultados energéticos não demonstram economia em percurso equivalente.
