<?php
require_once 'api_client.php';
$mensaje = '';
$error   = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $body = [
        'title'     => trim($_POST['title']     ?? ''),
        'author'    => trim($_POST['author']    ?? ''),
        'publisher' => trim($_POST['publisher'] ?? ''),
        'year'      => (int) ($_POST['year']    ?? 0),
        'category'  => trim($_POST['category']  ?? ''),
    ];
    $res = api_request('/books/', 'POST', $body);
    if ($res['code'] === 201) {
        header('Location: libros_mostrar.php');
        exit;
    } else {
        $error = 'Error al añadir el libro: ' . ($res['data']['detail'] ?? 'Error desconocido');
    }
}
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Añadir Libro</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        table { border-collapse: collapse; margin: 20px auto; }
        th, td { border: 1px solid #ccc; padding: 8px; }
        th { background-color: #bbb; text-align: left; width: 130px; }
        input[type="text"], input[type="number"] { width: 220px; padding: 4px; }
        .submit-btn { margin: 20px auto; display: block; padding: 8px 20px; background:#27ae60; color:white; border:none; border-radius:4px; cursor:pointer; }
        .error { color:red; text-align:center; }
        h2 { text-align:center; }
        .back { display:block; text-align:right; margin-bottom:10px; }
    </style>
</head>
<body>
<h2>Añadir Libro</h2>
<div style="width:500px;margin:0 auto">
    <a class="back" href="libros_mostrar.php">← Volver al menú</a>
    <?php if ($error): ?><p class="error"><?= htmlspecialchars($error) ?></p><?php endif; ?>
</div>
<form method="post" action="">
    <table>
        <tr><th>Título</th>    <td><input type="text"   name="title"     required></td></tr>
        <tr><th>Autor</th>     <td><input type="text"   name="author"    required></td></tr>
        <tr><th>Editorial</th> <td><input type="text"   name="publisher" required></td></tr>
        <tr><th>Año</th>       <td><input type="number" name="year"      required></td></tr>
        <tr><th>Categoría</th> <td><input type="text"   name="category"  required></td></tr>
    </table>
    <input class="submit-btn" type="submit" value="Añadir libro">
</form>
</body>
</html>
