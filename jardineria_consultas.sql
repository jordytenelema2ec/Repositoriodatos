-- ============================================================
-- BASE DE DATOS: JARDINERÍA
-- CONSULTAS SQL - DEBER
-- ============================================================

USE jardineria;

-- ============================================================
-- 1. Listar información básica de las oficinas
-- ============================================================
SELECT
    codigo_oficina,
    ciudad,
    pais,
    telefono
FROM oficina;

-- ============================================================
-- 2. Obtener los empleados por oficina
-- ============================================================
SELECT
    e.codigo_oficina,
    e.nombre,
    e.apellido1,
    e.apellido2,
    e.puesto
FROM empleado e
ORDER BY e.codigo_oficina;

-- ============================================================
-- 3. Calcular el promedio del límite de crédito de los clientes por región
-- ============================================================
SELECT
    region,
    AVG(limite_credito) AS promedio_limite_credito
FROM cliente
GROUP BY region
ORDER BY promedio_limite_credito DESC;

-- ============================================================
-- 4. Listar clientes con sus representantes de ventas
-- ============================================================
SELECT
    c.nombre_cliente,
    CONCAT(e.nombre, ' ', e.apellido1, ' ', IFNULL(e.apellido2, '')) AS representante_ventas
FROM cliente c
JOIN empleado e ON c.codigo_empleado_rep_ventas = e.codigo_empleado;

-- ============================================================
-- 5. Obtener productos disponibles y en stock
-- ============================================================
SELECT
    codigo_producto,
    nombre,
    cantidad_en_stock
FROM producto
WHERE cantidad_en_stock >= 1
ORDER BY cantidad_en_stock DESC;

-- ============================================================
-- 6. Productos con precios por debajo del promedio
-- ============================================================
SELECT
    codigo_producto,
    nombre,
    precio_venta
FROM producto
WHERE precio_venta < (SELECT AVG(precio_venta) FROM producto)
ORDER BY precio_venta;

-- ============================================================
-- 7. Pedidos pendientes por cliente
-- ============================================================
SELECT
    p.codigo_pedido,
    p.estado,
    c.nombre_cliente
FROM pedido p
JOIN cliente c ON p.codigo_cliente = c.codigo_cliente
WHERE p.estado <> 'Entregado'
ORDER BY c.nombre_cliente;

-- ============================================================
-- 8. Total de productos por categoría (gama)
-- ============================================================
SELECT
    gama,
    COUNT(*) AS total_productos
FROM producto
GROUP BY gama
ORDER BY total_productos DESC;

-- ============================================================
-- 9. Ingresos totales generados por cliente
-- ============================================================
SELECT
    c.nombre_cliente,
    SUM(pa.total) AS ingresos_totales
FROM cliente c
JOIN pago pa ON c.codigo_cliente = pa.codigo_cliente
GROUP BY c.codigo_cliente, c.nombre_cliente
ORDER BY ingresos_totales DESC;

-- ============================================================
-- 10. Pedidos realizados en un rango de fechas
-- (Ejemplo: entre 2008-01-01 y 2009-01-01)
-- ============================================================
SELECT
    codigo_pedido,
    fecha_pedido
FROM pedido
WHERE fecha_pedido BETWEEN '2008-01-01' AND '2009-01-01'
ORDER BY fecha_pedido;

-- ============================================================
-- 11. Detalles de un pedido específico
-- (Ejemplo: pedido número 1)
-- ============================================================
SELECT
    dp.codigo_pedido,
    dp.codigo_producto,
    pr.nombre AS nombre_producto,
    dp.cantidad,
    dp.precio_unidad,
    (dp.cantidad * dp.precio_unidad) AS precio_total_linea
FROM detalle_pedido dp
JOIN producto pr ON dp.codigo_producto = pr.codigo_producto
WHERE dp.codigo_pedido = 1;

-- ============================================================
-- 12. Productos más vendidos
-- ============================================================
SELECT
    dp.codigo_producto,
    pr.nombre,
    SUM(dp.cantidad) AS total_vendido
FROM detalle_pedido dp
JOIN producto pr ON dp.codigo_producto = pr.codigo_producto
GROUP BY dp.codigo_producto, pr.nombre
ORDER BY total_vendido DESC;

-- ============================================================
-- 13. Pedidos con un valor total superior al promedio
-- ============================================================
SELECT
    codigo_pedido,
    SUM(cantidad * precio_unidad) AS valor_total
FROM detalle_pedido
GROUP BY codigo_pedido
HAVING valor_total > (
    SELECT AVG(total_pedido) FROM (
        SELECT SUM(cantidad * precio_unidad) AS total_pedido
        FROM detalle_pedido
        GROUP BY codigo_pedido
    ) AS sub
)
ORDER BY valor_total DESC;

-- ============================================================
-- 14. Clientes sin representante de ventas asignado
-- ============================================================
SELECT
    codigo_cliente,
    nombre_cliente,
    telefono
FROM cliente
WHERE codigo_empleado_rep_ventas IS NULL;

-- ============================================================
-- 15. Número total de empleados por oficina
-- ============================================================
SELECT
    codigo_oficina,
    COUNT(*) AS total_empleados
FROM empleado
GROUP BY codigo_oficina
ORDER BY total_empleados DESC;

-- ============================================================
-- 16. Pagos realizados con una forma de pago específica
-- (Ejemplo: PayPal)
-- ============================================================
SELECT
    pa.codigo_cliente,
    c.nombre_cliente,
    pa.forma_pago,
    pa.fecha_pago,
    pa.total
FROM pago pa
JOIN cliente c ON pa.codigo_cliente = c.codigo_cliente
WHERE pa.forma_pago = 'PayPal'
ORDER BY pa.fecha_pago;

-- ============================================================
-- 17. Ingresos mensuales
-- ============================================================
SELECT
    YEAR(fecha_pago)  AS anio,
    MONTH(fecha_pago) AS mes,
    SUM(total)        AS ingresos_mes
FROM pago
GROUP BY YEAR(fecha_pago), MONTH(fecha_pago)
ORDER BY anio, mes;

-- ============================================================
-- 18. Clientes con múltiples pedidos
-- ============================================================
SELECT
    c.nombre_cliente,
    COUNT(p.codigo_pedido) AS total_pedidos
FROM cliente c
JOIN pedido p ON c.codigo_cliente = p.codigo_cliente
GROUP BY c.codigo_cliente, c.nombre_cliente
HAVING total_pedidos > 1
ORDER BY total_pedidos DESC;

-- ============================================================
-- 19. Pedidos que incluyen productos agotados (stock = 0)
-- ============================================================
SELECT DISTINCT
    dp.codigo_pedido,
    dp.codigo_producto,
    pr.nombre AS nombre_producto,
    pr.cantidad_en_stock
FROM detalle_pedido dp
JOIN producto pr ON dp.codigo_producto = pr.codigo_producto
WHERE pr.cantidad_en_stock = 0;

-- ============================================================
-- 20. Promedio, máximo y mínimo del límite de crédito por país
-- ============================================================
SELECT
    pais,
    AVG(limite_credito) AS promedio_limite,
    MAX(limite_credito) AS maximo_limite,
    MIN(limite_credito) AS minimo_limite
FROM cliente
GROUP BY pais
ORDER BY promedio_limite DESC;

-- ============================================================
-- 21. Historial de transacciones de un cliente específico
-- (Ejemplo: cliente con código 1)
-- ============================================================
SELECT
    pa.fecha_pago,
    pa.total,
    pa.forma_pago,
    pa.id_transaccion
FROM pago pa
WHERE pa.codigo_cliente = 1
ORDER BY pa.fecha_pago;

-- ============================================================
-- 22. Empleados sin jefe directo asignado
-- ============================================================
SELECT
    codigo_empleado,
    nombre,
    apellido1,
    apellido2,
    puesto
FROM empleado
WHERE codigo_jefe IS NULL;

-- ============================================================
-- 23. Productos cuyo precio supera el promedio de su gama
-- ============================================================
SELECT
    p.codigo_producto,
    p.nombre,
    p.gama,
    p.precio_venta,
    gp_avg.promedio_gama
FROM producto p
JOIN (
    SELECT gama, AVG(precio_venta) AS promedio_gama
    FROM producto
    GROUP BY gama
) AS gp_avg ON p.gama = gp_avg.gama
WHERE p.precio_venta > gp_avg.promedio_gama
ORDER BY p.gama, p.precio_venta DESC;

-- ============================================================
-- 24. Promedio de días de entrega por estado
-- ============================================================
SELECT
    estado,
    AVG(DATEDIFF(fecha_entrega, fecha_pedido)) AS promedio_dias_entrega
FROM pedido
WHERE fecha_entrega IS NOT NULL
GROUP BY estado
ORDER BY promedio_dias_entrega;

-- ============================================================
-- 25. Países con la cantidad de clientes que tienen más de un pedido
-- ============================================================
SELECT
    c.pais,
    COUNT(DISTINCT c.codigo_cliente) AS clientes_con_multiples_pedidos
FROM cliente c
JOIN pedido p ON c.codigo_cliente = p.codigo_cliente
GROUP BY c.codigo_cliente, c.pais
HAVING COUNT(p.codigo_pedido) > 1
ORDER BY clientes_con_multiples_pedidos DESC;
