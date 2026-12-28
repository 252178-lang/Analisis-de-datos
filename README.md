<!doctype html>
<html lang="es">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Contador en GitHub</title>
    <style>
      body { font-family: system-ui, sans-serif; display: grid; place-items: center; min-height: 100vh; margin: 0; }
      .cjdjshuisjzsbkdjbs
  <body>
    <main class="card">
      <h1>Contador</h1>
      <p id="valor">0</p>
      <button id="restar">-1</button>
      <button id="reiniciar">Reiniciar</button>
      <button id="sumar">+1</button>
    </main>

    <script>
      let cuenta = 0;
      const valor = document.getElementById("valor");
      const pintar = () => { valor.textContent = cuenta; };

      document.getElementById("sumar").addEventListener("click", () => { cuenta++; pintar(); });
      document.getElementById("restar").addEventListener("click", () => { cuenta--; pintar(); });
      document.getElementById("reiniciar").addEventListener("click", () => { cuenta = 0; pintar(); });
    </script>
  </body>
</html>
