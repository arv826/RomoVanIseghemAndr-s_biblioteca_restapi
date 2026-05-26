<?php
require_once 'api_client.php';
$mensaje = '';
$error   = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $accion = $_POST['accion'] ?? '';

    if ($accion === 'prestar') {
        $body = [
            'userId'          => (int) ($_POST['userId']          ?? 0),
            'inventoryNumber' => trim($_POST['inventoryNumber']   ?? ''),
        ];
        $res = api_request('/loans/', 'POST', $body);
        if ($res['code'] === 201) {
            $mensaje = 'Préstamo creado correctamente.';
        } else {
            $error = 'Error: ' . ($res['data']['detail'] ?? 'Error desconocido');
        }

    } elseif ($accion === 'devolver') {
        $body = [
            'userId'          => (int) ($_POST['userId']          ?? 0),
            'inventoryNumber' => trim($_POST['inventoryNumber']   ?? ''),
        ];
        $res = api_request('/loans/return', 'POST', $body);
        if ($res['code'] === 200) {
            $mensaje = 'Devolución registrada correctamente.';
        } else {
            $error = 'Error: ' . ($res['data']['detail'] ?? 'Error desconocido');
        }
    }
}
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Gestión de Préstamos</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        h2 { text-align: center; }
        .card { border: 1px solid #ccc; border-radius: 8px; padding: 20px; width: 380px; margin: 20px auto; }
        .card h3 { margin-top: 0; }
        label { display: block; margin-top: 10px; font-weight: bold; }
        input[type="text"], input[type="number"] { width: 100%; padding: 6px; box-sizing: border-box; margin-top: 4px; }
        .btn { margin-top: 14px; width: 100%; padding: 8px; border: none; border-radius: 4px; cursor: pointer; color: white; font-size: 15px; }
        .btn-prestar  { background: #27ae60; }
        .btn-devolver { background: #e67e22; }
        .success { color: green; text-align: center; font-weight: bold; }
        .error   { color: red;   text-align: center; font-weight: bold; }
        .back { display: block; text-align: center; margin-top: 10px; }
    </style>
</head>
<body>
<h2>Gestión de Préstamos</h2>
<a class="back" href="libros_mostrar.php">← Volver a libros</a>

<?php if ($mensaje): ?><p class="success"><?= htmlspecialchars($mensaje) ?></p><?php endif; ?>
<?php if ($error):   ?><p class="error"><?= htmlspecialchars($error) ?></p><?php endif; ?>

<!-- PRÉSTAMO -->
<div class="card">
    <h3>📚 Realizar préstamo</h3>
    <form method="post" action="">
        <input type="hidden" name="accion" value="prestar">
        <label>ID Usuario</label>
        <input type="number" name="userId" required min="1">
        <label>Número de inventario</label>
        <input type="text" name="inventoryNumber" required>
        <button class="btn btn-prestar" type="submit">Prestar</button>
    </form>
</div>

<!-- DEVOLUCIÓN -->
<div class="card">
    <h3>↩️ Registrar devolución</h3>
    <form method="post" action="">
        <input type="hidden" name="accion" value="devolver">
        <label>ID Usuario</label>
        <input type="number" name="userId" required min="1">
        <label>Número de inventario</label>
        <input type="text" name="inventoryNumber" required>
        <button class="btn btn-devolver" type="submit">Devolver</button>
    </form>
</div>
</body>
</html>
