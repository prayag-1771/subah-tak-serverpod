import { useEffect, useRef, useState } from 'react'
import type { Forecast, Heater, Oxygen, Reading, RoomControls, RoomDescription } from '../../core/src/index.ts'

export interface RoomView {
  roomId: string
  kind: 'sim' | 'device'
  name: string
  person: string
  heater: Heater
  hasFan: boolean
  /** Someone more vulnerable sleeps here: the room's danger line is 80 instead of 100. */
  sensitive?: boolean
  knownAirChanges?: number
  size?: number
  sleepers?: number
  described?: number
  description?: RoomDescription
  learned?: { at: number; r2: number; minutes: number; source: string }
  contacts: { name: string; role: 'family' | 'neighbour' }[]
  /** Who was last called about this room, and the words they heard. */
  called?: { to: 'family' | 'neighbour' | 'everyone'; hi: string; en: string; at: number }
  state?: {
    t: number
    index: number
    driver: Forecast['driver']
    parts: { smoke: number; gas: number; air: number }
    reading: Reading
    forecast: Forecast
    /** The oxygen estimate (its night trace stays on the server). */
    oxygen?: Omit<Oxygen, 'trace'>
    /** The oxygen line last handed to the box, in exhaust units. */
    boxLine?: { on: number; off: number; sentAt: number }
    updatedAt: number
  }
  episode?: { startedAt: number; warnedAt?: number; warnedFor?: number; warnedCause?: 'air' | 'oxygen'; safeAt?: number; incidentId?: string }
  waiting?: { step: string; since: number }
  validation?: { active: boolean; runId: string; startedAt: number; forecastMadeAt?: number; forecastAt?: number; window?: [number, number] }
  lastMessage?: { id: string; kind: string; hi: string; en: string; audioUrl?: string; at: number; alarm: boolean; by?: string }
  sim?: { running: boolean; speed: number; /** The speed right now: slower while an alarm waits for an answer. */ pace?: number; night: number; nightStartedAt: number; controls: RoomControls }
}

export interface ReadingRow {
  t: number
  index: number
  driver: Forecast['driver']
  pm25: number
  pm1?: number
  pm10?: number
  gas: number
  air: number
  temp: number
  rh: number
  fan?: boolean
}

export interface Incident {
  incidentId: string
  /** What started it: the air over its line, or the oxygen estimate at the cut-off. */
  cause?: 'air' | 'oxygen'
  status: 'open' | 'acknowledged' | 'closed' | 'unresolved'
  startedAt: number
  openedAt: number
  ackBy?: string
  ackAt?: number
  closedAt?: number
  steps: { at: number; step: string; sent?: number; fan?: boolean; by?: string; waitingAt?: string }[]
}

/** The website is served by the same Serverpod server that answers it. */
const API = `${import.meta.env.VITE_API_URL ?? ''}/api`

export async function get<T>(path: string): Promise<T> {
  const r = await fetch(`${API}${path}`, { cache: 'no-store' })
  if (!r.ok) throw new Error(`${r.status}`)
  return r.json()
}

export async function post<T>(path: string, body: unknown = {}, pin?: string): Promise<T> {
  const r = await fetch(`${API}${path}`, {
    method: 'POST',
    headers: { 'content-type': 'application/json', ...(pin ? { 'x-admin-pin': pin } : {}) },
    body: JSON.stringify(body),
  })
  const data = await r.json().catch(() => ({}))
  if (!r.ok) throw new Error((data as { error?: string }).error ?? `${r.status}`)
  return data as T
}

/** The shut-room rate of each described room, from the leak formula on the server; undefined when it cannot be reached. */
export async function describeRooms(rooms: RoomDescription[]): Promise<{ ach: number[]; ms: number; model: string } | undefined> {
  try {
    return await post<{ ach: number[]; ms: number; model: string }>('/air', { rooms })
  } catch {
    return undefined
  }
}

/** Poll an endpoint; keeps the last good value through a failed request. */
export function usePoll<T>(load: () => Promise<T>, everyMs: number, key = ''): { data?: T; error?: string; refresh: () => void } {
  const [data, setData] = useState<T>()
  const [error, setError] = useState<string>()
  const loadRef = useRef(load)
  loadRef.current = load
  const [tick, setTick] = useState(0)
  useEffect(() => {
    let alive = true
    const run = () =>
      loadRef
        .current()
        .then((d) => alive && (setData(d), setError(undefined)))
        .catch((e) => alive && setError(String(e)))
    run()
    const id = setInterval(run, everyMs)
    return () => {
      alive = false
      clearInterval(id)
    }
  }, [everyMs, key, tick])
  return { data, error, refresh: () => setTick((t) => t + 1) }
}
