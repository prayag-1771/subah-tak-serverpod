// Where the health worker's list comes from: the server, or the same rules run here in the browser on the bundled
// sample and a saved forecast, so the page always has something true to show.
import { nightOf, sampleAreas, savedNight, wardReport, type WardData } from '../../../core/src/index.ts'
import { get } from '../api.ts'

/** Tonight's list from the server. */
export const liveWard = () => get<WardData>('/ward')

/** The sample areas on the saved forecast, worked out by the same rules as the server, with the leak formula. */
export function sampleWard(): WardData {
  const now = Date.now()
  const n = nightOf(now)
  const areas = sampleAreas()
  const weather = Object.fromEntries(areas.map((a) => [a.id, savedNight(n, a.id, 'sample')]))
  return {
    night: n,
    generatedAt: now,
    air: { described: 0, rooms: areas.reduce((s, a) => s + a.rooms.length, 0) },
    areas: wardReport(areas, weather, n),
  }
}
