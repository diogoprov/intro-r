# Figura da aula 04: group_by() + summarise() passo a passo,
# desenhado como tabelas de cubos com o pacote isotib (Kieran Healy).
# Seis sapos-cururus da planilha da disciplina, três de cada serra. A página
# "Vendo o dplyr trabalhar" (aula-04-tidyverse/) tem a versão completa.
# Rodar da raiz do projeto:
#   Rscript slides/fig-isotib.R
# O isotib não está no CRAN: pak::pak("kjhealy/isotib")
library(isotib)
library(dplyr)

creme <- "#faf7f0"
cores_serra <- c(Mar = "#cfe3ea", Mantiqueira = "#d9e7cf")

anuros <- read.csv("dados/anuros_altitude.csv") |>
  rename(especie = Species, sexo = Sex, serra = Mountain_Range,
         altitude = Altitude_m, ctmin = CTmin, ctmax = CTmax) |>
  mutate(serra = if_else(serra == "Serra do Mar", "Mar", "Mantiqueira"))

set.seed(3)
amostra <- anuros |>
  filter(especie == "Rhinella icterica") |>
  slice_sample(n = 3, by = serra) |>
  select(serra, ctmin, ctmax) |>
  slice_sample(n = 6)

# O rótulo do desenho mostra mean(ctmax) sem na.rm: vale só porque esta
# amostra não tem NA em ctmax.
stopifnot(!anyNA(amostra$ctmax))

tabela <- amostra |>
  isotib() |>
  iso_labels(rows = FALSE) |>
  iso_theme(highlight = "#e8a65a", outline = "#2d3748",
            label_colour = "#2d3748")

por_serra <- tabela |>
  iso_rows(by = serra, fill = cores_serra, cols = serra)

fig <- iso_compose(
  tabela |> iso_colour(by = serra, fill = cores_serra, cols = serra),
  por_serra,
  iso_summarize(por_serra, n = n(), ctmax_med = mean(ctmax)),
  labels = c("group_by(serra)", "summarise(\n  n = n(),\n  ctmax_med = mean(ctmax)\n)")
)

iso_save(fig, "slides/img/a04-isotib-split-apply-combine.png",
         width = 10, dpi = 220, bg = creme)
