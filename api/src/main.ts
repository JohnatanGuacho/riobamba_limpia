import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import * as express from 'express';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  // 1. Habilitar CORS para que tu Dashboard HTML funcione
  app.enableCors();

  // 2. Aumentar el límite de tamaño para recibir imágenes Base64 grandes
  app.use(express.json({ limit: '50mb' }));
  app.use(express.urlencoded({ limit: '50mb', extended: true }));

  // 3. Configuración de Swagger
  const config = new DocumentBuilder()
    .setTitle('Riobamba Limpia - API de Gestión de Residuos')
    .setDescription('API con Inteligencia Artificial (Moondream + Qwen) para clasificar basura en tiempo real.')
    .setVersion('1.0')
    .addTag('reportes')
    .addTag('ia')
    .build();

  const document = SwaggerModule.createDocument(app, config);
  
  // La documentación estará disponible en: http://localhost:3000/docs
  SwaggerModule.setup('docs', app, document);

  await app.listen(3000);
  console.log(`🚀 Backend corriendo en: http://localhost:3000`);
  console.log(`📖 Documentación Swagger: http://localhost:3000/docs`);
}
bootstrap();