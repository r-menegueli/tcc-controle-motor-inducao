# Relatório curto — correções finais do PFC

**Documento revisado:** *Monografia_PFC_Verificacao_Computacional*  
**Data:** 28/10/2026

## Correções e verificações

- **Quadro 4:** a definição do índice de motorização agora apresenta `100 × ∫max(P_mec, 0)dt / ∫max(P_bat, 0)dt`, conserva a unidade `%` e o interpreta como conversão energética durante a motorização, sem atribuir a ele uma medida de eficiência regenerativa.
- **Seção 4.11:** removida a afirmação de que a descarga da bateria é dinamicamente saturada. O limite de descarga de 120 kW é uma verificação de aprovação no pós-processamento; a carga regenerativa é limitada a 50 kW durante a simulação, e o excedente é contabilizado como dissipação. As limitações dinâmicas de torque, corrente e tensão foram descritas conforme o código executável.
- **Quadros e tabelas:** revisadas as 16 tabelas. As linhas não se dividem entre páginas, os cabeçalhos se repetem nas continuações e os títulos permanecem junto às tabelas. Larguras e alinhamentos dos Quadros 4 e 5 foram ajustados sem alterar valores ou unidades.
- **PDF e equações:** o PDF final foi renderizado em 67 páginas. A inspeção ampliada identificou e corrigiu o agrupamento das Equações 3 e 4: os termos resistivos agora ficam fora das frações da derivada do fluxo. As equações numeradas foram conferidas na renderização, incluindo frações, subscritos, símbolos, limites vetoriais, transformações e equações dos controladores. As 67 páginas foram revisadas visualmente; o sumário contém 85 referências verificadas contra as páginas do PDF.
- **Consistência técnica:** confirmada a coerência documental de 50 µs/20 kHz, registro a cada 1 ms, inversor médio sem chaveamento explícito, quatro cenários quantitativos, controladores V/f e FOC, vetor de 56 sinais, hipóteses H1/H2, limites distintos de corrente e torque, limite regenerativo de 50 kW e ausência de validação experimental.

## Testes e limites

A suíte de regressão executada no MATLAB R2026a aprovou **8 de 8 casos**, incluindo perdas da transmissão, transformações de coordenadas, comportamento do SOC, gates e bloqueio de descarga acima do limite. O caso de estado confirmou que a checagem separada de compilação do Simulink é reportada como **não executada nesta rotina**; isso não substitui nem invalida as simulações da campanha já documentadas na monografia. Não houve validação experimental. Nenhum resultado científico, percentual, parâmetro ou modelo MATLAB/Simulink foi alterado nesta correção editorial.

## Limitações que permanecem

- Não há validação experimental; as conclusões são computacionais e condicionadas ao conjunto benchmark de parâmetros e ao modelo médio do inversor.
- V/f e FOC usam limites de corrente e torque diferentes. Os quatro cenários também terminam com distâncias e estados cinéticos distintos; os resultados não representam um ensaio com limites, distância e trabalho equivalentes.
- A convergência foi verificada por indicadores escalares nos quatro cenários; não houve estudo de sensibilidade paramétrica.

Esses limites estão declarados na monografia. Removê-los exigiria novas simulações com condições comuns e/ou ensaios experimentais, fora do escopo de uma correção editorial. Não foram identificados defeitos editoriais pendentes nesta revisão.
