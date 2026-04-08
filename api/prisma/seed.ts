import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  console.log('--- Iniciando Seed en Riobamba ---');

  // Limpiar datos previos para no duplicar
  await prisma.reporte.deleteMany({});

  const reportes = [
    {
      tipoResiduo: 'Plástico y Botellas',
      nivelPeligro: 'Bajo',
      descripcion: 'Acumulación de botellas PET cerca de la entrada principal de la universidad.',
      prioridad: '2',
      imageUrl: 'https://images.unsplash.com/photo-1595273670150-bd0c3c392e46?q=80&w=500',
      latitud: -1.6568, // Cerca de la ESPOCH
      longitud: -78.6761,
    },
    {
      tipoResiduo: 'Orgánico / Desechos de Comida',
      nivelPeligro: 'Medio',
      descripcion: 'Restos de comida orgánica esparcidos, generando mal olor.',
      prioridad: '3',
      imageUrl: 'https://images.unsplash.com/photo-1532996122724-e3c354a0b15b?q=80&w=500',
      latitud: -1.6715, // Parque Infantil
      longitud: -78.6480,
    },
    {
      tipoResiduo: 'Electrónico (E-waste)',
      nivelPeligro: 'Alto',
      descripcion: 'Baterías y componentes de PC abandonados en la acera.',
      prioridad: '5',
      imageUrl: 'https://images.unsplash.com/photo-1605600611284-195205751967?q=80&w=500',
      latitud: -1.6640, // Sector Multiplaza
      longitud: -78.6535,
    },
    {
      tipoResiduo: 'Escombros / Construcción',
      nivelPeligro: 'Bajo',
      descripcion: 'Restos de ladrillo y cemento bloqueando parte del paso peatonal.',
      prioridad: '1',
      imageUrl: 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?q=80&w=500',
      latitud: -1.6820, // Sector Terminal Terrestre
      longitud: -78.6590,
    },
    {
      tipoResiduo: 'Químicos / Aceites',
      nivelPeligro: 'Crítico',
      descripcion: 'Derrame de aceite de motor cerca de un sumidero de agua.',
      prioridad: '5',
      imageUrl: 'https://images.unsplash.com/photo-1621451537084-482c73073a0f?q=80&w=500',
      latitud: -1.6750, // Sector La Condamine
      longitud: -78.6430,
    }
  ];

  for (const data of reportes) {
    const reporte = await prisma.reporte.create({ data });
    console.log(`Reporte creado: ${reporte.tipoResiduo} en [${reporte.latitud}, ${reporte.longitud}]`);
  }

  console.log('--- Seed finalizado con éxito ---');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });