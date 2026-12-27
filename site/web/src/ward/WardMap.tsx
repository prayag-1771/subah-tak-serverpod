// The areas and their rooms by position: each room is a dot coloured by tonight's risk, ringed blue when its box is
// online. Drawn here in SVG, so it needs no map service and works offline.
import clsx from 'clsx'
import { clockEn, type AreaReport, type RiskLevel, type RoomRisk } from '../../../core/src/index.ts'
import { isHi, t } from '../lang.ts'

/** Risk colours: the site's status tokens. The level is always written beside the dot too (legend, list, hover). */
export const LEVEL_COLOR: Record<RiskLevel, string> = { now: '#ff4b3a', likely: '#ff4b3a', possible: '#ffb169', ok: '#8fd6a3', off: '#6d665d' }
const LEVEL_SIZE: Record<RiskLevel, number> = { now: 7, likely: 6, possible: 5, ok: 4, off: 3.5 }

export const levelText = (l: RiskLevel) =>
  ({
    now: t('Danger now', 'अभी ख़तरा'),
    likely: t('Likely tonight', 'आज रात संभावित'),
    possible: t('If turned up high', 'तेज़ आँच पर संभव'),
    ok: t('Should stay safe', 'सुरक्षित रहना चाहिए'),
    off: t('No heater tonight', 'आज हीटर नहीं'),
  })[l]

export const roomName = (r: RoomRisk) => t(`House ${r.room.house}, lane ${r.room.lane}`, `मकान ${r.room.house}, गली ${r.room.lane}`)

/** One line on when the room could reach its line, or how low it stays. */
export function whenText(r: RoomRisk): string {
  const line = r.line === 18 ? '18%' : `${r.line}%`
  if (r.level === 'now') return t('Its box sees danger now: the alarm chain is running', 'इसका बॉक्स अभी ख़तरा देख रहा है: अलार्म की कड़ी चल रही है')
  if (r.level === 'off') return t('No heater lit tonight', 'आज रात हीटर नहीं जलेगा')
  if (r.level === 'likely') return t(`Oxygen could reach ${line} from ${clockEn(r.dangerAt!)}, likely by ${clockEn(r.likelyAt!)}`, `ऑक्सीजन ${clockEn(r.dangerAt!)} से ${line} तक गिर सकती है, ${clockEn(r.likelyAt!)} तक संभावित`)
  if (r.level === 'possible') return t(`On high, oxygen could reach ${line} from ${clockEn(r.dangerAt!)}`, `तेज़ आँच पर ऑक्सीजन ${clockEn(r.dangerAt!)} से ${line} तक गिर सकती है`)
  return t(`Lowest about ${r.lowest.toFixed(1)}% by 6 AM, even on high`, `तेज़ आँच पर भी सुबह 6 बजे तक लगभग ${r.lowest.toFixed(1)}% से नीचे नहीं`)
}

interface Props {
  areas: AreaReport[]
  selected?: string
  room?: string
  onArea: (id: string) => void
  onRoom: (id: string) => void
}

/** the chosen area large, every area small beside it. */
export function WardMap(p: Props) {
  const a = p.areas.find((x) => x.area.id === p.selected) ?? p.areas[0]
  if (!a) return null
  const W = 600
  const H = 380
  const lngs = a.rooms.map((r) => r.room.lng)
  const lats = a.rooms.map((r) => r.room.lat)
  const [x0, x1, y0, y1] = [Math.min(...lngs), Math.max(...lngs), Math.min(...lats), Math.max(...lats)]
  // keep north up and the scale the same both ways (a degree of longitude is shorter than one of latitude)
  const k = Math.cos((a.area.lat * Math.PI) / 180)
  const span = Math.max((x1 - x0) * k, y1 - y0, 0.004)
  const s = Math.min(W - 80, H - 60) / span
  const cx = (lng: number) => W / 2 + (lng - (x0 + x1) / 2) * k * s
  const cy = (lat: number) => H / 2 - (lat - (y0 + y1) / 2) * s
  const all = { x0: 73, x1: 87, y0: 24.5, y1: 32.5 }
  const ix = (lng: number) => 8 + ((lng - all.x0) / (all.x1 - all.x0)) * 124
  const iy = (lat: number) => 8 + ((all.y1 - lat) / (all.y1 - all.y0)) * 74
  return (
    <div className="relative h-full min-h-[340px] overflow-hidden rounded-xl bg-surface-2">
      <svg viewBox={`0 0 ${W} ${H}`} className="h-full w-full" role="img" aria-label={t(`Positions of the sample rooms in ${a.area.city}`, `${a.area.cityHi} के नमूना कमरों की जगहें`)}>
        {[1, 2, 3].map((i) => (
          <circle key={i} cx={W / 2} cy={H / 2} r={i * 60} fill="none" stroke="var(--border)" strokeDasharray="2 5" />
        ))}
        {a.rooms.map((r) => {
          const x = cx(r.room.lng)
          const y = cy(r.room.lat)
          const size = LEVEL_SIZE[r.level] * 1.5
          return (
            <g key={r.room.id} className="cursor-pointer" onClick={() => p.onRoom(r.room.id)}>
              <title>{`${roomName(r)} · ${levelText(r.level)}. ${whenText(r)}`}</title>
              <circle cx={x} cy={y} r={14} fill="transparent" />
              {r.boxOnline && <circle cx={x} cy={y} r={size + 4} fill="none" stroke="var(--ok)" strokeWidth="2" />}
              {p.room === r.room.id && <circle cx={x} cy={y} r={size + 8} fill="none" stroke="var(--text)" strokeWidth="2" />}
              <circle cx={x} cy={y} r={size} fill={LEVEL_COLOR[r.level]} stroke="var(--surface-2)" strokeWidth="2" />
              <text x={x + size + 5} y={y + 4} fontSize="11" fill="var(--muted)" fontFamily="JetBrains Mono, monospace">
                {r.room.house}
              </text>
            </g>
          )
        })}
      </svg>
      <svg viewBox="0 0 140 90" className="absolute top-2.5 right-2.5 w-[140px] rounded-lg border border-line bg-surface/90" aria-hidden>
        {p.areas.map((x) => (
          <g key={x.area.id} className="cursor-pointer" onClick={() => p.onArea(x.area.id)}>
            <circle cx={ix(x.area.lng)} cy={iy(x.area.lat)} r={x.area.id === a.area.id ? 5 : 3.5} fill={x.counts.likely ? LEVEL_COLOR.likely : LEVEL_COLOR.ok} stroke={x.area.id === a.area.id ? 'var(--text)' : 'none'} strokeWidth="1.5" />
            <text x={ix(x.area.lng) + 6} y={iy(x.area.lat) + 3} fontSize="8" fill="var(--muted)">
              {isHi() ? x.area.cityHi : x.area.city}
            </text>
          </g>
        ))}
      </svg>
      <p className={clsx('absolute bottom-2.5 left-3 max-w-[70%] text-[0.75rem] leading-snug text-faint')}>
        {t('North is up. Touch a dot for its room.', 'ऊपर उत्तर है। कमरा देखने के लिए बिंदु छुइए।')}
      </p>
    </div>
  )
}
