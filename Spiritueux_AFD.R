# Création du dataset
vins <- data.frame(
  ANNEE = as.factor(c(1924,1925,1926,1927,1928,1929,1930,1931,1932,1933,
                      1934,1935,1936,1937,1938,1939,1940,1941,1942,1943,
                      1944,1945,1946,1947,1948,1949,1950,1951,1952,1953,
                      1954,1955,1956,1957)),
  
  TEMP = c(3064,3000,3155,3085,3245,3267,3080,2974,3038,3318,
           3317,3182,2998,3221,3019,3022,3094,3009,3227,3308,
           3212,3361,3061,3478,3126,3458,3252,3052,3270,3198,
           2904,3247,3083,3043),
  
  SOLEIL = c(1201,1053,1133,970,1258,1386,966,1189,1103,1310,
             1362,1171,1102,1424,1230,1285,1329,1210,1331,1366,
             1289,1444,1175,1317,1248,1508,1361,1186,1399,1259,
             1164,1277,1195,1208),
  
  CHAL = c(10,11,19,4,36,35,13,12,14,29,
           25,28,9,21,16,9,11,15,21,24,
           17,25,12,42,11,43,26,14,24,20,
           6,19,5,14),
  
  PLUIES = c(361,338,393,467,294,225,417,488,677,427,
             326,326,349,382,275,303,339,536,414,282,
             302,253,261,259,315,286,346,443,306,367,
             311,375,441,371),
  
  QUALITE = as.factor(c(2,3,2,3,1,1,3,3,3,2,
                        1,3,3,1,2,2,2,3,2,1,
                        2,1,2,1,2,1,2,3,1,1,
                        3,1,3,3))
)
# Affichage du dataset
print(vins)
# Affichage des dimensions du dataset
print(dim(vins))
# Affichage des variables du dataset
print(names(vins))
# Affichage des types de variables du dataset
print(sapply(vins, class))
# Affichage des statistiques descriptives du dataset
print(summary(vins))
# Affichage des corrélations du dataset
print(cor(vins[, sapply(vins, is.numeric)]))

# Tri des vins par qualité
vins <- vins[order(vins$QUALITE), ]

# Affichage des statistiques descriptives du dataset trié
summary(vins)

sd(vins$TEMP)
var(vins$TEMP)

# moyenne / variance / écart type
library(dplyr)

vins %>%
  summarise(across(TEMP:PLUIES,
                   list(mean = mean,
                        sd = sd,
                        var = var)))

# statistiques par qualité

vins %>%
  group_by(QUALITE) %>%
  summarise(across(TEMP:PLUIES,
                   list(mean = mean,
                        sd = sd,
                        var = var)))

# 4. Analyse en composantes principales (ACP)

# variables quantitatives
X <- vins[,c("TEMP","SOLEIL","CHAL","PLUIES")]

# ACP
acp <- prcomp(X, scale. = TRUE)

summary(acp)

# 5. Visualisation de l'ACP

library(factoextra)

fviz_pca_ind(acp,
             geom = "point",
             habillage = vins$QUALITE,
             addEllipses = TRUE)

fviz_pca_var(acp)


# garder seulement 2 composantes

acp2 <- prcomp(X, scale.=TRUE)

fviz_pca_biplot(acp2,
                habillage = vins$QUALITE)

# 6. Analyse discriminante (équivalent proc candisc)

library(MASS)

lda_model <- lda(QUALITE ~ TEMP + SOLEIL + CHAL + PLUIES, data = vins)

lda_model

# Version avec 3 variables seulement :
lda_model2 <- lda(QUALITE ~ TEMP + SOLEIL + PLUIES, data = vins)

lda_model2

# 7. Sélection de variables (équivalent stepdisc)

library(MASS)

full <- lda(QUALITE ~ TEMP + SOLEIL + CHAL + PLUIES, data=vins)

step_model <- stepAIC(
  lm(as.numeric(QUALITE) ~ TEMP + SOLEIL + CHAL + PLUIES, data=vins),
  direction="both"
)

step_model

library(olsrr)
ols.fit = lm(as.numeric(vins$QUALITE) ~ TEMP + SOLEIL + CHAL + PLUIES, data=vins)


# backward
back.aic = ols_step_backward_aic(ols.fit, details = T)

back.aic

plot(back.aic)
back.aic$predictors  # variables éliminées
sel.back = names(back.aic$model$model)[-1] # variables sélectionnées
sel.back
back.coef = back.aic$model$coeff

#forward
forw.aic = ols_step_forward_aic(ols.fit, details = T)
forw.aic
plot(forw.aic)

# stepwise
step.aic = ols_step_both_aic(ols.fit, details = T)
step.aic  
plot(step.aic)

#  8. Discrimination linéaire (LDA)

pred <- predict(lda_model)

table(vins$QUALITE, pred$class)

#validation croisée
lda_cv <- lda(QUALITE ~ TEMP + SOLEIL + CHAL + PLUIES,
              data=vins,
              CV=TRUE)

table(vins$QUALITE, lda_cv$class)

#  9. Discrimination quadratique (QDA)

qda_model <- qda(QUALITE ~ TEMP + SOLEIL + PLUIES, data=vins)

pred_qda <- predict(qda_model)

table(vins$QUALITE, pred_qda$class)

# 10. k plus proches voisins (KNN)

library(class)

X <- scale(vins[,c("TEMP","SOLEIL","PLUIES")])

knn_pred <- knn(train=X,
                test=X,
                cl=vins$QUALITE,
                k=3)

table(vins$QUALITE, knn_pred)


#  11. Méthode à noyau (kernel)

library(kernlab)

model_kernel <- ksvm(QUALITE ~ TEMP + SOLEIL + PLUIES,
                     data=vins,
                     kernel="rbfdot")

pred_kernel <- predict(model_kernel)

table(vins$QUALITE, pred_kernel)
