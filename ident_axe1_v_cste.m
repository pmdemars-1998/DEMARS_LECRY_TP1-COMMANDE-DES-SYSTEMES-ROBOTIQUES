%% CE SCRIPT PERMET D'IDENTIFIER LES PARAMETRES DU MODELE
%% DE L'AXE 1 POUR DES MOUVEMENTS A VITESSE CONSTANTE
%% v1 G. MOREL - 2005/12/29
%% v2 V. PADOIS - 2007/10/31
%% v3 V. PADOIS - 2012/12/03

clear all; %% Efface toutes les variables existantes
load releve_vit_cste_axe1; %% Charge les relevés expérimentaux

%% Paramètres connus a priori :
kc1 = 0.0525; %% Constante de couple de l'axe 1
N1 = 4.5; %% Inverse du rapport de réduction de l'axe 1

%% Construction de la matrice Y1
for i = 1:length(i1)
    Y1(i,1:4) = [cos(q1(i)) sign(qp1(i)) qp1(i) 1];
    u1(i,1) = kc1*N1*i1(i);
end

%% Calcul des paramètres
p1 = pinv(Y1)*u1;

%% Affichage des résultats
format long

alpha1 = p1(1);
a1 = p1(2);
b1 = p1(3);
c1 = p1(4);


% Affichage des paramètres identifiés
fprintf('Paramètres identifiés pour l''axe 1 :\n');
fprintf('  - Couple de gravité (alpha1) : %.4f\n', alpha1);
fprintf('  - Frottement sec (a1) : %.4f\n', a1);
fprintf('  - Frottement visqueux (b1) : %.4f\n', b1);
fprintf('  - Frottement constant (c1) : %.4f\n', c1);

figure(1)
clf; %% Clear figure
h = plot3(q1, qp1, kc1*N1*i1, 'm');
set(h, 'LineWidth', 0.5);
hold on; %% Permet de conserver le graphique et d'en ajouter d'autres sur la même figure
h = plot3(q1, qp1, Y1*p1, 'r');
set(h, 'LineWidth', 1.5);
title('Résultats de l''identification sans filtrage');
legend('\Gamma_1 non filtre', 'modèle');
xlabel('\theta_1 (rad)');
ylabel('\theta_1^{dot} (rad/s)');
zlabel('u1');
grid on;