function bloco = criar_modelo_veiculo(mdl)
%CRIAR_MODELO_VEICULO Adiciona a mesma planta longitudinal aos dois modelos.
raiz = fileparts(mfilename('fullpath'));
bloco = [mdl '/DINAMICA_LONGITUDINAL_VEICULO'];
adicionar_bloco_codigo(bloco, ...
    fullfile(raiz,'codigo_blocos','bloco_dinamica_veicular.m'),[790 315 995 425]);
set_param(bloco,'BackgroundColor','orange');
end
