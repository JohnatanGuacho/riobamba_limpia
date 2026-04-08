import { 
  Controller, 
  Post, 
  Get,             // <--- SOLUCIÓN ERROR 1: Importa Get
  Body, 
  BadRequestException, 
  HttpCode, 
  HttpStatus 
} from '@nestjs/common';
import { ReportesService } from './reportes.service';
import { PrismaService } from '../prisma/prisma.service'; // <--- Importa tu servicio de Prisma
import { CrearReporteDto } from './dto/crear-reporte.dto';
import { ApiTags, ApiOperation } from '@nestjs/swagger';

@ApiTags('reportes')
@Controller('reportes')
export class ReportesController {
  
  // SOLUCIÓN ERROR 2: Inyecta PrismaService como 'db' en el constructor
  constructor(
    private readonly reportesService: ReportesService,
    private readonly db: PrismaService 
  ) {}

  @Get() // <--- Ahora 'Get' funcionará
  @ApiOperation({ summary: 'Obtener todos los reportes' })
  async listarTodos() {
    // Ahora 'this.db' funcionará sin errores
    return await this.db.reporte.findMany({
      orderBy: { createdAt: 'desc' }
    });
  }

  @Post('subir')
  @HttpCode(HttpStatus.CREATED)
  async crearReporte(@Body() dto: CrearReporteDto) {
    try {
      return await this.reportesService.procesarYGuardar(
        dto.base64,
        Number(dto.lat),
        Number(dto.lng)
      );
    } catch (error: any) {
      throw new BadRequestException('Error al procesar el reporte.');
    }
  }
}