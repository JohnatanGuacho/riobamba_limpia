import { Injectable, InternalServerErrorException } from '@nestjs/common';
import { IaService } from '../ia/ia.service';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class ReportesService {
  constructor(
    private readonly ia: IaService,
    private readonly db: PrismaService,
  ) {}

  async procesarYGuardar(base64: string, lat: number, lng: number) {
    try {
      // 1. Ejecutar la cadena de IA (Moondream + Qwen)
      // Ahora este servicio devuelve también 'visualRaw'
      const resIA = await this.ia.analizarResiduo(base64);

      // 2. Lógica de Prioridad Refinada
      let prioridadFinal = String(resIA.prioridad || "1");

      const tipo = resIA.tipo;
      const peligro = resIA.peligro;

      // Aplicamos reglas de negocio sobre la IA
      if (peligro === 'critico' || peligro === 'alto' || tipo === 'peligroso') {
        prioridadFinal = "5";
      } else if (tipo === 'escombros' || tipo === 'organico') {
        prioridadFinal = "4";
      }

      // 3. Enriquecimiento de la descripción para la DB
      // Consolidamos la info técnica en el string de descripción
      const descripcionEnriquecida = `
        TITULO: ${resIA.titulo} 
        DETALLE: ${resIA.analisis} 
        COLORES: ${resIA.colores} 
        RECICLABLE: ${resIA.probabilidadReciclaje.toUpperCase()} 
        MANEJO: ${resIA.instruccionManejo}
      `.replace(/\s+/g, ' ').trim();

      // 4. Guardado en la Base de Datos con Prisma
      // En el paso 4 del servicio:
      const nuevoReporte = await this.db.reporte.create({
        data: {
          tipoResiduo: tipo,
          nivelPeligro: peligro,
          descripcion: descripcionEnriquecida,
          prioridad: prioridadFinal,
          latitud: lat,
          longitud: lng,
          // Guardamos la imagen real para que el recolector la vea
          imageUrl: `data:image/png;base64,${base64}`, 
        },
      });

      // 5. Retorno Unificado para el Postman
      // Devolvemos lo que se guardó + la info técnica de la IA
      return {
        success: true,
        message: 'Reporte procesado exitosamente por la IA de Riobamba Limpia',
        data: nuevoReporte,
        ia_debug: {
          vision_cruda: resIA.visualRaw, // Lo que vio Moondream originalmente
          analisis_estructurado: resIA   // Todo el JSON de Qwen
        }
      };

    } catch (error: any) {
      console.error('--- ERROR CRÍTICO EN REPORTES SERVICE ---');
      console.error('Detalle:', error.message);
      
      throw new InternalServerErrorException(
        'Error interno al procesar modelos de IA o base de datos. Verifica consola.',
      );
    }
  }
}