
*******************************iris data******************************************;
* on travaille à partir du fichier permanent iris de la librairie sashelp;
*ods html close; *les resultats seront stockés dans un fichier listing_iris.pdf, voir plus bas;
*options nodate;

*ods pdf file="listing_iris.pdf" notoc;  * notoc = Omit the table of contents (Bookmark list) that is produced by default when producing PDF or PDFMARK output ;
*ods pdf startpage=no; * pas de changement de page ;

data iris;
set sashelp.iris;
run;

* faire l'étude descriptive des variables du fichier iris;
* 1)voir le contenu du fichier (nombre, type des variables;
proc contents data =sashelp.iris; run;

* 2)pour les variables quantitatives : moyenne variance, covariance, corrélation,  faire un histogramme, box plot...;

proc means data =sashelp.iris; run; 

proc univariate data =sashelp.iris; histogram; run;

proc corr data =sashelp.iris cov; run;

* 3) calculer les statistiques élémentaires selon les espèces d'iris;

proc means data =sashelp.iris; by species ;run;


proc corr data =sashelp.iris cov; by species ; run;

*4)	Faire l'étude descriptive des variables qualitatives du fichier iris

pour les variables qualitatives: tri à plat,tri croisé, coefficient de cramer, chi deux de contingence 
(ici on a une seule variable quali donc seulement tri à plat, voir plus bas à la fin du fichier);  

proc freq data = sashelp.iris; 
tables species ;*(SEPALL SEPALW PETALL PETALW)/chisq cellchi2 expected deviation;
run;

*représentation graphique des var qualitatives;

PROC GCHART DATA=sashelp.iris;
VBAR species ;
*HBAR species;
PIE species;
RUN;

*4) faire l'acp avec les variables quantitatives on conservera les composantes principales dans un fichier permanent;

proc princomp data = sashelp.iris  outstat=eltpr   out=comp_tot  ; 
run;

* le fichier eltpr (sortie de l'option outstat=) contient les résultats des statistiques de base de l'ACP moyenne corrélation valeurs propres et vecteurs propres;
PROC PRINT data = eltpr; RUN;

*le fichier comp_tot (sortie de l'option out=) contient les données initiales et les composantes principales;
PROC PRINT data = comp_tot; RUN;

data composantes;
set comp_tot;
keep prin1-prin4;
run;
proc print; run;

*5) exporter ce fichier pour l'utiliser sous R;
* on passe par l'assistant d'exportation et on récupère le script;


PROC EXPORT DATA= COMPOSANTES 
            OUTFILE= "C:\COPIE NIANG DELL 11 DECEMBRE 2019\NIANG\ENSEIGNEMENT\STA201_2015_2016\c
omp_iris.txt" 
            DBMS=TAB LABEL REPLACE;
     PUTNAMES=YES;
RUN;

*on ne conserve que les 2 premières composantes principales option n=2, pour représenter les individus et les variables, option plots=all, uniquement les 
individus option plots=scores;

proc princomp data = sashelp.iris outstat=eltpr2 out=comp2 n=2 plots=all; 
run;

proc princomp data = sashelp.iris outstat=eltpr2 n= 2 out=comp2  plots=(pattern(circles) all);
run;

 
 *Analyse factorielle discriminante; 

proc candisc data=sashelp.iris out=outcan ;
   class Species;
   var SepalLength SepalWidth PetalLength PetalWidth;
run;


proc print; run;

*c'estplus joli comme ça!!!;

proc template;
   define statgraph scatter;
      begingraph / attrpriority=none;
         entrytitle 'Fisher (1936) Iris Data';
         layout overlayequated / equatetype=fit
            xaxisopts=(label='Principal Component 1')
            yaxisopts=(label='Principal Component 2');
            scatterplot x=Prin1 y=Prin2 / group=species name='iris'
                                        markerattrs=(size=7px);
            layout gridded / autoalign=(topright topleft);
               discretelegend 'iris' / border=false opaque=false;
            endlayout;
         endlayout;
      endgraph;
   end;
run;

proc sgrender data=comp2 template=scatter;
run;
proc template;
   define statgraph scatter;
      begingraph / attrpriority=none;
         entrytitle 'Fisher (1936) Iris Data';
         layout overlayequated / equatetype=fit
            xaxisopts=(label='Canonical Variable 1')
            yaxisopts=(label='Canonical Variable 2');
            scatterplot x=Can1 y=Can2 / group=species name='iris'
                                        markerattrs=(size=3px);
            layout gridded / autoalign=(topright topleft);
               discretelegend 'iris' / border=false opaque=false;
            endlayout;
         endlayout;
      endgraph;
   end;
run;

proc sgrender data=outcan template=scatter;
run;


