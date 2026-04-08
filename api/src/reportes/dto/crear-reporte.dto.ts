import { ApiProperty } from '@nestjs/swagger';

export class CrearReporteDto {
  @ApiProperty({ description: 'Imagen en formato Base64' })
  base64!: string; // El '!' elimina el error de inicialización

  @ApiProperty({ description: 'Latitud de la ubicación', example: -1.6709 })
  lat!: number;

  @ApiProperty({ description: 'Longitud de la ubicación', example: -78.6471 })
  lng!: number;
}