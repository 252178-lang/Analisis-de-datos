* ------------------------------------------------------------
* 11_sectores.do
* Participación sectorial del empleo por sexo, Cusco 2025
* ------------------------------------------------------------
version 16
clear all
set more off

* Ubicarse en la carpeta del proyecto (rutas relativas)
capture confirm file "scripts/01_descarga.do"
if _rc capture cd ..
confirm file "scripts/01_descarga.do"

capture log close
log using "resultados/11_sectores.log", text replace
use "data_clean/enaho2025_cusco.dta", clear

* 1. Agrupar la actividad económica (CIIU, revisión 4)
generate division = floor(p506r4 / 100)
recode division (1/3 = 1 "Agropecuario y pesca")                      ///
    (5/33 = 2 "Minería e industria") (41/43 = 3 "Construcción")       ///
    (45/47 = 4 "Comercio") (49/53 = 5 "Transporte")                   ///
    (55/56 = 6 "Hoteles y restaurantes")                              ///
    (84/88 = 7 "Estado, educación y salud")                           ///
    (35/39 58/82 90/99 = 8 "Otros servicios") (else = .), generate(sector)
label variable sector "Sector económico"

* 2. Participación de cada sector, ingreso promedio e informalidad
tabulate sector mujer [aw = fac500a], column nofreq
table sector mujer [aw = fac500a], contents(mean ingreso_mes) format(%9.0f)
table sector [aw = fac500a], contents(mean informal n informal) format(%5.2f)

* 3. Gráfico
collapse (sum) poblacion = fac500a if sector < ., by(sector mujer)
bysort mujer: egen total = total(poblacion)
generate participacion = 100 * poblacion / total
graph hbar (asis) participacion, over(mujer) over(sector, label(labsize(small))) ///
    asyvars bar(1, color("0 114 178")) bar(2, color("213 94 0"))      ///
    blabel(bar, format(%4.1f) size(vsmall))                           ///
    title("¿En qué sectores trabajan?", size(medlarge))               ///
    subtitle("Cusco, 2025. Porcentaje de los ocupados de cada sexo", size(small)) ///
    ytitle("Porcentaje") legend(rows(1) region(lcolor(none)))         ///
    note("Fuente: INEI, ENAHO 2025. Elaboración propia.")             ///
    graphregion(color(white))
graph export "resultados/sectores_sexo.png", width(2000) replace

log close