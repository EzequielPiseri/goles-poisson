# ---- 1. Datos ----

partidos <- read.csv("results.csv")
partidos$anio <- as.integer(substr(partidos$date, 1, 4))

# Solo partidos con localía real, desde 2000
recientes <- subset(partidos, anio >= 2000 & !neutral)

media_local <- mean(recientes$home_score)
media_visitante <- mean(recientes$away_score)


# ---- 2. ¿Alcanza una sola Poisson para todos? ----

goles <- 0:7
real_goles <- sapply(goles, function(k) mean(recientes$home_score == k))
poisson <- dpois(goles, media_local)

cat("\nGoles del local: realidad contra Poisson (%)\n")
print(data.frame(
  goles,
  real = round(100 * real_goles, 1),
  poisson = round(100 * poisson, 1)
))
cat("Promedio:", round(media_local, 2),
    " Varianza:", round(var(recientes$home_score), 2), "\n")


# ---- 3. Un promedio para cada equipo ----

sudamerica <- c("Argentina", "Bolivia", "Brazil", "Chile", "Colombia",
                "Ecuador", "Paraguay", "Peru", "Uruguay", "Venezuela")

elim <- subset(partidos,
  anio >= 2010 & !neutral &
  tournament == "FIFA World Cup qualification" &
  home_team %in% sudamerica & away_team %in% sudamerica)

predecir <- function(equipo_local, equipo_visitante, datos) {
  loc <- subset(datos, home_team == equipo_local)
  vis <- subset(datos, away_team == equipo_visitante)

  goles_loc <- mean(loc$home_score) * mean(vis$home_score) / mean(datos$home_score)
  goles_vis <- mean(vis$away_score) * mean(loc$away_score) / mean(datos$away_score)

  # Probabilidad de cada marcador: filas = local, columnas = visitante
  m <- outer(dpois(0:10, goles_loc), dpois(0:10, goles_vis))

  c(local = sum(m[row(m) > col(m)]),
    empate = sum(m[row(m) == col(m)]),
    visitante = sum(m[row(m) < col(m)]))
}

cat("\nArgentina - Brasil, en Argentina (%)\n")
print(round(100 * predecir("Argentina", "Brazil", elim), 1))


# ---- 4. ¿Acierta con partidos que nunca vio? ----

entrenamiento <- subset(elim, anio < 2023)
prueba <- subset(elim, anio >= 2023)
cat("\nPartidos de entrenamiento y de prueba:", nrow(entrenamiento), nrow(prueba), "\n")

probs <- t(mapply(predecir, prueba$home_team, prueba$away_team,
                  MoreArgs = list(datos = entrenamiento)))

favorito <- colnames(probs)[max.col(probs)]

real <- ifelse(prueba$home_score > prueba$away_score, "local",
        ifelse(prueba$home_score == prueba$away_score, "empate", "visitante"))
real <- factor(real, levels = c("local", "empate", "visitante"))

cat("\nAcierto del modelo (%):", round(100 * mean(favorito == real), 1), "\n")
cat("Acierto de decir siempre 'gana el local' (%):", round(100 * mean(real == "local"), 1), "\n")

cat("\nLo que el modelo esperaba (%)\n")
print(round(100 * colMeans(probs), 1))
cat("\nLo que pasó (%)\n")
print(round(100 * prop.table(table(real)), 1))


# ---- 5. ¿Se repite en otras eliminatorias? ----

historia <- subset(partidos,
  anio >= 1996 & !neutral &
  tournament == "FIFA World Cup qualification" &
  home_team %in% sudamerica & away_team %in% sudamerica)

mundiales <- data.frame(
  mundial = c(2006, 2010, 2014, 2018, 2022, 2026),
  desde   = c(2003, 2007, 2011, 2015, 2020, 2023),
  hasta   = c(2005, 2009, 2013, 2017, 2022, 2025)
)

probar <- function(desde, hasta) {
  # Entrena con los 13 años anteriores; prueba con partidos que no vio
  antes <- subset(historia, anio >= desde - 13 & anio < desde)
  despues <- subset(historia, anio >= desde & anio <= hasta)

  probs <- t(mapply(predecir, despues$home_team, despues$away_team,
                    MoreArgs = list(datos = antes)))
  favorito <- colnames(probs)[max.col(probs, ties.method = "first")]
  real <- ifelse(despues$home_score > despues$away_score, "local",
          ifelse(despues$home_score == despues$away_score, "empate", "visitante"))

  data.frame(
    acierto = favorito == real,
    gano_local = real == "local",
    empate_esperado = probs[, "empate"],
    empate_real = real == "empate"
  )
}

pruebas <- Map(probar, mundiales$desde, mundiales$hasta)

resumen <- function(p) round(100 * colMeans(p), 1)

cat("\nModelo contra 'siempre gana el local', por eliminatoria (%)\n")
print(cbind(mundial = mundiales$mundial,
            partidos = sapply(pruebas, nrow),
            t(sapply(pruebas, resumen))))

todas <- do.call(rbind, pruebas)
cat("\nTotal,", nrow(todas), "partidos (%)\n")
print(resumen(todas))
