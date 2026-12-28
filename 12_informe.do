* ------------------------------------------------------------
* 12_informe.do
* Calcula las cifras y genera el informe dinámico de la Unidad II
* ------------------------------------------------------------
version 16
clear all
set more off

* Ubicarse en la carpeta del proyecto (rutas relativas)
capture confirm file "scripts/01_descarga.do"
if _rc capture cd ..
confirm file "scripts/01_descarga.do"
confirm file "reportes/informe_unidad2.txt"

* Cada cifra se guarda en un escalar (z_...). El informe la toma
* de aquí: si cambian los datos, cambia el informe.

* 1. Ingreso e informalidad por sexo
use "data_clean/enaho2025_nacional.dta", clear
svy, subpop(cusco): mean ingreso_mes, over(mujer)
matrix b = e(b)
scalar z_h = b[1,1]
scalar z_m = b[1,2]
scalar z_dif = z_h - z_m
scalar z_gap = 100 * (1 - z_m / z_h)

svy, subpop(cusco): mean ingreso_hora, over(mujer)
matrix b = e(b)
scalar z_hh = b[1,1]
scalar z_mh = b[1,2]
scalar z_gaph = 100 * (1 - z_mh / z_hh)

svy, subpop(cusco): mean ingreso_mes, over(mujer informal)
matrix b = e(b)
scalar z_hf = b[1,1]
scalar z_hi = b[1,2]
scalar z_mf = b[1,3]
scalar z_mi = b[1,4]
scalar z_gapf = 100 * (1 - z_mf / z_hf)
scalar z_gapi = 100 * (1 - z_mi / z_hi)

svy: mean informal, over(cusco)
matrix b = e(b)
scalar z_infr = 100 * b[1,1]
scalar z_infc = 100 * b[1,2]
svy, subpop(cusco): mean informal, over(mujer)
matrix b = e(b)
scalar z_infh = 100 * b[1,1]
scalar z_infm = 100 * b[1,2]

generate sin_pago = (p507 == 5)
svy, subpop(cusco): mean sin_pago, over(mujer)
matrix b = e(b)
scalar z_sph = 100 * b[1,1]
scalar z_spm = 100 * b[1,2]

* 2. Medianas: total y por nivel educativo (0 = hombre, 1 = mujer)
forvalues g = 0/1 {
    _pctile ingreso_mes if cusco == 1 & mujer == `g' [aw = fac500a], percentiles(50)
    scalar z_med`g' = r(r1)
    forvalues e = 1/4 {
        _pctile ingreso_mes if cusco == 1 & mujer == `g' & nivel_educ == `e' [aw = fac500a], percentiles(50)
        scalar z_ed`e'`g' = r(r1)
    }
}
scalar z_gapmed = 100 * (1 - z_med1 / z_med0)
forvalues e = 1/4 {
    scalar z_ge`e' = 100 * (1 - z_ed`e'1 / z_ed`e'0)
}

* 3. Gini ponderado
program define gini_pond, rclass
    syntax varname(numeric) [if], Peso(varname numeric)
    marksample touse
    preserve
    quietly keep if `touse'
    sort `varlist'
    tempvar p L area
    quietly generate double `p' = sum(`peso')
    quietly replace `p' = `p' / `p'[_N]
    quietly generate double `L' = sum(`peso' * `varlist')
    quietly replace `L' = `L' / `L'[_N]
    quietly generate double `area' = (`p' - `p'[_n-1]) * (`L' + `L'[_n-1])
    quietly replace `area' = `p' * `L' in 1
    quietly summarize `area'
    local g = 1 - r(sum)
    restore
    return scalar gini = `g'
end
gini_pond ingreso_mes, peso(fac500a)
scalar z_gpe = r(gini)
gini_pond ingreso_mes if cusco == 1, peso(fac500a)
scalar z_gcu = r(gini)
gini_pond ingreso_mes if cusco == 1 & mujer == 0, peso(fac500a)
scalar z_gh = r(gini)
gini_pond ingreso_mes if cusco == 1 & mujer == 1, peso(fac500a)
scalar z_gm = r(gini)
gini_pond ingreso_mes if cusco == 1 & informal == 0, peso(fac500a)
scalar z_gf = r(gini)
gini_pond ingreso_mes if cusco == 1 & informal == 1, peso(fac500a)
scalar z_gi = r(gini)

* 4. Participación e ingreso en tres sectores
generate division = floor(p506r4 / 100)
generate sector = 1 if inrange(division, 1, 3)
replace sector = 2 if inrange(division, 45, 47)
replace sector = 3 if inrange(division, 84, 88)
forvalues s = 1/3 {
    forvalues g = 0/1 {
        generate byte en_sector = (sector == `s')
        summarize en_sector if cusco == 1 & mujer == `g' [aw = fac500a], meanonly
        scalar z_ps`s'`g' = 100 * r(mean)
        summarize ingreso_mes if cusco == 1 & mujer == `g' & sector == `s' [aw = fac500a], meanonly
        scalar z_is`s'`g' = r(mean)
        drop en_sector
    }
    scalar z_gs`s' = 100 * (1 - z_is`s'1 / z_is`s'0)
}

* 5. Regresiones
generate edad = p208a
generate rural = inrange(estrato, 6, 8)
generate log_horas = ln(i513t) if i513t > 0

svy, subpop(cusco): regress log_ingreso i.mujer
scalar z_b1 = _b[1.mujer]
scalar z_s1 = _se[1.mujer]
scalar z_r1 = e(r2)
scalar z_n1 = e(N_sub)

svy, subpop(cusco): regress log_ingreso i.mujer i.informal anios_educ
scalar z_b2 = _b[1.mujer]
scalar z_s2 = _se[1.mujer]
scalar z_f2 = _b[1.informal]
scalar z_t2 = _se[1.informal]
scalar z_e2 = _b[anios_educ]
scalar z_u2 = _se[anios_educ]
scalar z_r2 = e(r2)
scalar z_n2 = e(N_sub)
scalar z_pinf = 100 * (1 - exp(_b[1.informal]))
scalar z_pedu = 100 * (exp(_b[anios_educ]) - 1)
scalar z_expl = 100 * (1 - z_b2 / z_b1)
nlcom 100 * (1 - exp(_b[1.mujer]))
matrix nb = r(b)
matrix nv = r(V)
scalar z_pmuj = nb[1,1]
scalar z_ll = nb[1,1] - 1.96 * sqrt(nv[1,1])
scalar z_ul = nb[1,1] + 1.96 * sqrt(nv[1,1])

svy, subpop(cusco): regress log_ingreso i.mujer i.informal anios_educ ///
    c.edad##c.edad log_horas i.rural
scalar z_b5 = _b[1.mujer]
scalar z_s5 = _se[1.mujer]
scalar z_f5 = _b[1.informal]
scalar z_t5 = _se[1.informal]
scalar z_e5 = _b[anios_educ]
scalar z_u5 = _se[anios_educ]
scalar z_l5 = _b[log_horas]
scalar z_v5 = _se[log_horas]
scalar z_r5 = e(r2)
scalar z_n5 = e(N_sub)
scalar z_pmuj5 = 100 * (1 - exp(_b[1.mujer]))

svy, subpop(cusco): regress log_ingreso i.mujer##i.informal anios_educ
test 1.mujer#1.informal
scalar z_p3 = r(p)
svy, subpop(cusco): regress log_ingreso i.mujer##i.nivel_educ i.informal
testparm i.mujer#i.nivel_educ
scalar z_p4 = r(p)

* 6. Evolución 2023-2025, en soles de 2025
use "data_clean/enaho_2023_2025.dta", clear
foreach a in 2023 2024 2025 {
    summarize ingreso_real if cusco == 1 & mujer == 0 & anio == `a' [aw = fac500a], meanonly
    scalar z_h`a' = r(mean)
    summarize ingreso_real if cusco == 1 & mujer == 1 & anio == `a' [aw = fac500a], meanonly
    scalar z_m`a' = r(mean)
    scalar z_g`a' = 100 * (1 - z_m`a' / z_h`a')
}
scalar z_vh24 = 100 * (z_h2024 / z_h2023 - 1)
scalar z_vm24 = 100 * (z_m2024 / z_m2023 - 1)
scalar z_vh25 = 100 * (z_h2025 / z_h2024 - 1)
scalar z_vm25 = 100 * (z_m2025 / z_m2024 - 1)
svy, subpop(cusco): regress ingreso_real i.mujer##ib2024.anio
scalar z_sube = -_b[1.mujer#2025.anio]
test 1.mujer#2025.anio
scalar z_p24 = r(p)
test 1.mujer#2025.anio = 1.mujer#2023.anio
scalar z_p23 = r(p)

* 7. Generar el informe
cd "reportes"
dyndoc "informe_unidad2.txt", saving("informe_unidad2.html") replace embedimage
cd ..
display as result "Informe listo: reportes/informe_unidad2.html"
