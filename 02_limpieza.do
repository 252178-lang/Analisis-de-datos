-

* Origen de cada variable
gen origen = "INEI - Sumaria (módulo 34)"
replace origen = "Creada: año de la encuesta"         if variable == "anio"
replace origen = "Creada: anio + conglome"            if variable == "psu"
replace origen = "Creada: anio + estrato"             if variable == "estrato_anio"
replace origen = "Creada: factor07 x mieperho"        if variable == "facpob"
replace origen = "Creada: pobreza = 1 o 2"            if variable == "pobre"
replace origen = "Creada: estrato 6 a 8"              if variable == "rural"
replace origen = "Creada: mieperho / percepho"        if variable == "miembros_por_perceptor"
replace origen = "Creada: p301a del jefe (módulo 300)" if variable == "educ_jefe"
replace origen = "Creada: gashog2d / (12 x mieperho)" if variable == "gasto_pc"
replace origen = "Creada: ln(gasto_pc)"               if variable == "log_gasto_pc"
replace origen = "Creada: fuera de p1-p99 por año"    if variable == "atipico"

order n variable etiqueta tipo unidad etiqueta_valores origen
list, noobs abbreviate(20)

export excel using "$clean/diccionario_variables.xlsx", ///
       firstrow(variables) replace

log close