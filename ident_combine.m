%% CE SCRIPT PERMET D'IDENTIFIER LES PARAMETRES DES
%% TERMES DE COUPLAGE POUR LES AXES 1 et 2
%% v1 G. MOREL - 2005/12/29
%% v2 V. PADOIS - 2007/10/31
%% v3 V. PADOIS - 2012/12/03

clear all;
load releve_mvts_combines;

%% constantes connues
kc1=0.0525;
N1=20.25;
kc2=0.0525;
N2=4.5;

%% Parametres identifies à vitesse constante avec les données filtrées
%% Pour l'axe 1 : 
Y1 = [cos(q1) sign(qpfil1) qpfil1 ones(length(q1),1)] ;
u1 = kc1 * N1 * ifil1;

p1f = pinv(Y1) * u1 ;

alpha1 = p1f(1);
a1= p1f(2);
b1=p1f(3);
c1=p1f(4);


%% Pour l'axe 2 :
Y2 = [cos(q2) sign(qpfil2) qpfil2 ones(length(q2),1)];
u2 = kc2 * N2 * ifil2;

p2f = pinv(Y2) * u2;

alpha2 = p2f(1);
a2 = p2f(2);
b2 = p2f(3);
c2 = p2f(4);


% Affichage des paramètres identifiés
fprintf('Paramètres identifiés pour l''axe 1 :\n');
fprintf('  - Couple de gravité (alpha1) : %.4f\n', alpha1);
fprintf('  - Frottement sec (a1) : %.4f\n', a1);
fprintf('  - Frottement visqueux (b1) : %.4f\n', b1);
fprintf('  - Frottement constant (c1) : %.4f\n', c1);

fprintf('\nParamètres identifiés pour l''axe 2 :\n');
fprintf('  - Couple de gravité (alpha2) : %.4f\n', alpha2);
fprintf('  - Frottement sec (a2) : %.4f\n', a2);
fprintf('  - Frottement visqueux (b2) : %.4f\n', b2);
fprintf('  - Frottement constant (c2) : %.4f\n', c2);

%% identification à partir des données filtrées
for(i=1:length(t)) 

    delta = q2(i) - q1(i);
    Z(2*i-1:2*i,1:3) = [qppfil1(i), qppfil2(i)*cos(delta) - (qpfil2(i)^2)*sin(delta), 0;
        0, qppfil1(i)*cos(delta) + (qpfil1(i)^2).*sin(delta), qppfil2(i)];
    u(2*i-1,1) = N1*kc1*ifil1(i) - alpha1*cos(q1(i)) - (a1*sign(qpfil1(i)) + b1*qpfil1(i) + c1);
    u(2*i,1) = N2*kc2*ifil2(i) - alpha2*cos(q2(i)) - (a2*sign(qpfil2(i)) + b2*qpfil2(i) + c2);
    
end

p = pinv(Z) * u;
format long

% reconstruction du modele complet
p1 = p(1); % inertia axis 1
p2 = p(2); % coupling term h
p3 = p(3); % inertia axis 2

% Affichage des paramètres de couplage identifiés à partir des données
% filtrées
fprintf('\nParamètres de couplage estimés à partir des données filtrées :\n');
fprintf('  - Inertie axe 1 (I01 + m2l2^2 + Ia1) : %.4f\n', p1);
fprintf('  - Terme de couplage (h) : %.4f\n', p2);
fprintf('  - Inertie axe 2 (I02 + Ia2) : %.4f\n', p3);

% Reconstruction du modèle
for(i=1:length(t)) 
    %% couple d'inertie
    ciner(2*i-1,1) = p1*qppfil1(i) + p2*cos(delta)*qppfil2(i);
    ciner(2*i,1) = p3*qppfil2(i) + p2*cos(delta)*qppfil1(i);
    %% couple centrifuge
    ccentri(2*i-1,1) = -p2*sin(delta)*(qpfil2(i)^2);
    ccentri(2*i,1) = p2*sin(delta)*(qpfil1(i)^2);
    %% couple de gravite
    cgravi(2*i-1,1) = alpha1*cos(q1(i));
    cgravi(2*i,1) = alpha2*cos(q2(i));
    %% couple de frottements
    cfrott(2*i-1,1) = a1*sign(qpfil1(i)) + b1*qpfil1(i) + c1;
    cfrott(2*i,1) = a2*sign(qpfil2(i)) + b2*qpfil2(i) + c2;

    %% couple total
    ctotal(2*i-1:2*i,1)=ciner(2*i-1:2*i,1)+ccentri(2*i-1:2*i,1)+cgravi(2*i-1:2*i,1)+cfrott(2*i-1:2*i,1);
end

%% Affichage des commandes.
figure(1) %% pour l'axe 1
clf
hold on
grid on
h=plot(t,N1*kc1*i1,'y');
h=plot(t,N1*kc1*ifil1,'b');
set(h,'LineWidth',1.5);
h=plot(t,ciner(1:2:length(ctotal)),'r');
set(h,'LineWidth',1.5);
h=plot(t,cgravi(1:2:length(ctotal)),'m');
set(h,'LineWidth',1.5);
h=plot(t,ccentri(1:2:length(ctotal)),'k');
set(h,'LineWidth',1.);
h=plot(t,cfrott(1:2:length(ctotal)),'g');
set(h,'LineWidth',1.);
h=plot(t,ctotal(1:2:length(ctotal)),'c--');
set(h,'LineWidth',1.5);
legend('\Gamma_1 mesure','\Gamma_1 filtre','inertie','gravite','centrifuge','frottements','modele total');
title('Resultats axe 1 ; identification a partir de donnees filtrees');
figure(2)  %% pour l'axe 2
clf
hold on
grid on
h=plot(t,N2*kc2*i2,'y');
h=plot(t,N2*kc2*ifil2,'b');
set(h,'LineWidth',1.5);
h=plot(t,ciner(2:2:length(ctotal)),'r');
set(h,'LineWidth',1.5);
h=plot(t,cgravi(2:2:length(ctotal)),'m');
set(h,'LineWidth',1.5);
h=plot(t,ccentri(2:2:length(ctotal)),'k--');
set(h,'LineWidth',1);
h=plot(t,cfrott(2:2:length(ctotal)),'g');
set(h,'LineWidth',1);
h=plot(t,ctotal(2:2:length(ctotal)),'c--');
set(h,'LineWidth',1.5);
legend('\Gamma_2 mesure','\Gamma_2 filtre','inertie','gravite','centrifuge','frottements','modele total');
title('Resultats axe 2 ; identification a partir de donnees filtrees');
