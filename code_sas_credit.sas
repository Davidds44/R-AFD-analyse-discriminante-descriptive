*IMPORTATION DES DONNEES;

PROC IMPORT OUT= WORK.credit 
            DATAFILE= "C:\NIANG\ENSEIGNEMENT\credit-no-accent.txt" 
            DBMS=TAB REPLACE;
     GETNAMES=YES;
     DATAROW=2; 
RUN;

*SUPPRESSION DES VAR INUTILES POUR POUVOIR UTILISER _ALL_ DANS LA PROC FREQ;
data credit1; set credit; drop  kiden continue_1 continue_2;run;

*ETUDES UNIDIMENSIONNELLES;
ods graphics on;

PROC GCHART DATA=credit1;
PIE Age_du_client	Situation_familiale	Anciennete	Domiciliation_du_salaire / slice=outside percent=outside;
vbar Moyenne_des_mouvements	Cumul_des_debits	Autorisation_de_decouvert	
Interdiction_de_chequier typeclient  /  raxis=axis1
gaxis=axis2;  run;

/*Cette proc nous permet d'afficher plusieurs graphs sur une même page*/ 
proc greplay igout=work.gseg tc=sashelp.templt
             template=U2d1s nofs;
   treplay 1:gchart2 2:gchart 3:gchart14  ;
run;
quit;	

*ETUDES BIDIMENSIONNELLES;
proc freq data = credit1;
table typeclient*_ALL_ /chisq; run; *CHISQ FAIT LES TESTS;

proc freq data = credit1;
table typeclient*_ALL_ /expected cellchi2 chisq; *CHISQ FAIT LES TESTS;
 *output out=ChiSqData n nmiss pchi lrchi;
run; 

*ETUDES MULTIDIMENSIONNELLES: ACM INITIALE POUR SAVOIR COMBIEN D4AXES RETENIR POUR INTERPRETATION;

proc corresp data=Credit1 observed short  outc=comp3 mca;
           tables Typeclient Age_du_client Situation_familiale Anciennete Domiciliation_du_salaire Domiciliation_de_lepargne Profession 
					Moyenne_en_cours Moyenne_des_mouvements Cumul_des_debits Autorisation_de_decouvert Interdiction_de_chequier;
   run;


   proc print data = comp3; run;
   
  

proc corresp data=Credit1 observed short  outc=comp4 binary;
           tables Typeclient Age_du_client Situation_familiale Anciennete Domiciliation_du_salaire Domiciliation_de_lepargne Profession Moyenne_en_cours Moyenne_des_mouvements Cumul_des_debits Autorisation_de_decouvert Interdiction_de_chequier;
   run;

 proc print data = comp4; run;


*ACM SUR LES VAR QUALI SANS TYPECLIENT ON GARDE LES 24 FACTEURS DANS UN FICHIER SORTIE;

proc corresp data = credit1 MCA outc=sortiemca n=24  noprint ;*on fait acm sur burt, on a donc que les profils colonnes;
tables Age_du_client	Situation_familiale	Anciennete	Domiciliation_du_salaire	Domiciliation_de_lepargne	
Profession	Moyenne_en_cours	Moyenne_des_mouvements	Cumul_des_debits	Autorisation_de_decouvert	
Interdiction_de_chequier typeclient;
run;


*ACM SUR LES VAR QUALI SANS TYPECLIENT ON GARDE LES 24 FACTEURS DANS UN FICHIER SORTIE;
proc corresp data = credit1 binary outc=sortiebinary  n=24 noprint  nocolumn; *pour avoir les résultats pour les lignes on utilise binary et nocolumn;
tables Age_du_client	Situation_familiale	Anciennete	Domiciliation_du_salaire	Domiciliation_de_lepargne	
Profession	Moyenne_en_cours	Moyenne_des_mouvements	Cumul_des_debits	Autorisation_de_decouvert	
Interdiction_de_chequier typeclient;
supplementary TYPECLIENT;
run;
PROC PRINT data = sortiebinary; RUN;
PROC PRINT data = sortiemca; RUN;

ods graphics off;


*SORTIEBINARY CONTIENT EN PLUS DES INDIVIDUS D'AUTRES ELEMENTS ON LES SUPPRIME;
data resu_acm; set sortiebinary;
keep dim1-dim24;
if _TYPE_ ='OBS';

run;

/*PROC PRINT data = resu_acm; RUN;*/

*IL FAUT AJOUTER LA CIBLE POUR AVOIR LE FICHIER ENTREE DE LA DISCRIM;
data cible;
set credit;
keep kiden typeclient;
run;

data fich_tot;
merge cible resu_acm;
run;

*AFD DISQUAL;
proc candisc data =fich_tot;
class typeclient;
var dim1-dim24;
run;

* DISCRIMINATION BAYESIENNE;
PROC DISCRIM DATA= FICH_TOT all crossvalidate;
class typeclient;
var dim1-dim24;
run;

*analyse discrimante  décisionnelle méthode explicative ici on test les méthodes non paramétrique pas d'hypothèse normalité; 
proc discrim data=FICH_TOT method = npar k=5 crossvalidate ; 
var DIM1-DIM24 ; 
class TYPECLIENT;
run; 
proc discrim data=FICH_TOT method = npar R=0.14 crossvalidate ; 
var DIM1-DIM24 ; 
class TYPECLIENT;run;

* sélection pas à pas des variables ;

PROC STEPDISC DATA= FICH_TOT  fw; * ascendante;
class typeclient;
var dim1-dim24;
run;


PROC STEPDISC DATA= FICH_TOT  bw; *descendante;
class typeclient;
var dim1-dim24;
run;


PROC STEPDISC DATA= FICH_TOT  sw; * stepwise;
class typeclient;
var dim1-dim24;
run;

