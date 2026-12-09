function arquivos = criar_todos_modelos()
%CRIAR_TODOS_MODELOS Constroi os dois modelos comparaveis.
arquivos = {criar_modelo_vf(),criar_modelo_foc()};
fprintf('Modelos criados:\n  %s\n  %s\n',arquivos{1},arquivos{2});
end
