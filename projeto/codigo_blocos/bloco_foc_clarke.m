function iab = bloco_foc_clarke(iabc)
% Transformada de Clarke com convencao de amplitude invariante.
ia = iabc(1); ib = iabc(2);
iab = [ia;(ia+2*ib)/sqrt(3)];
end
