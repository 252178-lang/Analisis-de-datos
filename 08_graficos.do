* ------------------------------------------------------------
* 08_graficos.do
* Distribución del ingreso por sexo y nivel educativo, Cusco
* ------------------------------------------------------------
version 16
clear all
set more off

* Ubicarse en la carpeta del proyecto (rutas relativas)
capture confirm file "scripts/01_descarga.do"
if _rc capture cd ..
confirm file "scripts/01_descarga.do"

use "data_clean/enaho2025_cusco.dta", clear

graph box ingreso_mes [aw = fac500a],                                 ///
    over(mujer) over(nivel_educ, label(labsize(small))) asyvars       ///
    box(1, color("0 114 178")) box(2, color("213 94 0"))              ///
    nooutsides yscale(log)                                            ///
    ylabel(30 100 300 1000 3000 10000, angle(0) format(%9.0f))        ///
    title("Ingreso laboral en Cusco, por sexo y educación")           ///
    subtitle("2025, escala logarítmica")                              ///
    ytitle("Soles por mes") legend(rows(1) region(lcolor(none)))      ///
    note("Fuente: INEI, ENAHO 2025. No se muestran los valores atípicos.") ///
    graphregion(color(white))
graph export "resultados/cajas_educacion.png", width(2000) replace