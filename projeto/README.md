# Plataforma MATLAB e Simulink
Projeto Final de Curso de Rogério Eduardo Moreira Menegueli.

Abra a pasta TCC_MIT_VE como diretório atual no MATLAB R2026a. Execute:
```matlab
addpath(fullfile(pwd,'tests'))
verificar_projeto(true)
T = run_regression_tests();
assert(all(strcmp(T.Resultado,'APROVADO')))
S = {'arrancada','degrau_carga','subida_acentuada','desaceleracao'};
[R,Tabela,relatorio] = executar_e_analisar(S);
```

Execute em uma cópia de trabalho para preservar os CSVs e figuras arquivados. Teste rápido por teste_rapido. Convergência por run_step_convergence, em cópia separada, pois a rotina reconstrói os modelos com cada passo. gerar_figuras_sintese recria o diagrama e o gráfico comparativo.

O diretório resultados deste ZIP preserva a campanha de 28/10/2026. A pasta Evidencias ao lado do ZIP contém a reprodução, os logs e as verificações da revisão de novembro. Os 38 scripts e os dois modelos SLX são os mesmos do pacote consolidado de outubro. A monografia revisada acompanha o ZIP na pasta de entrega.

O inversor é médio. O limite de descarga de 120 kW é pós-simulação. A carga regenerativa é limitada a 50 kW. As saturações dos controladores e os estados finais das trajetórias diferem. A campanha constitui verificação computacional do benchmark.
