<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Error al Enviar Invitación - Alfas</title>
    <style>
        body {
            font-family: ui-sans-serif, system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Noto Sans", sans-serif;
            background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%);
            margin: 0;
            padding: 0;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .container {
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(50, 145, 161, 0.2);
            padding: 3rem;
            max-width: 500px;
            margin: 2rem;
            text-align: center;
        }
        .error-icon {
            color: #dc3545;
            font-size: 4rem;
            margin-bottom: 1.5rem;
        }
        h1 {
            color: #2c3e50;
            font-size: 1.75rem;
            font-weight: 700;
            margin-bottom: 1rem;
        }
        .message {
            color: #495057;
            font-size: 1.1rem;
            line-height: 1.6;
            margin-bottom: 1.5rem;
        }
        .error-details {
            background: #f8d7da;
            border-radius: 12px;
            padding: 1.5rem;
            margin: 1.5rem 0;
            border-left: 4px solid #dc3545;
            color: #721c24;
            font-size: 0.9rem;
        }
        .footer {
            color: #6c757d;
            font-size: 0.9rem;
            margin-top: 2rem;
            padding-top: 1.5rem;
            border-top: 1px solid #e9ecef;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="error-icon">❌</div>
        <h1>Error al Enviar Invitación</h1>
        
        <div class="message">
            No se pudo enviar la invitación de plan al cliente. Por favor, intenta nuevamente o contacta al equipo técnico.
        </div>
        
        <div class="error-details">
            {{ $error_message }}
        </div>
        
        <div class="footer">
            <p><strong>¿Qué puedes hacer?</strong></p>
            <p>Puedes intentar enviar la invitación desde el panel de administración o contactar al equipo técnico con los detalles del error.</p>
        </div>
    </div>
</body>
</html>