import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

// Ground assignments scraped from source/SZ Fixtures (M) 2026-27 - Schedule.pdf
const scheduleRows: Array<{ matches: Array<number | null> }> = [
  // Day 1 - 17.12.2026
  { matches: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13] }, // Morning
  { matches: [14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26] }, // Afternoon
  // Day 2 - 18.12.2026
  { matches: [27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39] }, // Morning
  { matches: [40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52] }, // Afternoon
  // Day 3 - 19.12.2026
  { matches: [53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, null, null] }, // Morning
  { matches: [64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, null, null] }, // Afternoon
  // Day 4 - 20.12.2026
  { matches: [75, 76, 77, 78, 79, 80, 81, 82, null, null, null, null, null] }, // Morning
  { matches: [83, 84, 85, 86, 87, 88, 89, 90, null, null, null, null, null] }, // Afternoon
  // Day 5 - 21.12.2026
  { matches: [91, 92, 93, 94, 95, 96, 97, 98, null, null, null, null, null] }, // Morning
  { matches: [99, 100, 101, 102, 103, 104, 105, 106, null, null, null, null, null] }, // Afternoon
  // Day 6 - 22.12.2026
  { matches: [107, 108, 109, 110, 111, 112, 113, 114, null, null, null, null, null] }, // Morning
  { matches: [115, 116, 117, 118, 119, 120, 121, 122, null, null, null, null, null] }, // Afternoon
  // Day 7 - 23.12.2026
  { matches: [123, 124, 125, 126, null, null, null, null, null, null, null, null, null] }, // Morning
  { matches: [127, 128, 129, 130, null, null, null, null, null, null, null, null, null] }, // Afternoon
  // Day 8 - 24.12.2026 (PQ)
  { matches: [131, 132, null, null, null, null, null, null, null, null, null, null, null] }, // Morning
  { matches: [133, 134, null, null, null, null, null, null, null, null, null, null, null] }, // Afternoon
  // Day 9 - 25.12.2026 (QF)
  { matches: [135, 136, null, null, null, null, null, null, null, null, null, null, null] }, // Morning
  { matches: [137, 138, null, null, null, null, null, null, null, null, null, null, null] }, // Afternoon
  // Day 10 - 26.12.2026 (SF)
  { matches: [139, 140, null, null, null, null, null, null, null, null, null, null, null] }, // Morning
  // Day 11 - 27.12.2026 (Finals & LSF)
  { matches: [142, 141, null, null, null, null, null, null, null, null, null, null, null] }, // Morning
];

async function main() {
  const venues = await prisma.venue.findMany({ select: { id: true, code: true } });
  const venueByCode = new Map(venues.map((v) => [v.code, v.id]));

  let updated = 0;
  for (const row of scheduleRows) {
    for (let idx = 0; idx < row.matches.length; idx++) {
      const matchNumber = row.matches[idx];
      if (!matchNumber) continue;
      const code = `G${idx + 1}`;
      const venueId = venueByCode.get(code);
      if (!venueId) {
        throw new Error(`Missing venue ${code} in database`);
      }
      const res = await prisma.match.updateMany({
        where: { matchNumber },
        data: { venueId },
      });
      updated += res.count;
    }
  }

  const total = await prisma.match.count();
  const withVenue = await prisma.match.count({ where: { venueId: { not: null } } });
  console.log({ updated, total, withVenue });
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
