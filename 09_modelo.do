* ------------------------------------------------------------
* 09_modelo.do
* Prueba de hipótesis y regresiones de la brecha, Cusco 2025
* ------------------------------------------------------------
version 16
clear all
set more off

* Ubicarse en la carpeta del proyecto (rutas relativas)
capture confirm file "scripts/01_descarga.do"
if _rc capture cd ..
confirm file "scripts/01_descarga.do"

capture log close
log using "resultados/09_modelo.log", text replace
use "data_clean/enaho2025_nacional.dta", clear

* Controles adicionales
generate edad = p208a
generate rural = inrange(estrato, 6, 8)
generate log_horas = ln(i513t) if i513t > 0

* 1. Prueba de diferencia de medias (H0: ganan lo mismo)
svy, subpop(cusco): regress ingreso_mes i.mujer

* 2. Modelo 1: brecha bruta
svy, subpop(cusco): regress log_ingreso i.mujer
estimates store m1

* 3. Modelo 2: controla informalidad y educación (el del enunciado)
svy, subpop(cusco): regress log_ingreso i.mujer i.informal anios_educ
estimates store m2
* Efectos exactos en porcentaje
nlcom (mujer: 100 * (exp(_b[1.mujer]) - 1))       ///
      (informal: 100 * (exp(_b[1.informal]) - 1)) ///
      (educacion: 100 * (exp(_b[anios_educ]) - 1))

* 4. Modelo 3: ¿la brecha es mayor entre informales? (hipótesis 3)
svy, subpop(cusco): regress log_ingreso i.mujer##i.informal anios_educ
estimates store m3
lincom 1.mujer + 1.mujer#1.informal

* 5. Modelo 4: ¿la brecha cambia con el nivel educativo? (hipótesis 4)
svy, subpop(cusco): regress log_ingreso i.mujer##i.nivel_educ i.informal
estimates store m4
testparm i.mujer#i.nivel_educ

* 6. Modelo 5: agrega edad, horas y área
svy, subpop(cusco): regress log_ingreso i.mujer i.informal anios_educ ///
    c.edad##c.edad log_horas i.rural
estimates store m5

* 7. Comparar los cinco modelos
estimates table m1 m2 m3 m4 m5, b(%7.3f) star stats(N_sub r2) varwidth(24)

log close