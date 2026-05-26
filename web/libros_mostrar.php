<?php
require_once 'api_client.php';
$res   = api_request('/books/');
$libros = ($res['code'] === 200 && is_array($res['data'])) ? $res['data'] : [];
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Lista de Libros</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        table { border-collapse: collapse; width: 80%; margin: 20px auto; }
        th, td { border: 1px solid #ccc; padding: 8px; text-align: center; }
        th { background-color: #4a90d9; color: white; }
        tr:nth-child(even) { background-color: #f2f2f2; }
        .btn { padding: 4px 10px; border: none; border-radius: 4px; cursor: pointer; text-decoration: none; color: white; }
        .btn-edit   { background: #f0a500; }
        .btn-delete { background: #e74c3c; }
        .btn-add    { background: #27ae60; float: right; margin-bottom: 10px; display: inline-block; padding: 8px 14px; border-radius: 4px; color: white; text-decoration: none; }
        h2 { text-align: center; }
    </style>
</head>
<body>
<h2>Lista de Libros</h2>
<div style="width:80%;margin:0 auto">
    <a class="btn-add" href="libros_anadir.php">+ Añadir libro</a>
</div>
<?php if (empty($libros)): ?>
    <p style="text-align:center;color:gray">No hay libros registrados.</p>
<?php else: ?>
<table>
    <tr>
        <th>ID</th><th>Título</th><th>Autor</th><th>Editorial</th><th>Año</th><th>Categoría</th><th>Acciones</th>
    </tr>
    <?php foreach ($libros as $libro): ?>
    <tr>
        <td><?= htmlspecialchars($libro['id']) ?></td>
        <td><?= htmlspecialchars($libro['title']) ?></td>
        <td><?= htmlspecialchars($libro['author']) ?></td>
        <td><?= htmlspecialchars($libro['publisher']) ?></td>
        <td><?= htmlspecialchars($libro['year']) ?></td>
        <td><?= htmlspecialchars($libro['category']) ?></td>
        <td>
            <a class="btn btn-edit"   href="libros_editar.php?id=<?= $libro['id'] ?>">Editar</a>
            <a class="btn btn-delete" href="libros_eliminar.php?id=<?= $libro['id'] ?>"
               onclick="return confirm('¿Eliminar este libro?')">Eliminar</a>
        </td>
    </tr>
    <?php endforeach; ?>
</table>
<?php endif; ?>
</body>
</html>
