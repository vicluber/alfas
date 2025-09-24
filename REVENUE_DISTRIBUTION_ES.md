# Sistema de Distribución de Ingresos - Proyecto Alfas

## Descripción General

El Sistema de Distribución de Ingresos divide automáticamente los montos de las transacciones entre diferentes partes basándose en reglas de porcentaje configurables. Cuando se crea una factura, el sistema determina las reglas de distribución apropiadas y crea registros de distribución de ingresos para cada receptor.

## Conceptos Clave

### Tipos de Transacciones (invoice_type)
- **`plan_purchase`**: Usuario compra plan directamente desde la plataforma
- **`product_purchase`**: Usuario compra producto con descuento de un negocio  
- **`agency_sale`**: Agencia vende plan a cliente
- **`marketplace_sale`**: Usuario compra descuento revendido

### Roles de Receptores
- **`platform`**: Plataforma Alfas (Person ID 1)
- **`business`**: Propietario del negocio que proporciona el producto/servicio
- **`agent`**: Representante de agencia que realiza la venta
- **`reseller`**: Propietario original del descuento en marketplace
- **`host`**: Socio de alojamiento (uso futuro)

### Segmentación por Módulo Alfa
- Las reglas pueden ser **por defecto globales** (alfa_module_id = null) o **específicas del módulo**
- Las reglas específicas del módulo anulan los valores por defecto globales
- Permite diferentes divisiones de ingresos por región/industria

## Esquema de Base de Datos

### revenue_distribution_rules
Define las divisiones de porcentaje para cada combinación de invoice_type + alfa_module_id + receiver_role.

```sql
CREATE TABLE revenue_distribution_rules (
    id BIGINT PRIMARY KEY,
    invoice_type VARCHAR(255),           -- plan_purchase, product_purchase, etc.
    alfa_module_id BIGINT NULL,          -- NULL para valores por defecto globales
    receiver_role VARCHAR(255),          -- business, agent, platform, etc.
    percentage DECIMAL(5,2),             -- 0.00 a 100.00
    is_global_default BOOLEAN DEFAULT 0, -- true cuando alfa_module_id es null
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    
    UNIQUE KEY unique_rule_combination (invoice_type, alfa_module_id, receiver_role),
    KEY idx_lookup (invoice_type, alfa_module_id),
    KEY idx_defaults (invoice_type, is_global_default)
);
```

### revenue_distributions  
Rastrea las divisiones reales de ingresos para cada factura.

```sql
CREATE TABLE revenue_distributions (
    id BIGINT PRIMARY KEY,
    invoice_id BIGINT,                      -- Enlaces a tabla invoices
    revenue_distribution_rule_id BIGINT,    -- Regla que fue aplicada
    receiver_person_id BIGINT NULL,         -- Quién recibe el dinero
    receiver_role VARCHAR(255),             -- business, agent, platform, etc.
    percentage DECIMAL(5,2),                -- Porcentaje de la regla (copiado)
    amount DECIMAL(10,2),                   -- Monto calculado
    status VARCHAR(255) DEFAULT 'pending',  -- pending, processed, failed
    processed_at TIMESTAMP NULL,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    
    KEY idx_invoice (invoice_id),
    KEY idx_receiver (receiver_person_id),
    KEY idx_status (status)
);
```

## Cómo Funciona

### 1. Resolución de Reglas
Cuando se crea una factura, el sistema:

1. **Determina alfa_module_id** de la entidad asociada:
   - Facturas de planes: `plan.alfa_module_id`
   - Facturas de productos: `product.alfa_module_id` 
   - Compras directas: `buyer.user.alfa_module_id`

2. **Carga reglas de distribución**:
   - Primero intenta reglas específicas del módulo para invoice_type + alfa_module_id
   - Se revierte a valores por defecto globales si no existen reglas específicas del módulo

3. **Valida que los porcentajes sumen 100%**

### 2. Resolución de Receptores
El sistema determina quién recibe dinero basado en receiver_role:

- **`platform`**: Siempre Person ID 1 (empresa Alfas)
- **`business`**: Primera persona asociada con el negocio del producto
- **`agent`**: El seller_person_id de la factura
- **`reseller`**: El seller_person_id (contexto marketplace)
- **`host`**: Futuras asociaciones de alojamiento

### 3. Distribución Automática
Las distribuciones de ingresos se crean automáticamente cuando se crean facturas vía el método `Invoice::booted()`.

## Reglas por Defecto (Sembradas)

### Compra de Plan (100% a plataforma)
- Plataforma: 100%

### Compra de Producto (90% negocio, 10% plataforma)
- Negocio: 90%
- Plataforma: 10%

### Venta de Agencia (30% agente, 70% plataforma)  
- Agente: 30%
- Plataforma: 70%

### Venta de Marketplace (70% revendedor, 20% negocio, 10% plataforma)
- Revendedor: 70%
- Negocio: 20% 
- Plataforma: 10%

## Ejemplos de Uso

### Creando Reglas Personalizadas
```php
// Reglas específicas del módulo para compra de productos
RevenueDistributionRule::create([
    'invoice_type' => 'product_purchase',
    'alfa_module_id' => 2, // Módulo de turismo
    'receiver_role' => 'business',
    'percentage' => 85.00,
    'is_global_default' => false,
]);

RevenueDistributionRule::create([
    'invoice_type' => 'product_purchase', 
    'alfa_module_id' => 2,
    'receiver_role' => 'platform',
    'percentage' => 15.00,
    'is_global_default' => false,
]);
```

### Verificando Distribución
```php
$invoice = Invoice::find(1);

// Verificar si se creó la distribución
if ($invoice->hasRevenueDistribution()) {
    // Obtener resumen de distribución
    $summary = $invoice->getDistributionSummary();
    
    echo "Total: {$summary['total_amount']}\n";
    foreach ($summary['distributions'] as $dist) {
        echo "{$dist['role']}: {$dist['percentage']}% = {$dist['amount']}\n";
    }
}
```

### Distribución Manual
```php
use App\Services\RevenueDistributionService;

$service = new RevenueDistributionService();

// Distribuir ingresos para factura específica
$success = $service->distributeRevenue($invoice);

// Procesar distribuciones pendientes
$service->processPendingDistributions();
```

## Instalación y Configuración

### 1. Ejecutar Migraciones
```bash
php artisan migrate
```

### 2. Sembrar Reglas por Defecto
```bash
php artisan db:seed --class=RevenueDistributionRuleSeeder
```

### 3. Verificar Configuración
```php
// Verificar que existen valores por defecto globales
$rules = RevenueDistributionRule::globalDefaults()->get();
echo "Cantidad de reglas globales: " . $rules->count();

// Verificar que los porcentajes sumen 100
$valid = RevenueDistributionRule::validatePercentageSum('product_purchase');
echo $valid ? "Reglas válidas" : "Porcentajes inválidos";
```

## Características Principales

### ✅ Distribución Automática
- Divisiones de ingresos creadas automáticamente cuando se crean facturas
- No requiere intervención manual

### ✅ Reglas Flexibles
- Valores por defecto globales con anulaciones específicas del módulo
- Fácil agregar nuevos tipos de transacciones y roles de receptores

### ✅ Validación
- Asegura que los porcentajes sumen 100% por grupo de reglas
- Valida unicidad de reglas

### ✅ Rastro de Auditoría
- Seguimiento completo de todas las distribuciones de ingresos
- Seguimiento de estados (pending, processed, failed)

### ✅ Listo para Integración
- Patrón de servicio listo para integración con procesador de pagos
- Gestión de estados para flujos de trabajo de procesamiento

## Gestión de Configuración

### Agregando Nuevos Tipos de Transacciones
1. Agregar nuevo valor `invoice_type` en reglas
2. Crear reglas correspondientes con roles de receptores
3. Actualizar `RevenueDistributionService::getReceiverPersonId()` si es necesario

### Agregando Nuevos Roles de Receptores
1. Agregar rol a reglas de distribución
2. Actualizar método `getReceiverPersonId()` para manejar resolución de roles
3. Considerar agregar reglas de validación

### Reglas Específicas de Módulo
Las reglas específicas de módulo anulan automáticamente los valores por defecto globales:

```php
// Esto se usará en lugar de valores por defecto globales para alfa_module_id = 3
RevenueDistributionRule::create([
    'invoice_type' => 'product_purchase',
    'alfa_module_id' => 3,
    'receiver_role' => 'business', 
    'percentage' => 95.00,
]);
```

## Mejoras Futuras

### Integración de Procesamiento de Pagos
El sistema está diseñado para integrarse con procesadores de pagos:

```php
// En RevenueDistributionService::processDistribution()
// - Transferencias MercadoPago
// - Transferencias bancarias  
// - Créditos de billetera
// - Pagos con criptomonedas
```

### Condiciones Avanzadas
Extender reglas para soportar:
- Condiciones geográficas (city_id, state_id)
- Condiciones de método de adquisición (directo vs invitación)
- Reglas basadas en tiempo (ajustes estacionales)
- Niveles basados en volumen

### Reportes y Analítica
- Reportes de distribución de ingresos por período
- Estados de ganancias de receptores
- Seguimiento de comisiones de plataforma
- Análisis de rendimiento de módulos

## Solución de Problemas

### No Se Encontraron Reglas
Si no se encuentran reglas de distribución:
1. Verificar que se han ejecutado los seeders
2. Verificar que la resolución de alfa_module_id está funcionando
3. Asegurar que existen valores por defecto globales para el invoice_type

### Los Porcentajes No Suman 100%
```php
// Verificar validez de reglas
$isValid = RevenueDistributionRule::validatePercentageSum('product_purchase', $moduleId);
if (!$isValid) {
    // Corregir reglas o agregar roles faltantes
}
```

### Distribución No Creada
Verificar logs de Laravel para errores en el método `Invoice::booted()` o `RevenueDistributionService`.

---

Este sistema proporciona una base sólida para la distribución de ingresos que puede crecer con las necesidades de la plataforma mientras mantiene simplicidad y confiabilidad.