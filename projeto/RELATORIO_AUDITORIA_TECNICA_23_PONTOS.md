# Auditoria técnica do PFC — 23 apontamentos

**Documento auditado:** monografia e pacote `TCC_MIT_VE_v1.zip` escolhidos pelo usuário. O texto anexado foi tratado como uma lista de alegações a verificar, não como instruções para aceitar conclusões automaticamente. A monografia e o ZIP originais foram preservados.

**Execução final:** MATLAB/Simulink R2026a, modelos V/f e FOC compilados, campanha pareada de quatro cenários com passo de 50 µs, registro a cada 1 ms. Os resultados abaixo vêm das séries brutas `resultados/resultados_20261028_022427.mat`. Os testes sintéticos e de regressão são identificados separadamente dos resultados da campanha.

## Síntese e prioridades

1. **Prioridade alta:** corrigidos o cálculo bidirecional das perdas da transmissão, o SOC saturado, o teste tautológico de forças, a aceitação de dados não finitos e a continuidade do pós-processamento após falha. A campanha foi refeita.
2. **Limites que permanecem explícitos:** os limites de corrente dos controladores não são equivalentes; a descarga de 120 kW é um gate após a simulação, sem corte dinâmico de torque ou tensão; os quatro cenários não representam ciclos completos nem foram pareados por distância e energia cinética finais.
3. **Evidência nova:** convergência escalar em 200/100/50 µs nos quatro cenários e dois controles (24 simulações); os oito pares atendem aos critérios entre 100 e 50 µs. Quatro pares não atendem entre 200 e 100 µs. Os testes unitários continuam identificados separadamente.
4. **Resultados atualizados:** resumos, Tabelas 2–4, conclusões, abstracts e Figuras 1–11 foram alinhados à campanha final de 50 µs. A referência a “eficiência” global foi substituída por “índice de motorização”.

## Avaliação dos 23 apontamentos

### 1. V/f × FOC com limitações diferentes

**Status:** Confirmado parcialmente; **gravidade alta**. **Arquivos e locais:** `parametros_tcc.m:85–111`, `codigo_blocos/bloco_vf_dinamica.m:8–15`, `codigo_blocos/bloco_foc_pi_velocidade.m:8–16`, Tabelas 2–3 e discussão da arrancada. O FOC limita `i_q*` a 100 A e o torque pedido a +240/−180 N·m; o V/f usa uma referência de 160 A que atua indiretamente sobre o escorregamento. Na campanha final da arrancada, V/f atingiu 172,09 A e 399,98 N·m; FOC, 94,57 A e 240,08 N·m. Assim, as diferenças de pico combinam a estratégia com as saturações implementadas. A monografia agora mantém os resultados com ressalva explícita e não os atribui exclusivamente ao FOC. **Efeito nos resultados:** muda a interpretação, não os dados existentes. **Ainda recomendado:** um ensaio pareado com limites físicos equivalentes; ele não foi executado e os números atuais não estimam o resultado desse ensaio.

### 2. Distâncias diferentes na comparação energética

**Status:** Confirmado; **gravidade alta**. **Arquivo/local:** `analisar_resultados.m:43–70`, Tabela 2, início do Capítulo 5 e seção de desaceleração. As distâncias foram recalculadas das séries brutas: V/f/FOC = 0,2141/0,2088 km na arrancada; 0,3731/0,3677 km no degrau; 0,3675/0,3602 km na subida; 0,2622/0,2441 km na desaceleração. O FOC percorreu respectivamente 2,50%, 1,44%, 1,97% e 6,93% menos distância. A Tabela 2 agora mostra distância e Wh/km; o texto explica que Wh/km normaliza o percurso observado, mas não iguala trabalho, velocidade terminal ou trajetória. Não é fisicamente defensável decompor a diferença de energia em “parcela causada pela distância” sem simular um limite comum de distância/estado terminal. **Efeito:** qualifica todas as conclusões energéticas; não substitui dados por valores estimados.

### 3. Perdas da transmissão na regeneração

**Status:** Confirmado; **gravidade alta**. **Arquivo/local:** `codigo_blocos/bloco_dinamica_veicular.m:24–45`; testes em `tests/run_regression_tests.m:10–17`. O código anterior calculava `max(0, |Pmec| − |F·v|)` nos dois sentidos. Na regeneração, o fluxo de potência se inverte e essa ordem pode zerar a perda. O cálculo agora compara potência no eixo do motor após o atrito viscoso com potência na roda e usa o sentido do fluxo para definir qual lado fornece a potência de entrada: `|Pmotor−Proda|` em motorização e `|Proda−Pmotor|` em regeneração, limitado a perda não negativa. O atrito viscoso do motor é contabilizado em separado. Testes com torque positivo e negativo confirmam perda positiva nos dois sentidos. **Efeito:** altera perdas e energia dos resultados; a campanha final foi refeita e as tabelas atualizadas.

### 4. Limite de descarga de 120 kW

**Status:** Confirmado, com limite físico ainda ausente; **gravidade alta**. **Arquivos/locais:** `parametros_tcc.m:56`, `codigo_blocos/bloco_potencias.m:13–27`, `validar_resultados.m:37–45`, teste de sobrecarga em `tests/run_regression_tests.m:56–75`. A descarga positiva não é saturada dinamicamente. O gate foi corrigido para 120 kW, e não 132 kW; uma ultrapassagem dispara `TCC:ValidationFailed` e impede a análise. Os quatro cenários finais ficaram abaixo: máximos de aproximadamente 80,40 kW no V/f e 55,29 kW no FOC. Um fixture com 120 kW + 1 W é reprovado. **Efeito:** a campanha final permanece dentro do novo gate, mas não prova que a bateria ou o barramento manteriam a dinâmica sob sobrecarga. **Limitação explícita:** para modelar corte físico seria necessário acoplar supervisor de torque/tensão e barramento/bateria; não se afirma que isso já ocorre.

### 5. Balanço longitudinal tautológico

**Status:** Confirmado; **gravidade alta**. **Arquivo/local:** `validar_resultados.m:46–63`. O teste antigo comparava força de tração com força total montada a partir da aceleração produzida pelo mesmo bloco, o que era quase uma identidade algébrica. O novo teste estima aceleração pela derivada da velocidade registrada (`diff(v)./diff(t)`) e compara `m_eq·a` com tração menos resistências e carga externa. O maior resíduo final foi 0,221%. Um fixture coerente passa. **Limite do teste:** como a integração longitudinal continua usando as mesmas forças, ele verifica consistência entre sinais e atualização de estado; não é validação experimental nem detecta uma lei física incorreta compartilhada pelas duas expressões. **Efeito:** substitui o valor tautológico da tabela de verificação pelo novo resíduo; a dinâmica não foi alterada por essa rotina.

### 6. SOC limitado artificialmente

**Status:** Confirmado; **gravidade alta**. **Arquivos/locais:** `codigo_blocos/bloco_energia_bateria.m:1–13`, `validar_resultados.m:80–85`, teste em `tests/run_regression_tests.m:43–47`. O clamp `min(1,max(0,SOC))` foi removido. O sinal registrado contém o SOC bruto; a validação reprova valores abaixo de zero ou acima de um. Um teste de sobrecarga confirma que o SOC ultrapassa 1 no bloco, em vez de ocultar o estado. **Efeito:** os resultados normais não violaram a faixa e mantiveram os valores; futuras violações passam a ser detectadas.

### 7. Falha crítica não interrompia a análise

**Status:** Confirmado; **gravidade alta**. **Arquivo/local:** `validar_resultados.m:88–100`; sequência em `executar_e_analisar.m`. Falhas críticas agora geram erro `TCC:ValidationFailed`, registram tabela de critérios e interrompem a função que antecede o pós-processamento. Os testes injetam descarga acima do limite e NaN, e confirmam a interrupção. Warnings informativos não substituem esse gate. **Efeito:** impede que uma campanha reprovada seja apresentada como validada.

### 8. Compilação não executada contada como aprovada

**Status:** Confirmado; **gravidade média**. **Arquivo/local:** `verificar_projeto.m:35–44`; teste em `tests/run_regression_tests.m:49–53`. A compilação tem três estados (`APROVADO`, `FALHA`, `NAO_EXECUTADO`); a ausência de execução não contribui como aprovação. O teste confirma `NAO_EXECUTADO` quando solicitado apenas o exame estático. Separadamente, `verificar_projeto(true)` foi executado na preparação final e os dois modelos compilaram. **Efeito:** altera o status de verificação, não as equações da simulação.

### 9. Corrente acima da referência de 160 A

**Status:** Confirmado; **gravidade alta**. **Arquivos/locais:** `parametros_tcc.m:85–86`, `codigo_blocos/bloco_vf_dinamica.m:8–15`, `validar_resultados.m:30–36`, `resultados/duracao_corrente_160A.csv`. 160 A é referência do mecanismo V/f, não saturação instantânea; 200 A é envelope interno de verificação (125%), não limite de hardware. Na grade de log de 1 ms, V/f ficou acima de 160 A por cerca de 1,032 s na arrancada, 0,146 s no degrau, 0,143 s na subida e 2,652 s na desaceleração. O texto agora diz isso e não interpreta “APROVADO” como conformidade física. **Efeito:** interpreta os picos e a proteção; não há ensaio de proteção de hardware.

### 10. Interpretação da desaceleração regenerativa

**Status:** Confirmado; **gravidade alta**. **Arquivo/local:** `analisar_resultados.m:43–70`; seção 5.5 e Tabelas 2–3. A campanha final registra, na desaceleração, descarga de 153,09 Wh e regeneração de 52,54 Wh no V/f; descarga de 115,60 Wh e regeneração de 49,51 Wh no FOC. Energias líquidas: 100,55 e 66,09 Wh. O erro RMS é 4,22 km/h no V/f e 5,96 km/h no FOC; velocidades finais, 0,835 e 0,244 km/h; energias cinéticas equivalentes finais, 39,12 e 3,33 J. Distâncias: 0,2622 e 0,2441 km. A nova discussão afirma que menor energia líquida não significa maior regeneração e explicita a diferença de trajetória/estado final. **Efeito:** revisão substantiva da interpretação; números vêm do arquivo bruto final.

### 11. Arrancada ausente da tabela de validação

**Status:** Confirmado e corrigido; **gravidade média**. **Arquivo/local:** Tabela 4 da monografia, preenchida a partir de `resultados/validacao_fisica.csv`. Agora inclui os oito pares dos quatro cenários, inclusive V/f e FOC na arrancada, e registra resíduo independente de força, balanço do motor, integração de energia e resultado. Os valores foram extraídos da campanha, não estimados. **Efeito:** completa a evidência de validação interna apresentada.

### 12. Convergência temporal

**Status:** Confirmado e ampliado; **gravidade média**. **Arquivos/locais:** tests/run_step_convergence.m, resultados/convergencia_passo.csv, seções 3.7 e 3.17. A rotina foi reexecutada para arrancada, degrau de carga, subida de 8° e desaceleração, em V/f e FOC, com 200/100/50 µs: 24 simulações com verificações aplicadas a cada passo. Entre 100 e 50 µs, os oito pares atenderam aos limites de energia líquida (2%), energia regenerada (2% ou piso de 0,10 Wh), distância (0,1%), velocidade final (0,1 km/h), energia cinética residual (2% ou piso de 0,10 J), corrente de pico (2%) e torque de pico (2%). Quatro pares não atenderam entre 200 e 100 µs: V/f na arrancada, degrau e subida; FOC na desaceleração. A maior variação de energia regenerada foi 4,445% na arrancada, mas correspondeu a 0,060 Wh e ficou abaixo do piso absoluto. Os indicadores e as tolerâncias estão registrados no CSV. Não houve análise de convergência de formas de onda. **Efeito:** apoia o passo final de 50 µs nos critérios escalares definidos, sem extrapolar a conclusão a outros indicadores.

### 13. Fluxo do próprio motor apresentado como estimado

**Status:** Confirmado; **gravidade média**. **Arquivos/locais:** `codigo_blocos/bloco_foc_fluxo_direto.m:1–12`, `construir_modelo_tcc.m:112–118`, `nomes_sinais.m:13`, figura das variáveis FOC. O FOC recebe fluxo produzido pelos estados do próprio modelo do MIT. Os sinais foram renomeados para `fluxo_rotor_controlador_Wb` e `fluxo_rotor_modelo_Wb`; a legenda diz “sinal usado pelo FOC” e “estado do modelo MIT”. O texto descreve a idealização e não chama a concordância de validação de um estimador. **Efeito:** corrige a interpretação; não muda a informação fornecida ao controlador.

### 14. Índice de motorização interpretado como eficiência

**Status:** Parcialmente confirmado; **gravidade média**. **Arquivos/locais:** `analisar_resultados.m:43–70,133–156`, `codigo_blocos/bloco_potencias.m:23–27`. O indicador global é `100·∫max(Pmec,0)dt / ∫max(Pbat,0)dt`. Ambos os termos são integrados no mesmo horizonte, mas os trechos negativos são excluídos de modo diferente; auxiliares permanecem no denominador e a energia regenerada não entra no numerador. Portanto ele não é eficiência ciclo completo nem eficiência regenerativa. O nome foi padronizado como índice de motorização; a definição e a limitação estão explícitas. O sinal instantâneo de razão mecânica/elétrica é restrito a trechos com sentidos coerentes de potência e não é usado como indicador global. **Efeito:** corrige o rótulo e a conclusão; a fórmula global foi preservada, sem inventar eficiência alternativa.

### 15. Valores não finitos aceitos em até 0,1% dos dados

**Status:** Confirmado e corrigido; **gravidade alta**. **Arquivo/local:** `validar_resultados.m:15–24`; teste em `tests/run_regression_tests.m:78–90`. A rotina exige finitude de 100% do vetor temporal e de todos os dados registrados, e tempo estritamente crescente. Um NaN injetado reprova e bloqueia a validação. **Efeito:** os dados finais passaram; não há indicador calculado com amostra inválida.

### 16. Métricas globais de resposta a degrau em perfis compostos

**Status:** Confirmado e corrigido; **gravidade média**. **Arquivo/local:** `analisar_resultados.m:43–70`. As métricas globais inadequadas de subida, sobre-elevação e acomodação foram retiradas da síntese dos perfis compostos. A avaliação usa erro RMS/médio e picos, que têm definição para o horizonte inteiro. Uma análise de resposta a degrau exigiria janelas de evento pré-definidas. **Efeito:** remove métricas sem interpretação estável; não altera os sinais simulados.

### 17. Parâmetros sem efeito nas equações

**Status:** Confirmado e corrigido; **gravidade média**. **Arquivos/locais:** `parametros_tcc.m:64–71,90–115`, `codigo_blocos/bloco_potencias.m:7–13`, `codigo_blocos/bloco_vf_dinamica.m:8–12`. O `Kaw_vel` do FOC não era usado e foi removido; o parâmetro de frequência de chaveamento de 5 kHz foi removido porque o VSI é médio. A aproximação de perdas agora é declarada como frações ativas da potência AC (condução 1,5%, chaveamento agregado 0,6%, núcleo estimado 1,2%), sem alegar chaveamento explícito. **Efeito:** remoções sem efeito numérico; os parâmetros ativos e a tabela do manuscrito foram sincronizados.

### 18. Uso de “validação” sem ensaio experimental

**Status:** Parcialmente confirmado; **gravidade média**. **Arquivos/locais:** título, resumos, introdução e conclusões da monografia; `RESULTADOS_VALIDACAO.md`. O texto anterior delimitava validação interna e ausência de bancada, mas o título podia sugerir validação mais ampla. O título foi ajustado para “verificação computacional”; a metodologia diferencia consistência interna de correspondência experimental. Nenhuma validação externa é alegada. **Efeito:** altera o alcance científico da afirmação, não os resultados calculados. Ensaio experimental continua como trabalho futuro.

### 19. Quatro cenários analisados quantitativamente

**Status:** Refutado como erro; **gravidade baixa**. **Arquivo/local:** seção 3.8 e Seção 3.8 do manuscrito; `criar_cenarios.m`. A seleção de quatro perfis não é, por si só, defeito: cobre arrancada, degrau, aclive e frenagem, e o trabalho delimita as conclusões a eles. O texto agora explicita que cenários urbanos, rodoviários e ciclos completos não foram usados como evidência. **Efeito:** nenhum dado adicional foi inventado; ampliar a campanha permanece recomendação, não condição para corrigir esta versão.

### 20. Evidências independentes de testes

**Status:** Parcialmente confirmado e ampliado; **gravidade média-alta**. **Arquivo/local:** `tests/run_regression_tests.m:1–106`, `tests/run_step_convergence.m:1–71`, `validar_resultados.m`. A suíte executada passou por oito verificações: perdas de transmissão nos dois sentidos; atrito viscoso separado; Clarke/Park; reconstrução abc; equivalência de potência abc/d-q; SOC bruto; estado de compilação não executada; fixture de forças/gates; bloqueio de descarga excedente e de NaN. A validação da campanha também integra potência para comparar energia acumulada. Ainda não há uma bateria ampla de injeção de falhas em cada equação do modelo nem análise de convergência de formas de onda. **Efeito:** comprova regressões específicas corrigidas; não deve ser descrito como cobertura exaustiva do software.

### 21. Figuras de arquitetura e controladores

**Status:** Deficiência confirmada; correção parcial; **gravidade média**. **Arquivos/locais:** figura de arquitetura substituída por `gerar_figuras_sintese.m:1–61`, modelo FOC em `criar_controlador_foc.m`, modelo V/f em `criar_controlador_vf.m`. A figura nova identifica referências, dois controladores alternativos, malhas e limites de corrente/torque, VSI médio, motor, transmissão/veículo, bateria, realimentação de velocidade e fluxo ideal fornecido pelo modelo. A Figura 11 agora mostra quatro reduções assinadas e deixa visível o erro RMS pior na desaceleração. A figura é uma arquitetura de alto nível; o diagrama completo de cada PI e seu anti-windup permanece nos modelos Simulink e no código.

### 22. Redundância sobre grandezas não inferíveis

**Status:** Confirmado e corrigido; **gravidade baixa**. **Arquivo/local:** discussão das simplificações e Seção 6.1. A enumeração repetida de temperatura, vida útil, THD, EMI e autonomia comercial foi consolidada; a discussão remete a uma única lista de limitações. **Efeito:** editorial, sem alteração de resultados.

### 23. Coerência entre resultados e conclusões

**Status:** Confirmado e corrigido; **gravidade alta**. **Arquivos/locais:** resumos, seções 3.7–3.10 e 3.17, Tabelas 2–5, Figuras 1–11, seções de resultados/conclusão e apêndices. A versão anterior misturava resultados a 200 µs com análise incompleta de trajetória e não incluía a arrancada na tabela de verificações. A monografia agora usa os dados de 50 µs, nomes e definições coerentes, 56 sinais, limites explicitados, distância e estado final, validação dos quatro cenários, índice energético sem o rótulo de eficiência e código fonte indexado no pacote. **Efeito:** sim; valores energéticos, picos, percentuais comparativos, tabelas, gráficos e conclusões foram recalculados ou reescritos após a alteração do modelo e do passo.

## Limitações reconhecidas antes desta revisão

O manuscrito anterior já dizia que o fluxo do FOC era idealizado e vinha do modelo do motor; que não havia ensaio experimental; que apenas quatro cenários apoiavam as conclusões; que o V/f usa ação indireta com referência de 160 A e que o FOC tem saturações próprias; e que o veículo era apenas uma configuração de referência. Esses pontos não foram “corrigidos” como se fossem resultados defeituosos: foram mantidos como limites e tornados mais explícitos, com título e conclusões alinhados.

## Lista de correções prioritárias e estado

- **Aplicadas e testadas:** perdas bidirecionais da transmissão; atrito do motor separado; SOC bruto; falhas de validação como erro bloqueante; gate de descarga em 120 kW; finitude estrita e tempo crescente; teste independente de força; estado `NAO_EXECUTADO`; testes de Clarke/Park e potência; saída com 56 sinais.
- **Aplicadas ao manuscrito e aos dados:** campanha de 50 µs; convergência escalar; distâncias; energias de descarga/regeneração/líquida; velocidades e energias cinéticas finais; todas as tabelas e gráficos; figura de arquitetura; título “verificação computacional”; índice de motorização; apêndice fonte sincronizado.
- **Limites que devem continuar visíveis:** sem saturação dinâmica de descarga a 120 kW; corrente/torque não comparáveis sob limites equivalentes; sem ensaio de distância/trabalho equivalente; sem validação experimental; convergência verificada nos quatro cenários apenas por indicadores escalares.

**Execução de testes:** campanha final em MATLAB R2026a e suíte de regressão com resultado aprovado. Nenhum resultado experimental é alegado.



## Retificação final após revisão do documento renderizado

Na revisão final do DOCX e das páginas exportadas foram corrigidos defeitos que ainda persistiam na versão anteriormente considerada pronta:

- reconstrução das raízes e das estrelas em sobrescrito nas equações afetadas; remoção dos subscritos vazios nas Equações (74) e (76);
- alinhamento da Equação (17) à lei de tensão V/f do código e inclusão do limiar de 0,05 Hz; alinhamento da Equação (52) ao início de enfraquecimento de campo a 0,95 pu;
- correção da integração da energia em Wh nas Equações (26) e (74), inclusão de perdas estimadas do núcleo na Equação (53) e remoção de perda de núcleo do balanço elétrico ideal do motor na Equação (55);
- reestruturação da Tabela 1, com limites da bateria e perdas explicitados, sem divisão de rótulos ou quebra da tabela entre páginas;
- reexportação das figuras de resultados diretamente das séries brutas, em 220 dpi, com fundo branco, títulos e rótulos escuros; foram mantidos os dados, as escalas e as séries comparadas;
- uniformização do passo numérico em 50 µs e distinção entre atualização numérica de 20 kHz e frequência de chaveamento, inexistente no inversor médio;
- correção da interpretação de H1 para os três cenários nela definidos.

O PDF atualizado foi reexportado com 67 páginas. A extração encontrou zero ocorrências de quadrado substituto, ponto de interrogação invertido, quadrado vazio e caractere de substituição; as 67 páginas foram renderizadas e inspecionadas em folhas de contato, com verificação ampliada das equações e da Tabela 1. Metadados de título e autoria foram atualizados. Nenhum ensaio experimental foi realizado.

A campanha adicional sob limites equivalentes não foi executada: igualar as saturações atuais exigiria adicionar supervisão comum de torque e corrente ou alterar os algoritmos V/f e FOC avaliados. Isso mudaria o experimento e a configuração original. Os resultados permanecem limitados à configuração pareada atual; a comparação sob supervisão compartilhada fica registrada como trabalho futuro.
