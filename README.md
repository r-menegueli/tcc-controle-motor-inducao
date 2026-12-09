# Controle V/f e FOC para tração de veículo elétrico

Projeto Final de Curso em Engenharia Elétrica de Rogério Eduardo Moreira Menegueli, IFSP Câmpus Sertãozinho. O estudo compara o controle escalar tensão-frequência (V/f) com o controle vetorial orientado pelo campo (FOC) em um acionamento com motor de indução trifásico.

[Leia a monografia](monografia/Monografia_Rogerio_Menegueli.pdf) · [Código e modelos](projeto/) · [Resultados e verificações](projeto/RESULTADOS_VALIDACAO.md)

## Plataforma de simulação

O projeto integra modelos do motor, inversor médio, bateria, transmissão e dinâmica longitudinal do veículo. A planta é comum às duas estratégias. As rotinas MATLAB montam os diagramas no Simulink, configuram cenários e parâmetros, executam ensaios e calculam os indicadores.

Os ensaios selecionados abrangem arrancada, degrau de carga, subida de 8 graus e desaceleração regenerativa. A comparação considera seguimento de velocidade, corrente, torque, perdas e energia da bateria.

## Diagramas

Os diagramas abaixo ilustram os modelos apresentados na monografia.

![Modelo V/f](monografia/imagens/modelo_vf.png)

![Modelo FOC](monografia/imagens/modelo_foc.png)

## Executar

Requer MATLAB R2026a e Simulink. Abra uma cópia da pasta projeto no MATLAB e execute:

    addpath(fullfile(pwd, 'tests'))
    verificar_projeto(true)
    resultadosTestes = run_regression_tests();
    assert(all(strcmp(resultadosTestes.Resultado, 'APROVADO')))
    cenarios = {'arrancada', 'degrau_carga', 'subida_acentuada', 'desaceleracao'};
    [resultados, indicadores, relatorio] = executar_e_analisar(cenarios);

As rotinas podem gerar ou sobrescrever resultados e figuras na cópia em execução. O [README do projeto](projeto/README.md) descreve os demais comandos.

## Resultados e versões

A monografia apresenta a campanha original com passo de 200 µs. A pasta projeto corresponde à versão de auditoria indicada pelo autor, que registra uma campanha posterior com passo de 50 µs e verificações adicionais. Por isso, os resultados numéricos dessas campanhas devem ser consultados nas respectivas fontes. A documentação de [validação computacional](projeto/RESULTADOS_VALIDACAO.md) descreve as verificações da versão de projeto.

O estudo usa modelos simplificados e os resultados são de simulação. O fluxo do rotor é fornecido pelos estados internos do modelo para o FOC, e os mecanismos de limitação de corrente e torque diferem entre os controles. As hipóteses de modelagem e os dados necessários para validação física estão em [arquitetura e metodologia](projeto/ARQUITETURA_E_METODOLOGIA.md) e [parâmetros para validação física](projeto/PARAMETROS_FALTANTES.md).

## Autoria

Rogério Eduardo Moreira Menegueli. Orientação do Prof. Dr. Daniel Petean.
