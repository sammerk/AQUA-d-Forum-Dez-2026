# Messmodelle und Messinvarianz: Holzinger & Swineford (1939) in lavaan
# Extrahiert aus messinvarianz-holzinger.qmd
# Ausführung in webR: https://webr.r-wasm.org/latest/


library(lavaan)
library(knitr)

HS <- HolzingerSwineford1939

# Modelle (τ-Restriktionen, Labels a, b, e)
mod_tau_parallel <- "
eta =~ a*x1 + a*x2 + a*x3
x1 ~ b*1
x2 ~ b*1
x3 ~ b*1
x1 ~~ e*x1
x2 ~~ e*x2
x3 ~~ e*x3
"

mod_ess_tau_parallel <- "
eta =~ a*x1 + a*x2 + a*x3
x1 ~~ e*x1
x2 ~~ e*x2
x3 ~~ e*x3
"

mod_tau_aequiv <- "
eta =~ a*x1 + a*x2 + a*x3
x1 ~ b*1
x2 ~ b*1
x3 ~ b*1
"

mod_ess_tau_aequiv <- "
eta =~ a*x1 + a*x2 + a*x3
"

mod_kongenerisch <- "
eta =~ x1 + x2 + x3
"

fit_kongenerisch     <- cfa(mod_kongenerisch,     data = HS, std.lv = TRUE, meanstructure = TRUE)
fit_ess_tau_aequiv   <- cfa(mod_ess_tau_aequiv,   data = HS, std.lv = TRUE, meanstructure = TRUE)
fit_tau_aequiv       <- cfa(mod_tau_aequiv,       data = HS, std.lv = TRUE, meanstructure = TRUE)
fit_ess_tau_parallel <- cfa(mod_ess_tau_parallel, data = HS, std.lv = TRUE, meanstructure = TRUE)
fit_tau_parallel     <- cfa(mod_tau_parallel,     data = HS, std.lv = TRUE, meanstructure = TRUE)

fits_visual <- list(
  "Kongenerisch"            = fit_kongenerisch,
  "Essenziell τ-äquivalent" = fit_ess_tau_aequiv,
  "τ-äquivalent"            = fit_tau_aequiv,
  "Essenziell τ-parallel"   = fit_ess_tau_parallel,
  "τ-parallel"              = fit_tau_parallel
)

# Modellfit
fit_mat <- sapply(fits_visual, fitMeasures,
                  fit.measures = c("chisq", "df", "pvalue", "cfi", "rmsea", "srmr"))
fit_tab <- data.frame(Modell = colnames(fit_mat), t(fit_mat), row.names = NULL)
names(fit_tab) <- c("Modell", "χ²", "df", "p", "CFI", "RMSEA", "SRMR")
kable(fit_tab, digits = 3)

# χ²-Differenztests zwischen verschachtelten Modellen
nested <- rbind(
  "essenziell τ-äquiv. vs. kongenerisch"   = anova(fits_visual[[1]], fits_visual[[2]]),
  "τ-äquiv. vs. essenziell τ-äquiv."       = anova(fits_visual[[2]], fits_visual[[3]]),
  "essenziell τ-parallel vs. kongenerisch" = anova(fits_visual[[1]], fits_visual[[4]]),
  "τ-parallel vs. essenziell τ-parallel"   = anova(fits_visual[[4]], fits_visual[[5]])
)
kable(nested[, c("Df", "Chisq", "Chisq diff", "Df diff", "Pr(>Chisq)")], digits = 3)

# Reliabilität
library(semTools)
library(psych)

rel_omega <- compRelSEM(fit_kongenerisch, tau.eq = FALSE)
rel_alpha <- psych::alpha(HS[, c("x1", "x2", "x3")], warnings = FALSE)$total$raw_alpha

rel_tab <- data.frame(
  Koeffizient = c("McDonalds ω (semTools::compRelSEM)", "Cronbachs α (psych::alpha)"),
  Wert = c(rel_omega[[1]], rel_alpha)
)
kable(rel_tab, digits = 3)

# Messinvarianz über Schulen (Dreifaktormodell)
mod_dreifaktor <- "
visual  =~ x1 + x2 + x3
textual =~ x4 + x5 + x6
speed   =~ x7 + x8 + x9
"

conf   <- cfa(mod_dreifaktor, data = HS, group = "school")
metr   <- cfa(mod_dreifaktor, data = HS, group = "school", group.equal = "loadings")
scal   <- cfa(mod_dreifaktor, data = HS, group = "school",
              group.equal = c("loadings", "intercepts"))
strict <- cfa(mod_dreifaktor, data = HS, group = "school",
              group.equal = c("loadings", "intercepts", "residuals"))

anova(conf, metr, scal, strict)

inv_models <- list(konfigural = conf, metrisch = metr, skalar = scal, strikt = strict)
cfi_tab <- data.frame(
  Modell = names(inv_models),
  CFI    = sapply(inv_models, fitMeasures, "cfi"),
  RMSEA  = sapply(inv_models, fitMeasures, "rmsea")
)
cfi_tab$"ΔCFI"   <- c(NA, diff(cfi_tab$CFI))
cfi_tab$"ΔRMSEA" <- c(NA, diff(cfi_tab$RMSEA))
kable(cfi_tab, digits = 3, row.names = FALSE)
