<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Invitación Enviada - Alfas</title>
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
        .success-icon {
            color: #28a745;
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
        .client-info {
            background: #f8f9fa;
            border-radius: 12px;
            padding: 1.5rem;
            margin: 1.5rem 0;
            border-left: 4px solid #28a745;
        }
        .client-email {
            font-weight: 600;
            color: #3291a1;
            font-size: 1.1rem;
        }
        .recommended-by {
            color: #6c757d;
            font-size: 0.9rem;
            margin-top: 0.5rem;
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
        <div class="success-icon">✅</div>
        <h1>¡Invitación Enviada Exitosamente!</h1>
        
        <div class="message">
            Se ha enviado una invitación de plan gratuito al cliente recomendado.
        </div>
        
        <div class="client-info">
            <div class="client-email">{{ $client_email }}</div>
            <div class="recommended-by">Recomendado por: {{ $external_user_name }}</div>
            <div class="recommended-by">Módulo: {{ $alfa_module_name }}</div>
        </div>
        
        <div class="footer">
            <p><strong>¿Qué sigue ahora?</strong></p>
            <p>El cliente recibirá un email con instrucciones para crear su cuenta y activar su plan gratuito. Una vez que complete el registro, tendrá acceso inmediato a los descuentos de la plataforma.</p>
        </div>
    </div>
</body>
</html>