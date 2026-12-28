      ///
       b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) r2 label nobaselevels ///
       mtitles("Pobre (simple)" "Pobre (múltiple)" "Log gasto real" "Log gasto sin atípicos") ///
       title("Determinantes de la pobreza y del gasto per cápita real, Cusco 2019-2025") ///
       addnotes("Errores estándar con diseño muestral (svy). Fuente: INEI - ENAHO 2019 y 2025.")

esttab m1 m2 m3 m4, se r2 label nobaselevels varwidth(32)

log close