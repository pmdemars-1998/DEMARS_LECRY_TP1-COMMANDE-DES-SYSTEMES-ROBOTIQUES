%% CE SCRIPT PERMET D'IDENTIFIER LES PARAMETRES DU MODELE
%% DE L'AXE 2 POUR DES MOUVEMENTS A VITESSE CONSTANTE
%% v1 G. MOREL - 2005/12/29
%% v2 V. PADOIS - 2007/10/31
%% v3 V. PADOIS - 2012/12/03

clear all; %% efface toutes les variables existantes
load releve_vit_cste_axe2; %% charge les releves experimentaux

%% Parametres connus a priori:
kc2=0.0525; %% constante de couple de l'axe 2.
N2=4.5; %% inverse du rapport de reduction de l'axe 2.



%% Construction de la matrice Y2.
for(i=1:length(i2)) , %% length(i2) = nombre d'echantillons.
    Y2(i,1:4) = [ cos(q2(i)) sign(qp2(i)) qp2(i) 1 ];
    u2(i,1) = kc2*N2*i2(i);
end


%% Calcul des parametres
p2=pinv(Y2)*u2;



%% Affichage des resultats.
format long
alpha2 = p2(1);
a2 = p2(2);
b2 = p2(3);
c2 = p2(4);


% Affichage des paramètres identifiés
fprintf('Paramètres identifiés pour l''axe 1 :\n');
fprintf('  - Couple de gravité (alpha1) : %.4f\n', alpha2);
fprintf('  - Frottement sec (a1) : %.4f\n', a2);
fprintf('  - Frottement visqueux (b1) : %.4f\n', b2);
fprintf('  - Frottement constant (c1) : %.4f\n', c2);

figure(1)
clf; %% clear figure
h=plot3(q2,qp2,kc2*N2*i2,'m');
set(h,'LineWidth',0.5);
hold on; %% permet de conserver le graphique et d'en ajouter d'autres sur la meme fig.
h=plot3(q2,qp2,Y2*p2,'r');
set(h,'LineWidth',1.5);
title('Resultats de l''identification sans filtrage');
legend('\Gamma_2 non filtre', 'modele');
xlabel('\theta_2 (rad)');
ylabel('\theta_2^{dot} (rad/s)');
zlabel('u2');
grid on;


figure (2)
h=plot(qp2)
set(h,'LineWidth',1.5);
title('Tracée de la vitesse de rotation de l''axe 2');
legend('\theta_2^{dot}');
grid on;
figure (3)
h=plot(q2,i2,q2,ifil2)
set(h,'LineWidth',1.5);
title("Tracé de i2 en fonction de \theta_2");
legend('i2','i2 filtré');
grid on;
figure (4)
plot3(q2,qp2,ifil2, 'LineWidth', 2);
xlabel('\theta_2 (rad)');
ylabel('\theta_2^{dot} (rad/s)');
zlabel('i2 filtré (A)');
title('Trace de i2 filtré en fonction de \theta_2 et \theta_2^{dot}')
grid on;
