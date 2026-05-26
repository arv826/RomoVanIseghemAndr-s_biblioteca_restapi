<?php
require_once 'api_client.php';
$id    = (int) ($_GET['id'] ?? 0);
$error = '';

// Obtener libro actual desde la API
$res   = api_request("/books/$id");
if ($res['code'] !== 200) {
    die('<p style="color:red;text-align:center">Libro no encontrado.</p>');
}
$libro = $res['data'];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $body = [
        'title'     => trim($_POST['title']     ?? ''),
        'author'    => trim($_POST['author']    ?? ''),
        'publisher' => trim($_POST['publisher'] ?? ''),
        'year'      => (int) ($_POST['year']    ?? 0),
        'category'  => trim($_POST['category']  ?? ''),
    ];
    $res2 = api_request("/books/$id", 'PUT', $body);
    if ($res2['code'] === 200) {
        header('Location: libros_mostrar.php');
        exit;
    } else {
        $error = 'Error al actualizar: ' . ($res2['data']['detail'] ?? 'Error desconocido');
    }
}
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Editar Libro</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        table { border-collapse: collapse; margin: 20px auto; }
        th, td { border: 1px solid #ccc; padding: 8px; }
        th { background-color: #bbb; text-align: left; width: 130px; }
        input[type="text"], input[type="number"] { width: 220px; padding: 4px; }
        .submit-btn { margin: 20px auto; display: block; padding: 8px 20px; background:#f0a500; color:white; border:none; border-radius:4px; cursor:pointer; }
        .error { color:red; text-align:center; }
        h2 { text-align:center; }
        .back { display:block; text-align:right; margin-bottom:10px; }
    </style>
</head>
<body>
<h2>Editar Libro</h2>
<div style="width:500px;margin:0 auto">
    <a class="back" href="libros_mostrar.php">← Volver al menú</a>
    <?php if ($error): ?><p class="error"><?= htmlspecialchars($error) ?></p><?php endif; ?>
</div>
<form method="post" action="">
    <table>
        <tr><th>ID</th>        <td><input type="text" value="<?= $libro['id'] ?>" disabled style="background:#eee;width:220px"></td></tr>
        <tr><th>Título</th>    <td><input type="text"   name="title"     value="<?= htmlspecialchars($libro['title'])     ?>" required></td></tr>
        <tr><th>Autor</th>     <td><input type="text"   name="author"    value="<?= htmlspecialchars($libro['author'])    ?>" required></td></tr>
        <tr><th>Editorial</th> <td><input type="text"   name="publisher" value="<?= htmlspecialchars($libro['publisher']) ?>" required></td></tr>
        <tr><th>Año</th>       <td><input type="number" name="year"      value="<?= htmlspecialchars($libro['year'])      ?>" required></td></tr>
        <tr><th>Categoría</th> <td><input type="text"   name="category"  value="<?= htmlspecialchars($libro['category'])  ?>" required></td></tr>
    </table>
    <input class="submit-btn" type="submit" value="Guardar cambios">
</form>
</body>
</html>
