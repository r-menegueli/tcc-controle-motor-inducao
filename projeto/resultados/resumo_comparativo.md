# Resumo comparativo V/f versus FOC

O indice de motorizacao e a razao entre a energia mecanica positiva no eixo e a energia positiva retirada da bateria; nao e uma eficiencia regenerativa. Wh/km usa a distancia efetivamente percorrida por cada controlador.

| Cenario | Controle | E liquida (Wh) | E regenerada (Wh) | Distancia (km) | Wh/km | v final (km/h) | E cinetica final (J) | Indice motorizacao (%) | Erro RMS (km/h) | I pico (A) | T pico (N m) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| arrancada | VF | 89.18 | 1.34 | 0.214 | 416.51 | 49.84 | 139407.69 | 78.08 | 2.80 | 172.09 | 399.98 |
| arrancada | FOC | 80.46 | 0.00 | 0.209 | 385.42 | 49.93 | 139863.06 | 83.53 | 1.83 | 94.57 | 240.08 |
| degrau_carga | VF | 193.07 | 3.89 | 0.373 | 517.48 | 55.05 | 170047.90 | 85.26 | 2.51 | 162.09 | 377.89 |
| degrau_carga | FOC | 183.57 | 0.00 | 0.368 | 499.20 | 54.81 | 168539.35 | 87.59 | 1.27 | 98.57 | 229.57 |
| subida_acentuada | VF | 224.06 | 3.62 | 0.367 | 609.76 | 44.94 | 113332.68 | 86.28 | 2.03 | 164.13 | 311.03 |
| subida_acentuada | FOC | 214.43 | 0.00 | 0.360 | 595.30 | 44.58 | 111522.59 | 87.85 | 1.11 | 75.95 | 188.55 |
| desaceleracao | VF | 100.55 | 52.54 | 0.262 | 383.44 | 0.84 | 39.12 | 78.20 | 4.22 | 180.64 | 444.86 |
| desaceleracao | FOC | 66.09 | 49.51 | 0.244 | 270.82 | 0.24 | 3.33 | 84.45 | 5.96 | 102.71 | 244.98 |

Capacidade nominal da bateria: 50.0 kWh; faixa de SOC usada na autonomia: 90% a 10%.
