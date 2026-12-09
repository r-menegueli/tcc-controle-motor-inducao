function listar_cenarios()
%LISTAR_CENARIOS Mostra os cenarios disponiveis e suas duracoes.
C=criar_cenarios(parametros_tcc()); f=fieldnames(C);
for k=1:numel(f)
    fprintf('%-22s %7.1f s  %s\n',f{k},C.(f{k}).tempo_s(end),C.(f{k}).descricao);
end
end
