import { Module } from '@nestjs/common';
import { ReportesService } from './reportes.service';
import { ReportesController } from './reportes.controller';
import { IaModule } from '../ia/ia.module'; 
import { PrismaService } from '../prisma/prisma.service'; // <--- Importa el SERVICE directamente

@Module({
  imports: [IaModule], 
  controllers: [ReportesController],
  providers: [ReportesService, PrismaService], // <--- Agrega PrismaService aquí
})
export class ReportesModule {}