# File Storage System

Sistema de almacenamiento de archivos que soporta almacenamiento local (desarrollo) y FTP externo (producción).

---

## 🎯 Qué Es

El sistema permite subir imágenes de productos, logos de negocios y documentos. En desarrollo usa almacenamiento local, en producción usa FTP para almacenar archivos en un hosting externo (alfas.com.ar).

**Problema resuelto:** Render.com tiene almacenamiento efímero - los archivos se pierden cuando el container se reinicia. Con FTP externo, los archivos persisten.

---

## 🔄 Flujo de Subida

```
1. Usuario selecciona archivo en frontend
2. FileUploadField.vue sube a /api/upload
3. FileUploadController detecta si FTP está configurado
4. Archivo se guarda en disco local o FTP
5. Se retorna: stored_file_name, original_file_name, mime_type, full_url
6. Al crear producto, se crea registro en tabla `files`
7. Frontend muestra imagen usando `file.full_url`
```

---

## 📁 Archivos Involucrados

### Backend

**`config/filesystems.php`**
- Configuración del disco `ftp` con variables de entorno
- `external_storage_url` - URL pública donde se sirven los archivos

**`app/Http/Controllers/FileUploadController.php`**
- `getStorageDisk()` - Retorna 'ftp' si está configurado, sino 'public'
- `upload()` - Sube archivo y retorna metadata incluyendo `full_url`

**`app/Models/File.php`**
- Modelo que representa archivos subidos
- `full_url` accessor - Construye URL completa (externa o local)
- `$appends = ['full_url']` - Incluye full_url en serialización

**`app/Http/Resources/FileResource.php`**
- Incluye `full_url` en respuestas API

**`app/Services/FileService.php`**
- `createFromFileData()` - Crea registro File desde datos de upload

### Frontend

**`resources/js/components/common/form-fields/FileUploadField.vue`**
- Componente de subida con preview
- Emite `upload-success` con datos del archivo

**Componentes que muestran imágenes:**
- `ProductItem.vue` - `product.file.full_url`
- `MarketplaceProductItem.vue` - `product.file.full_url`
- `Business.vue` - `product.file.full_url`
- `Client.vue` - `business.logo.full_url`
- `CreateProduct.vue` - `uploadedFileData.full_url` (preview)
- `EditProduct.vue` - `fetchedProduct.file.full_url`

---

## ⚙️ Configuración

### Variables de Entorno (Producción - Render.com)

```env
FTP_HOST=ftp.alfas.com.ar
FTP_USERNAME=tu_usuario_ftp
FTP_PASSWORD="contraseña_con_caracteres_especiales"
FTP_ROOT=/public_html/storage/alfas
FTP_PORT=21
FTP_SSL=false
EXTERNAL_STORAGE_URL=https://alfas.com.ar/storage/alfas
```

**Nota:** Si la contraseña tiene `#`, envolverla en comillas dobles.

### Desarrollo Local

No se necesita configuración. Sin `FTP_HOST`, usa disco `public` local.
Requiere ejecutar: `php artisan storage:link`

---

## 📂 Estructura en Hosting Externo

```
/public_html/
└── storage/
    └── alfas/
        ├── products/          # Imágenes de productos
        │   └── abc123.png
        ├── logos/             # Logos de negocios
        │   └── xyz789.png
        └── business_proofs/   # Documentos de prueba
            └── doc456.pdf
```

### Permisos Requeridos

- **Carpetas:** `755` (rwxr-xr-x)
- **Archivos:** `644` (rw-r--r--)

```bash
# Establecer permisos recursivamente
find /public_html/storage/alfas -type d -exec chmod 755 {} \;
find /public_html/storage/alfas -type f -exec chmod 644 {} \;
```

---

## 🔗 URLs de Archivos

### Producción (FTP)
```
https://alfas.com.ar/storage/alfas/products/abc123.png
```

### Desarrollo (Local)
```
https://alfas.ddev.site/storage/products/abc123.png
```

La lógica está en `File::getFullUrlAttribute()`:
```php
public function getFullUrlAttribute(): string
{
    $externalUrl = config('filesystems.external_storage_url');

    if ($externalUrl) {
        return rtrim($externalUrl, '/') . '/' . $this->file_path;
    }

    return '/storage/' . $this->file_path;
}
```

---

## 📦 Dependencias

**composer.json:**
```json
"league/flysystem-ftp": "^3.0"
```

**Dockerfile:**
```dockerfile
docker-php-ext-install ... ftp
```

---

## 🗄️ Base de Datos

### Tabla `files`

| Columna     | Tipo         | Descripción                              |
|-------------|--------------|------------------------------------------|
| id          | bigint       | Primary key                              |
| file_path   | varchar(255) | Ruta relativa (ej: `products/abc123.png`)|
| file_name   | varchar(255) | Nombre original del archivo              |
| mime_type   | varchar(100) | Tipo MIME (ej: `image/png`)              |
| created_at  | timestamp    | Fecha de creación                        |
| updated_at  | timestamp    | Fecha de actualización                   |

### Relaciones

- `Product` → `belongsTo(File)` via `file_id`
- `Business` → `belongsTo(File)` via `logo_id`

---

## ✅ Validaciones

**FileUploadController:**
```php
'file' => 'required|file|mimes:pdf,jpg,png|max:2048'
```

- Tipos permitidos: PDF, JPG, PNG
- Tamaño máximo: 2 MB

---

## 🐛 Troubleshooting

### Imágenes no se muestran (404)

1. **Desarrollo:** Verificar que existe symlink
   ```bash
   ls -la public/ | grep storage
   # Debe mostrar: storage -> ../storage/app/public
   ```
   Si no existe: `php artisan storage:link`

2. **Producción:** Verificar permisos en hosting
   ```bash
   chmod 755 /public_html/storage/alfas
   chmod 755 /public_html/storage/alfas/products
   ```

### Error "FtpAdapter not found"

Falta el paquete FTP:
```bash
composer require league/flysystem-ftp
```

Y la extensión PHP en Dockerfile:
```dockerfile
docker-php-ext-install ... ftp
```

### Error "port must be of type int"

El puerto se pasa como string. Verificar cast en `filesystems.php`:
```php
'port' => (int) env('FTP_PORT', 21),
```

### `full_url` no aparece en API

Verificar que `FileResource.php` incluye:
```php
'full_url' => $this->full_url,
```
