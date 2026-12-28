# ¿Se puede predecir un partido con matemática?

*Proyecto 2 de mi serie de 10 proyectos de datos.*

Hice un modelo basado en la distribución de Poisson, lo entrené con eliminatorias sudamericanas y lo comparé con lo que pasó en 521 partidos que no había visto. Acertó el 54,9 %.

![Figurita de Poisson](img/poisson.png)

## Qué aprendí

**54,9 % no es tan bueno como parece.** Decir siempre "gana el local" acierta el 53,0 %. La diferencia son unos 10 partidos sobre 521, así que puede ser azar.

**Los goles de un equipo probablemente dependen de los del otro.** El modelo supone que son independientes, y espera menos empates de los que hay: 22,2 % contra 25,7 %. Mi hipótesis es que los equipos no quieren perder: el que va ganando se cuida y el que va perdiendo sale a buscar el gol. Para probarla harían falta los goles minuto a minuto.

## El método

1. Para cada selección calculo cuántos goles hace y cuántos recibe, de local y de visitante.
2. Con eso estimo los goles esperados de cada equipo. Para Argentina de local contra Brasil: lo que hace Argentina de local, por lo que recibe Brasil de visitante, dividido por el promedio de goles de un local.
3. Poisson convierte ese promedio en la probabilidad de hacer 0, 1, 2... goles.
4. Multiplico las probabilidades de los dos equipos y obtengo la de cada marcador.
5. Sumo los marcadores según quién gana.

## Resultados

Para cada Mundial, el modelo se entrena con los 13 años anteriores y se prueba con esa eliminatoria:

| Mundial | Partidos | Acierto del modelo | "Siempre gana el local" | Empates esperados | Empates reales |
|---|---|---|---|---|---|
| 2006 | 90 | 56,7 % | 55,6 % | 22,2 % | 27,8 % |
| 2010 | 90 | 48,9 % | 52,2 % | 22,2 % | 24,4 % |
| 2014 | 72 | 61,1 % | 58,3 % | 23,5 % | 23,6 % |
| 2018 | 90 | 54,4 % | 50,0 % | 22,4 % | 23,3 % |
| 2022 | 89 | 61,8 % | 48,3 % | 22,1 % | 24,7 % |
| 2026 | 90 | 47,8 % | 54,4 % | 21,1 % | 30,0 % |
| **Total** | **521** | **54,9 %** | **53,0 %** | **22,2 %** | **25,7 %** |

## Limitaciones

- El modelo no sabe si un equipo estaba en crisis en ese momento.
- Tampoco sabe si con un empate, o incluso con una derrota, le alcanzaba para clasificar.
- Un partido de hace 10 años pesa lo mismo que uno del mes anterior.

## Cómo correrlo

Solo hace falta R, sin paquetes extra:

```bash
Rscript analisis.R
```

## Datos

[martj42/international_results](https://github.com/martj42/international_results), licencia CC0. Partidos de selecciones masculinas hasta noviembre de 2026.
