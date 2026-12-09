function [R,T,relatorio] = executar_e_analisar(selecao)
%EXECUTAR_E_ANALISAR Fluxo completo: simular, validar, analisar e plotar.
if nargin < 1, selecao = []; end
[R,~] = executar_simulacoes(selecao);
validar_resultados(R,true);
[T,relatorio] = analisar_resultados(R,true);
end
