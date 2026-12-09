function y = bloco_escorregamento(diag,omega_m,P)
% Escorregamento adimensional e velocidade mecanica sincrona.
omega_slip = diag(12);
omega_e = P.motor.pares_polos*omega_m+omega_slip;
omega_sync = omega_e/P.motor.pares_polos;
if abs(omega_e) > 1
    s = omega_slip/omega_e;
else
    s = 0;
end
y = [s;omega_sync];
end
