import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

const grounds = [
  {
    code: 'G1',
    name: 'K.S.Rangasamy College of Technology',
    address: 'KSR Kalvi Nagar, Tiruchengode, Namakkal, Tamil Nadu 637215',
    description: 'Host institution main cricket ground (Namakkal Grounds).',
    map_link: 'https://maps.app.goo.gl/3WNcJzyhVfADJd2h6',
    is_reserve: false,
    displayOrder: 1,
  },
  {
    code: 'G2',
    name: 'Erode Sengunthar Engineering College',
    address: 'Thudupathi, Perundurai, Erode, Tamil Nadu',
    description: 'Namakkal / Erode region tournament ground.',
    map_link: 'https://maps.app.goo.gl/WFGdNFYztr3oY4REA',
    is_reserve: false,
    displayOrder: 2,
  },
  {
    code: 'G3',
    name: 'Yellow Titans A',
    address: 'Namakkal District, Tamil Nadu',
    description: 'Namakkal Grounds - Pitch A.',
    map_link: 'https://maps.app.goo.gl/Rav5LSP6Cj8vsJJu6',
    is_reserve: false,
    displayOrder: 3,
  },
  {
    code: 'G4',
    name: 'Yellow Titans B',
    address: 'Namakkal District, Tamil Nadu',
    description: 'Namakkal Grounds - Pitch B.',
    map_link: 'https://maps.app.goo.gl/xwLj5tghRuBfQxZf6',
    is_reserve: false,
    displayOrder: 4,
  },
  {
    code: 'G5',
    name: 'Nachimuthu A',
    address: 'Namakkal District, Tamil Nadu',
    description: 'Namakkal Grounds - Nachimuthu Ground A.',
    map_link: 'https://maps.app.goo.gl/ukUYCTz8AT7M2MoTA',
    is_reserve: false,
    displayOrder: 5,
  },
  {
    code: 'G6',
    name: 'Nachimuthu B',
    address: 'Namakkal District, Tamil Nadu',
    description: 'Namakkal Grounds - Nachimuthu Ground B.',
    map_link: 'https://maps.app.goo.gl/EeKwt3dQ6vqEb1Xy6',
    is_reserve: false,
    displayOrder: 6,
  },
  {
    code: 'G7',
    name: 'Sri Shanmuga College Ground, Sankari',
    address: 'Sankari, Salem District, Tamil Nadu',
    description: 'Namakkal Grounds - Sri Shanmuga College Ground.',
    map_link: 'https://maps.app.goo.gl/ym3QeLErCXjctqiE6',
    is_reserve: false,
    displayOrder: 7,
  },
  {
    code: 'G8',
    name: 'Hatton Cricket Ground, Tiruchengode',
    address: 'Tiruchengode, Namakkal District, Tamil Nadu',
    description: 'Namakkal Grounds - Hatton Cricket Ground.',
    map_link: 'https://maps.app.goo.gl/DuTJ4bnrSnjiKz8K6',
    is_reserve: false,
    displayOrder: 8,
  },
  {
    code: 'G9',
    name: 'Bharath Polytechnic Ground, Manickkapalayam',
    address: 'Manickkapalayam, Namakkal District, Tamil Nadu',
    description: 'Namakkal Grounds - Bharath Polytechnic Ground.',
    map_link: 'https://maps.app.goo.gl/GnGKrMj9F2T4Ur848',
    is_reserve: false,
    displayOrder: 9,
  },
  {
    code: 'G10',
    name: 'SM School Ground, P.Velur',
    address: 'Paramathi Velur (P.Velur), Namakkal District, Tamil Nadu',
    description: 'Namakkal Grounds - SM School Ground.',
    map_link: 'https://maps.app.goo.gl/zr7y4oe2AKPQ8taT9',
    is_reserve: false,
    displayOrder: 10,
  },
  {
    code: 'G11',
    name: 'Muthayammal Memorial College Ground, Rasipuram',
    address: 'Rasipuram, Namakkal District, Tamil Nadu',
    description: 'Namakkal Grounds - Muthayammal Memorial College Ground.',
    map_link: 'https://maps.app.goo.gl/nvoezNhmm6AbXM5k7',
    is_reserve: false,
    displayOrder: 11,
  },
  {
    code: 'G12',
    name: 'Havihass Cricket Ground, Rasipuram',
    address: 'Rasipuram, Namakkal District, Tamil Nadu',
    description: 'Namakkal Grounds - Havihass Cricket Ground.',
    map_link: null,
    is_reserve: false,
    displayOrder: 12,
  },
  {
    code: 'G13',
    name: 'Veterinary College Ground, Namakkal',
    address: 'Namakkal, Tamil Nadu',
    description: 'Namakkal Grounds - Veterinary College Ground.',
    map_link: null,
    is_reserve: false,
    displayOrder: 13,
  },
];

async function main() {
  for (const g of grounds) {
    await prisma.venue.upsert({
      where: { code: g.code },
      update: {
        name: g.name,
        address: g.address,
        description: g.description,
        map_link: g.map_link,
        is_reserve: g.is_reserve,
        displayOrder: g.displayOrder,
      },
      create: {
        code: g.code,
        name: g.name,
        address: g.address,
        description: g.description,
        map_link: g.map_link,
        facilities: ['Turf/Matting Pitch', 'Drinking Water', 'Pavilion'],
        rules: ['Report 30 minutes before match time', 'Standard AUSB/BCCI rules apply'],
        is_reserve: g.is_reserve,
        displayOrder: g.displayOrder,
      },
    });
  }
  const count = await prisma.venue.count();
  console.log(`Seeded venues successfully. Total venues in DB: ${count}`);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
