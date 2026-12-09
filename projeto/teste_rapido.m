function [R,T] = teste_rapido()
%TESTE_RAPIDO Constroi, simula a arrancada, valida e gera graficos.
verificar_projeto(false);
criar_todos_modelos();
[R,~] = executar_simulacoes({'arrancada'});
validar_resultados(R,true);
[T,~] = analisar_resultados(R,true);
fprintf('\nTeste rapido concluido. Veja resultados/ e figuras/.\n');
end
