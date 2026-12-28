* ------------------------------------------------------------
* 10_mapa.do
* Mapa de la tasa de informalidad por provincia, Cusco 2025
* ------------------------------------------------------------
version 16
clear all
set more off

* Ubicarse en la carpeta del proyecto (rutas relativas)
capture confirm file "scripts/01_descarga.do"
if _rc capture cd ..
confirm file "scripts/01_descarga.do"
confirm file "data_raw/limites/limites_cusco.shp"

* 1. Convertir el shapefile a formato de Stata
cd "data_raw/limites"
spshape2dta limites_cusco, replace
cd "../.."

capture log close
log using "resultados/10_mapa.log", text replace

* 2. Tasa de informalidad por provincia, ponderada
use "data_clean/enaho2025_cusco.dta", clear
generate ubigeo_p = substr(ubigeo, 1, 4)
generate uno = 1
egen primero = tag(ubigeo_p conglome)
collapse (mean) tasa = informal (rawsum) personas = uno conglomerados = primero [aw = fac500a], by(ubigeo_p)
replace tasa = 100 * tasa
merge 1:1 ubigeo_p using "data_raw/limites/limites_cusco.dta", nogenerate
replace provincia = "La Convención" if ubigeo_p == "0809"

* 3. Tabla: pocas personas o conglomerados = dato poco preciso
gsort -tasa
format tasa %5.1f
list provincia tasa personas conglomerados, noobs separator(0)

* 4. Cuatro grupos de provincias y posición de los nombres
generate clase = 1 if tasa < 80
replace clase = 2 if tasa >= 80 & tasa < 85
replace clase = 3 if tasa >= 85 & tasa < 90
replace clase = 4 if tasa >= 90 & tasa < .
replace lab_x = -72.05 if ubigeo_p == "0810"
replace lab_y = -13.77 if ubigeo_p == "0810"
replace lab_y = -14.00 if ubigeo_p == "0802"
replace lab_y = -12.87 if ubigeo_p == "0804"
generate nom_y = lab_y + 0.06
generate por_y = lab_y - 0.07
generate etiqueta = string(tasa, "%3.0f") + " %"
tempfile tasas
save `tasas'

* 5. Unir las tasas a los polígonos
use "data_raw/limites/limites_cusco_shp.dta", clear
generate long orden = _n
merge m:1 _ID using `tasas', keepusing(clase) nogenerate
sort orden
append using `tasas', keep(lab_x nom_y por_y provincia etiqueta)

* 6. Dibujar el mapa
local borde "nodropbase cmissing(n) lcolor(white) lwidth(thin)"
twoway (area _Y _X if _ID < ., fcolor(gs14) `borde')                  ///
    (area _Y _X if clase == 1, fcolor("222 235 247") `borde')         ///
    (area _Y _X if clase == 2, fcolor("158 202 225") `borde')         ///
    (area _Y _X if clase == 3, fcolor("107 174 214") `borde')         ///
    (area _Y _X if clase == 4, fcolor("49 130 189") `borde')          ///
    (scatter nom_y lab_x, msymbol(none) mlabel(provincia)             ///
        mlabposition(0) mlabsize(vsmall) mlabcolor(black))            ///
    (scatter por_y lab_x, msymbol(none) mlabel(etiqueta)              ///
        mlabposition(0) mlabsize(vsmall) mlabcolor(black)),           ///
    title("Informalidad laboral por provincia", size(medlarge))       ///
    subtitle("Región Cusco, 2025 (% de los ocupados)", size(small))   ///
    legend(order(2 "Menos de 80" 3 "80 a 85" 4 "85 a 90" 5 "90 o más") ///
        rows(1) size(vsmall) symxsize(4) region(lcolor(none)))        ///
    note("Fuente: INEI, ENAHO 2025 y límites provinciales. Elaboración propia." ///
        "Cifras referenciales: la ENAHO no es representativa por provincia.", size(vsmall)) ///
    xscale(off) yscale(off) xlabel(, nogrid) ylabel(, nogrid)         ///
    aspectratio(1.18) xsize(5) ysize(6.5) graphregion(color(white)) plotregion(margin(zero))
graph export "resultados/mapa_informalidad.png", width(2000) replace

log close
