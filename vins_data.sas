/*TEMPERAT = somme des températures moyennes journalières (°C) 
SOLEIL = Durée d’insolation (h)
CHALEUR = Nombre de jours de grande chaleur
PLUIE = hauteur de pluie en (mm)
QUALITÉ: 1 = BON, 2 = MOYEN et 3 = MÉDIOCRE */
*première étape: création de la table SAS sur laquelle s'appliquent les méthodes;
* les noms des variables qualitatives sont suivis de $;

DATA VINS; 
INPUT ANNEE $ TEMP SOLEIL CHAL PLUIES QUALITE $;
CARDS;
1924 3064 1201 10 361 2
1925 3000 1053 11 338 3
1926 3155 1133 19 393 2
1927 3085 970 4 467 3
1928 3245 1258 36 294 1
1929 3267 1386 35 225 1
1930 3080 966 13 417 3
1931 2974 1189 12 488 3
1932 3038 1103 14 677 3
1933 3318 1310 29 427 2
1934 3317 1362 25 326 1
1935 3182 1171 28 326 3
1936 2998 1102 9 349 3
1937 3221 1424 21 382 1
1938 3019 1230 16 275 2
1939 3022 1285 9 303 2
1940 3094 1329 11 339 2
1941 3009 1210 15 536 3
1942 3227 1331 21 414 2
1943 3308 1366 24 282 1
1944 3212 1289 17 302 2
1945 3361 1444 25 253 1
1946 3061 1175 12 261 2
1947 3478 1317 42 259 1
1948 3126 1248 11 315 2
1949 3458 1508 43 286 1
1950 3252 1361 26 346 2
1951 3052 1186 14 443 3
1952 3270 1399 24 306 1
1953 3198 1259 20 367 1
1954 2904 1164 6 311 3
1955 3247 1277 19 375 1
1956 3083 1195 5 441 3
1957 3043 1208 14 371 3
;
run;

************************************************************************************************************; * on trie les observations selon la variable qualité, on pourra ensuite faire des analyses par niveau de qualité;
proc sort data=vins;
by qualite;
run;
*****************************************************************************;
* statistique de base;
proc means data=vins;
run;
proc means data=vins mean std var;
run; 

proc means data=vins vardef=N mean std var;
* option vardef =N sinon SAS calcule l'estimation sans biais de la variance en divisant par n-1 et pas n;
run;

proc means data=vins vardef=N mean std var;
by qualite;
run;

*****************************************************************************;
*ACP ;
proc princomp data=vins outstat=eltpr out=compr;
run; 

proc print data =eltpr;
run; 
proc print data =compr;
run; 
run;
*ACP on ne conserve que les 2 premières composantes principales option n=2,
pour représenter les individus et les variables, option plots=all,
uniquement les individus option plots=scores;
proc princomp data = vins outstat=eltpr2 out=comp2 n=2 plots=all ;
run;

proc princomp data = vins outstat=eltpr2 out=comp2 n=2 plots=score PLOTS=PATTERN(VECTOR);
run;
proc princomp data = vins outstat=eltpr3 out=comp3 n=4 PLOTS=PATTERN(VECTOR) plots(ncomp=3)=all ;
run;

*on visualise les modalités de la variable qualité;
proc template; 
    define statgraph scatter;
        begingraph / attrpriority=none; 
            entrytitle 'Vine Data'; 
            layout overlayequated / equatetype=fit
                xaxisopts=(label='Principal Component 1') 
                yaxisopts=(label='Principal Component 2');
                scatterplot x=Prin1 y=Prin2 / group=qualite name='vins' markerattrs=(size=10px);
                layout gridded / autoalign=(topright topleft);
                    discretelegend 'vins' / border=false opaque=false;
                endlayout;
            endlayout; 
        endgraph; 
    end; 
run;

proc sgrender data=comp2 template=scatter;
run;

************************Analyse factorielle discriminante***********;
proc candisc data = vins all ; 
class QUALITE; 
var TEMP--PLUIES;
run;

proc candisc data = vins ; 
class QUALITE;
var TEMP SOLEIL PLUIES; 
* on se restreint aux trois variables sans chaleur; 
run;

/* procédure de sélection pas à pas*/

proc stepdisc data = vins fw ; * ascendante; var TEMP--PLUIES; class QUALITE;
    
proc stepdisc data = vins bw ; * descendante; var TEMP--PLUIES; class QUALITE;
    
proc stepdisc data = vins sw; * stepwise; var TEMP--PLUIES; class QUALITE; run;


*DISCRIMINATION BAYESIENNE LINEAIRE QUADRATIQUE NON PARAMETRIQUE; 
*pool=yes egalité des matrices de variance c'est à dire analyse discriminante linéaire 
avec hypothèse de normalité ce sont les valeurs par défaut list donne pour toutes les observations
les proba de chaque classe, une * pour indiquer les mal classées,
on peut utiliser listerr pour avoir uniquement les mal classées outstat= statlin
permet de stocker tous les résultats dans le fichier sas nommé satlin
que l'on imprime crossvalidate permet de faire une estimation du pourcentage de mal classés
par validation croisée;

proc discrim data=vins method=normal pool=yes list crossvalidate outstat= statlin; class QUALITE; var TEMP--PLUIES; proc print data = statlin; run;

proc discrim data=vins method=normal listerr crossvalidate outstat= statlin; class QUALITE; var TEMP SOLEIL PLUIES; 
* on se restreint aux trois variables sans chaleur; run;

proc discrim data=vins method=normal pool=test list crossvalidate; 
* pool=test on fait d'abord le test de bartlett seuil par défaut 0.01; class QUALITE; var TEMP SOLEIL PLUIES;run;

proc discrim data=vins method=normal pool=test listerr crossvalidate slpool= 0.05;
* on peut changer le seuil; class QUALITE; var TEMP SOLEIL PLUIES; run;

*QUADRATIQUE option pool=no; 
proc discrim data=vins method=normal pool=no listerr crossvalidate;
class QUALITE; var TEMP SOLEIL PLUIES; run;


*The k-nearest-neighbor method assumes the default of POOL=YES,
and the POOL=TEST option cannot be used with the METHOD=NPAR option;

proc discrim data=vins method=npar Kernel=normal R=0.3 list crossvalidate outstat= statkern;
class QUALITE; var TEMP SOLEIL PLUIES; *var TEMP--PLUIES; proc print; run;

proc discrim data=vins method=npar K=3 list crossvalidate ;
class QUALITE; var TEMP SOLEIL PLUIES; *var TEMP--PLUIES; run;
