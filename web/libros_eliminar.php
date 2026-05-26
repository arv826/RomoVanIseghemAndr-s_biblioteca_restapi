<?php
require_once 'api_client.php';
$id  = (int) ($_GET['id'] ?? 0);
$res = api_request("/books/$id", 'DELETE');

if ($res['code'] === 204) {
    header('Location: libros_mostrar.php');
    exit;
} elseif ($res['code'] === 409) {
    $msg = 'No se puede eliminar: el libro tiene ejemplares o reseñas asociados.';
} elseif ($res['code'] === 404) {
    $msg = 'Libro no encontrado.';
} else {
    $msg = 'Error al eliminar: ' . ($res['data']['detail'] ?? 'Error desconocido');
}
?>
<!DOCTYPE html>
<html lang="es">
<head><meta charset="UTF-8"><title>Error al eliminar</title></head>
<body>
<p style="color:red;text-align:center"><?= htmlspecialchars($msg) ?></p>
<p style="text-align:center"><a href="libros_mostrar.php">← Volver al menú</a></p>
</body>
</html>
