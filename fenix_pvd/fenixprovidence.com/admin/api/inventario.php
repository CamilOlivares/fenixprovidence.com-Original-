<?php
// ============================================================
//  GET    /api/inventario.php                  → lista completa
//  GET    /api/inventario.php?alertas=1        → solo ítems bajo mínimo
//  GET    /api/inventario.php?categoria=X      → filtro por categoría
//  GET    /api/inventario.php?id=X             → ítem individual
//  POST   /api/inventario.php                  → crear ítem
//  PUT    /api/inventario.php?id=X             → editar ítem
//  DELETE /api/inventario.php?id=X             → desactivar ítem
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();
requireAuth();
$method = $_SERVER['REQUEST_METHOD'];
$id     = (int)get('id', 0);

// Constante de conversión ml ↔ oz (estándar EE.UU.)
define('ML_PER_OZ', 29.5735);

if ($method === 'GET') {
    $cat    = get('categoria');
    $alertas = get('alertas');
    $params  = [];

    // ── Ítem individual ───────────────────────────────────────
    if ($id) {
        $stmt = db()->prepare('SELECT * FROM inventario WHERE id=? AND activo=1');
        $stmt->execute([$id]);
        $row = $stmt->fetch();
        if (!$row) fail('Ítem no encontrado', 404);
        ok(enriquecerItem($row));
    }

    // ── Lista filtrable ───────────────────────────────────────
    $sql = 'SELECT * FROM inventario WHERE activo=1';
    if ($cat)    { $sql .= ' AND categoria=:cat';               $params[':cat'] = $cat; }
    if ($alertas){ $sql .= ' AND stock_actual <= stock_minimo'; }
    $sql .= ' ORDER BY categoria, nombre';

    $stmt = db()->prepare($sql);
    $stmt->execute($params);
    $rows = $stmt->fetchAll();

    // Enriquecer cada item con campos calculados (oz, costo_por_oz, etc.)
    ok(array_map('enriquecerItem', $rows));
}

/**
 * Agrega campos calculados a cada ítem de inventario:
 *  - stock_oz       : stock en onzas (solo para líquidos)
 *  - stock_minimo_oz: stock mínimo en oz
 *  - capacidad_oz   : capacidad del envase en oz
 *  - porcion_oz     : porción estándar en oz
 *  - costo_por_oz   : costo por onza (métrica clave de bar EE.UU.)
 *  - costo_por_ml   : costo por ml
 *  - costo_por_g    : costo por gramo (para alimentos)
 *  - porciones_disp : porciones disponibles con el stock actual
 *  - alerta         : true si stock_actual <= stock_minimo
 *  - critico        : true si stock_actual <= stock_minimo * 0.5
 */
function enriquecerItem(array $item): array {
    $tipo    = $item['tipo_unidad'];   // volumen | peso | unidad
    $unidad  = $item['unidad'];        // ml, L, oz, g, kg, unidad
    $stock   = (float)$item['stock_actual'];
    $minimo  = (float)$item['stock_minimo'];
    $cap     = (float)($item['capacidad_total'] ?? 0);
    $porcion = (float)($item['porcion_std']     ?? 0);
    $precio  = (float)($item['precio_costo']    ?? 0);

    // Normalizar todo a ml para líquidos, g para pesos
    $stockBase  = normalizar($stock,  $unidad);
    $minimoBase = normalizar($minimo, $unidad);
    $capBase    = $cap > 0 ? normalizar($cap, $unidad) : 0;
    $porcionBase= $porcion > 0 ? normalizar($porcion, $unidad) : 0;

    // Precio de costo por unidad base (ml o g)
    // Si capacidad_total > 0, precio_costo es por ENVASE completo
    // Si capacidad_total = 0, precio_costo es por unidad base directamente
    $costBase = ($capBase > 0) ? ($precio / $capBase) : ($precio > 0 ? $precio : 0);

    $item['stock_oz']        = null;
    $item['stock_minimo_oz'] = null;
    $item['capacidad_oz']    = null;
    $item['porcion_oz']      = null;
    $item['costo_por_oz']    = null;
    $item['costo_por_ml']    = null;
    $item['costo_por_g']     = null;
    $item['costo_por_unidad']= null;

    if ($tipo === 'volumen') {
        // Stock en ml (ya normalizado) y en oz
        $stockMl = $stockBase; // ml
        $item['stock_ml']        = round($stockMl, 1);
        $item['stock_oz']        = round($stockMl / ML_PER_OZ, 2);
        $item['stock_minimo_oz'] = round($minimoBase / ML_PER_OZ, 2);
        $item['capacidad_oz']    = $capBase > 0 ? round($capBase / ML_PER_OZ, 2) : null;
        $item['porcion_oz']      = $porcionBase > 0 ? round($porcionBase / ML_PER_OZ, 2) : null;
        $item['costo_por_ml']    = $costBase > 0 ? round($costBase, 5) : null;
        $item['costo_por_oz']    = $costBase > 0 ? round($costBase * ML_PER_OZ, 4) : null;
        $porciones               = $porcionBase > 0 ? floor($stockMl / $porcionBase) : 0;
    } elseif ($tipo === 'peso') {
        $stockG = $stockBase; // en gramos
        $item['stock_g']         = round($stockG, 1);
        $item['stock_kg']        = round($stockG / 1000, 3);
        $item['costo_por_g']     = $costBase > 0 ? round($costBase, 5) : null;
        $item['costo_por_kg']    = $costBase > 0 ? round($costBase * 1000, 4) : null;
        $porciones               = $porcionBase > 0 ? floor($stockG / $porcionBase) : 0;
    } else {
        // Unidad contable
        $item['costo_por_unidad'] = $precio > 0 ? round($precio, 4) : null;
        $porciones                = $porcion > 0 ? floor($stock / $porcion) : (int)$stock;
    }

    $item['porciones_disp'] = $porciones;
    $item['alerta']         = $stock <= $minimo && $minimo > 0;
    $item['critico']        = $stock <= ($minimo * 0.5) && $minimo > 0;

    return $item;
}

/**
 * Convierte cualquier valor a la unidad base (ml para líquidos, g para pesos)
 */
function normalizar(float $valor, string $unidad): float {
    return match($unidad) {
        'L'  => $valor * 1000,
        'oz' => $valor * ML_PER_OZ,
        'cl' => $valor * 10,
        'kg' => $valor * 1000,
        'lb' => $valor * 453.592,
        default => $valor, // ml, g, unidad → sin cambio
    };
}

if ($method === 'POST') {
    requireRole('admin','manager');
    $b = body();
    if (empty($b['nombre'])) fail('nombre requerido');
    $stmt = db()->prepare('INSERT INTO inventario
        (nombre,categoria,tipo_unidad,unidad,capacidad_total,stock_actual,stock_minimo,
         porcion_std,porcion_unidad,precio_costo,proveedor,observaciones)
        VALUES (?,?,?,?,?,?,?,?,?,?,?,?)');
    $stmt->execute([
        clean($b['nombre']),
        $b['categoria']      ?? 'otros',
        $b['tipo_unidad']    ?? 'unidad',
        $b['unidad']         ?? 'unidad',
        $b['capacidad_total'] ?? null,
        $b['stock_actual']   ?? 0,
        $b['stock_minimo']   ?? 0,
        $b['porcion_std']    ?? null,
        $b['porcion_unidad'] ?? null,
        $b['precio_costo']   ?? 0,
        clean($b['proveedor']    ?? ''),
        clean($b['observaciones'] ?? ''),
    ]);
    ok(['id' => db()->lastInsertId()], 'Item creado');
}

if ($method === 'PUT') {
    requireRole('admin','manager');
    if (!$id) fail('ID requerido');
    $b = body();
    $allowed = ['nombre','categoria','tipo_unidad','unidad','capacidad_total','stock_actual',
                'stock_minimo','porcion_std','porcion_unidad','precio_costo','proveedor','observaciones'];
    $fields=[]; $vals=[];
    foreach ($allowed as $f) {
        if (array_key_exists($f, $b)) {
            $fields[] = "$f=?";
            $vals[]   = in_array($f, ['nombre','proveedor','observaciones']) ? clean((string)$b[$f]) : $b[$f];
        }
    }
    if (!$fields) fail('Nada que actualizar');
    $vals[] = $id;
    db()->prepare('UPDATE inventario SET '.implode(',',$fields).' WHERE id=?')->execute($vals);
    ok(null,'Item actualizado');
}

if ($method === 'DELETE') {
    requireRole('admin','manager');
    if (!$id) fail('ID requerido');
    db()->prepare('UPDATE inventario SET activo=0 WHERE id=?')->execute([$id]);
    ok(null,'Item desactivado');
}

fail('Método no permitido',405);
