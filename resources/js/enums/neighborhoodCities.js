// Cities that have real (non-generic) neighborhoods seeded.
// A destination in one of these cities REQUIRES picking a neighborhood (barrio),
// because revenue distribution with 'zone' scope maps that neighborhood to its alfa_zone.
// Keep this in sync with the backend list in BusinessController::getBusinessLocations().
// Add new city IDs here when expanding neighborhood support to more cities.
export const NEIGHBORHOOD_CITIES = [
  2755,  // C.A.B.A
  21415, // Córdoba Capital
  12452, // Santa Fe Capital
  16549, // Rosario
  16501, // Mar del Plata
];

export const cityRequiresNeighborhood = (cityId) => NEIGHBORHOOD_CITIES.includes(cityId);
