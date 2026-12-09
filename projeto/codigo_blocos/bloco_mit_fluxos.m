function [mit,estado_next] = bloco_mit_fluxos(vab,omega_m,estado,P)
% Motor de inducao gaiola em referencial estacionario alfa-beta.
% Estados: fluxos de estator e rotor. Integracao Runge-Kutta de 4a ordem.
% RK4 evita o crescimento numerico espurio do termo de rotacao j*omega*psi.
Ts=P.sim.Ts_s;
k1=derivadas_fluxo(estado,vab,omega_m,P);
k2=derivadas_fluxo(estado+0.5*Ts*k1,vab,omega_m,P);
k3=derivadas_fluxo(estado+0.5*Ts*k2,vab,omega_m,P);
k4=derivadas_fluxo(estado+Ts*k3,vab,omega_m,P);
x=estado+(Ts/6)*(k1+2*k2+2*k3+k4);
psa=x(1); psb=x(2); pra=x(3); prb=x(4);
D = P.motor.Ls_H*P.motor.Lr_H-P.motor.Lm_H^2;
isa = (P.motor.Lr_H*psa-P.motor.Lm_H*pra)/D;
isb = (P.motor.Lr_H*psb-P.motor.Lm_H*prb)/D;
ira = (-P.motor.Lm_H*psa+P.motor.Ls_H*pra)/D;
irb = (-P.motor.Lm_H*psb+P.motor.Ls_H*prb)/D;
ia = isa;
ib = -0.5*isa+sqrt(3)*0.5*isb;
ic = -0.5*isa-sqrt(3)*0.5*isb;
Te = 1.5*P.motor.pares_polos*(psa*isb-psb*isa);
Pcu_s = 1.5*P.motor.Rs_Ohm*(isa^2+isb^2);
Pcu_r = 1.5*P.motor.Rr_Ohm*(ira^2+irb^2);
Wmag = 0.75*(isa*psa+isb*psb+ira*pra+irb*prb);
mit = [ia;ib;ic;Te;Pcu_s;Pcu_r;hypot(pra,prb);hypot(psa,psb); ...
    isa;isb;pra;prb;Wmag];
estado_next=[psa;psb;pra;prb];
end

function dx=derivadas_fluxo(x,vab,omega_m,P)
D=P.motor.Ls_H*P.motor.Lr_H-P.motor.Lm_H^2;
isa=(P.motor.Lr_H*x(1)-P.motor.Lm_H*x(3))/D;
isb=(P.motor.Lr_H*x(2)-P.motor.Lm_H*x(4))/D;
ira=(-P.motor.Lm_H*x(1)+P.motor.Ls_H*x(3))/D;
irb=(-P.motor.Lm_H*x(2)+P.motor.Ls_H*x(4))/D;
wr=P.motor.pares_polos*omega_m;
dx=zeros(4,1);
dx(1)=vab(1)-P.motor.Rs_Ohm*isa;
dx(2)=vab(2)-P.motor.Rs_Ohm*isb;
dx(3)=-P.motor.Rr_Ohm*ira-wr*x(4);
dx(4)=-P.motor.Rr_Ohm*irb+wr*x(3);
end
