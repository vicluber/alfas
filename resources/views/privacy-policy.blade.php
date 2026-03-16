<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Política de Privacidad — Alfas</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, sans-serif;
            font-size: 16px;
            line-height: 1.7;
            color: #2d3748;
            background-color: #f7fafc;
        }

        header {
            background-color: #3291a1;
            color: #fff;
            padding: 28px 24px;
            text-align: center;
        }

        header h1 {
            font-size: 1.6rem;
            font-weight: 700;
            letter-spacing: 0.5px;
        }

        header p {
            margin-top: 6px;
            font-size: 0.9rem;
            opacity: 0.85;
        }

        main {
            max-width: 860px;
            margin: 0 auto;
            padding: 32px 20px 60px;
        }

        section {
            background: #fff;
            border-radius: 10px;
            padding: 28px 28px 20px;
            margin-bottom: 20px;
            box-shadow: 0 1px 4px rgba(0,0,0,0.07);
        }

        h2 {
            font-size: 1.1rem;
            font-weight: 700;
            color: #3291a1;
            margin-bottom: 14px;
            padding-bottom: 8px;
            border-bottom: 2px solid #e8f4f6;
        }

        p {
            margin-bottom: 12px;
            color: #4a5568;
        }

        ul {
            padding-left: 22px;
            margin-bottom: 12px;
            color: #4a5568;
        }

        li {
            margin-bottom: 6px;
        }

        strong {
            color: #2d3748;
        }

        a {
            color: #3291a1;
            text-decoration: none;
        }

        a:hover {
            text-decoration: underline;
        }

        .intro {
            background: #e8f4f6;
            border-left: 4px solid #3291a1;
            padding: 16px 20px;
            border-radius: 6px;
            margin-bottom: 24px;
            color: #2d5f68;
            font-size: 0.95rem;
        }

        footer {
            text-align: center;
            padding: 20px;
            font-size: 0.82rem;
            color: #a0aec0;
        }
    </style>
</head>
<body>

<header>
    <h1>Política de Privacidad</h1>
    <p>Alfas — Ahorro Inteligente &nbsp;|&nbsp; Última actualización: {{ date('d/m/Y') }}</p>
</header>

<main>

    <div class="intro">
        En <strong>Alfas</strong> valoramos tu privacidad. Esta política explica qué información recopilamos, cómo la usamos y qué derechos tenés sobre tus datos personales, de acuerdo con la <strong>Ley 25.326 de Protección de Datos Personales</strong> de la República Argentina.
    </div>

    <section>
        <h2>1. Responsable del tratamiento</h2>
        <p>
            <strong>Alfas</strong> es la plataforma responsable del tratamiento de los datos personales recopilados a través de la aplicación y el sitio web asociado.
        </p>
        <p>Podés contactarnos en: <a href="mailto:admin@alfas.com.ar">admin@alfas.com.ar</a></p>
    </section>

    <section>
        <h2>2. Datos personales que recopilamos</h2>
        <p>Según el tipo de cuenta, recopilamos los siguientes datos:</p>

        <p><strong>Al registrarte (todos los usuarios):</strong></p>
        <ul>
            <li>Nombre y apellido</li>
            <li>Dirección de correo electrónico</li>
            <li>Contraseña (almacenada de forma cifrada)</li>
            <li>Nombre de usuario (opcional)</li>
            <li>Ubicación geográfica: provincia, ciudad y barrio (opcional)</li>
        </ul>

        <p><strong>Usuarios de negocio o agencia:</strong></p>
        <ul>
            <li>Nombre y dirección del negocio o agencia</li>
            <li>CUIT/CUIL (número de identificación fiscal)</li>
            <li>CBU/CVU y alias de MercadoPago (para acreditaciones)</li>
            <li>Logo o imágenes del negocio</li>
            <li>Credenciales OAuth de MercadoPago (token de acceso, token de actualización, ID de usuario y clave pública)</li>
        </ul>

        <p><strong>En transacciones y planes:</strong></p>
        <ul>
            <li>Datos de facturación (tipo de comprobante, condición tributaria)</li>
            <li>Historial de compras y pagos</li>
            <li>Información del plan contratado (fechas, destino, módulo)</li>
        </ul>
    </section>

    <section>
        <h2>3. Finalidad del tratamiento</h2>
        <p>Utilizamos tus datos para:</p>
        <ul>
            <li>Crear y gestionar tu cuenta de usuario</li>
            <li>Procesar pagos y emitir comprobantes</li>
            <li>Conectar clientes con negocios y agencias participantes</li>
            <li>Distribuir ingresos entre los distintos actores de la plataforma</li>
            <li>Enviarte notificaciones sobre tu plan, compras e invitaciones</li>
            <li>Verificar tu identidad y cumplir con requisitos legales y fiscales</li>
            <li>Mejorar la experiencia de uso y el servicio en general</li>
        </ul>
    </section>

    <section>
        <h2>4. Pagos y MercadoPago</h2>
        <p>
            Los pagos en Alfas se procesan a través de <strong>MercadoPago</strong>. Al realizar una compra o conectar tu cuenta de negocio, MercadoPago puede recopilar datos adicionales según su propia <a href="https://www.mercadopago.com.ar/privacidad" target="_blank" rel="noopener">Política de Privacidad</a>.
        </p>
        <p>
            Alfas almacena los <strong>tokens de acceso OAuth</strong> de MercadoPago para los negocios, exclusivamente para procesar cobros en nombre de cada comercio. Estos tokens se renuevan automáticamente y se invalidan si el negocio desvincula su cuenta.
        </p>
        <p>
            <strong>Alfas no almacena datos de tarjetas de crédito o débito.</strong> Toda la información de medios de pago es gestionada directamente por MercadoPago.
        </p>
    </section>

    <section>
        <h2>5. Cookies y datos de sesión</h2>
        <p>La aplicación utiliza:</p>
        <ul>
            <li><strong>Cookie de sesión</strong> (<code>alfas_session</code>): identifica tu sesión activa. Solo accesible por el servidor (HTTP-only).</li>
            <li><strong>Cookie CSRF</strong>: protege contra ataques de falsificación de solicitudes.</li>
            <li><strong>Token de recordarme</strong> (opcional): mantiene tu sesión iniciada entre visitas.</li>
        </ul>
        <p>No utilizamos cookies de rastreo de terceros ni publicidad comportamental.</p>
    </section>

    <section>
        <h2>6. Almacenamiento de archivos</h2>
        <p>
            Los archivos que subís a la plataforma (logos, imágenes de productos, documentos de respaldo) se almacenan de forma segura en nuestros servidores. Los metadatos del archivo (nombre, tipo MIME, ruta) se registran en la base de datos.
        </p>
        <p>El acceso a documentos sensibles (como comprobantes de negocios) se realiza mediante <strong>URLs firmadas y con tiempo de expiración</strong>.</p>
    </section>

    <section>
        <h2>7. Terceros con acceso a datos</h2>
        <p>Compartimos datos con los siguientes proveedores únicamente en la medida necesaria para operar el servicio:</p>
        <ul>
            <li><strong>MercadoPago</strong>: procesamiento de pagos y OAuth para negocios</li>
            <li><strong>Proveedor de correo electrónico (SMTP)</strong>: envío de notificaciones, verificación de email y recuperación de contraseña</li>
            <li><strong>Servicio de almacenamiento de archivos</strong>: imágenes y documentos subidos por usuarios</li>
        </ul>
        <p>No vendemos ni cedemos tus datos personales a terceros con fines comerciales.</p>
    </section>

    <section>
        <h2>8. Seguridad</h2>
        <p>Implementamos las siguientes medidas para proteger tu información:</p>
        <ul>
            <li>Contraseñas almacenadas con hash seguro (bcrypt)</li>
            <li>Autenticación mediante tokens (Laravel Sanctum) con protección CSRF</li>
            <li>Cookies de sesión con atributo HTTP-only</li>
            <li>URLs firmadas para acceso a archivos sensibles</li>
            <li>Control de acceso basado en roles en todos los endpoints de la API</li>
            <li>Validación y expiración automática de tokens de MercadoPago</li>
        </ul>
    </section>

    <section>
        <h2>9. Retención de datos</h2>
        <p>
            Conservamos tus datos mientras tu cuenta esté activa o mientras sea necesario para cumplir con obligaciones legales, resolver disputas y hacer cumplir nuestros acuerdos.
        </p>
        <p>Podés solicitar la eliminación de tu cuenta y tus datos personales en cualquier momento escribiéndonos a <a href="mailto:admin@alfas.com.ar">admin@alfas.com.ar</a>.</p>
    </section>

    <section>
        <h2>10. Tus derechos</h2>
        <p>De acuerdo con la Ley 25.326 (Argentina), tenés derecho a:</p>
        <ul>
            <li><strong>Acceso</strong>: solicitar qué datos personales tuyos almacenamos</li>
            <li><strong>Rectificación</strong>: corregir datos inexactos o incompletos</li>
            <li><strong>Supresión</strong>: solicitar la eliminación de tus datos ("derecho al olvido")</li>
            <li><strong>Confidencialidad</strong>: oponerte a ciertos tratamientos de tus datos</li>
        </ul>
        <p>Para ejercer cualquiera de estos derechos, escribinos a <a href="mailto:admin@alfas.com.ar">admin@alfas.com.ar</a>.</p>
    </section>

    <section>
        <h2>11. Menores de edad</h2>
        <p>
            Alfas no está dirigida a menores de 18 años. No recopilamos conscientemente datos de menores. Si sos padre, madre o tutor/a y creés que tu hijo/a nos proporcionó datos, contactanos para eliminarlos.
        </p>
    </section>

    <section>
        <h2>12. Cambios a esta política</h2>
        <p>
            Podemos actualizar esta política periódicamente. Te notificaremos sobre cambios significativos por correo electrónico o mediante un aviso destacado en la aplicación. El uso continuado de la plataforma tras los cambios implica la aceptación de la política actualizada.
        </p>
    </section>

    <section>
        <h2>13. Contacto</h2>
        <p>Si tenés preguntas sobre esta política o sobre el tratamiento de tus datos, contactanos en:</p>
        <ul>
            <li>Email: <a href="mailto:admin@alfas.com.ar">admin@alfas.com.ar</a></li>
        </ul>
    </section>

</main>

<footer>
    &copy; {{ date('Y') }} Alfas — Todos los derechos reservados
</footer>

</body>
</html>
