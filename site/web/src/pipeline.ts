// What the server just did with the room, as this page sees it: readings weighed, forecasts changed, sentences
// spoken, alert steps taken. Pages show it as a log, and "How it works" lights up its drawing with it.
import { useCallback, useEffect, useRef, useState } from 'react'
import { clockEn } from '../../core/src/index.ts'
import type { Incident, RoomView } from './api.ts'
import { t } from './lang.ts'
import { readRoom } from './live.ts'

export interface LogLine {
  key: number
  at: number
  service: string
  text: string
  tone: 'muted' | 'warn' | 'bad' | 'ok'
}
export type Flow = 'reading-sim' | 'reading-box' | 'event' | 'voice' | 'alarm' | 'phone' | 'step'

const stepText = (k: string) =>
  ({
    'room-alarm': t('room alarm, Hindi voice and fan on', 'कमरे का अलार्म, हिन्दी आवाज़ और पंखा चालू'),
    family: t("the family's phone rings", 'परिवार का फ़ोन बजता है'),
    neighbour: t('neighbour asked to knock', 'पड़ोसी से दरवाज़ा खटखटाने को कहा'),
    everyone: t('everyone told', 'सबको बताया'),
    ack: t('someone answered; the chain stops escalating', 'किसी ने जवाब दिया; कड़ी आगे नहीं बढ़ेगी'),
    close: t('air clean: incident closed', 'हवा साफ़: घटना बंद'),
  })[k]
const DRIVER: Record<string, [string, string]> = { smoke: ['smoke', 'धुआँ'], gas: ['gas', 'गैस'], air: ['stale air', 'बासी हवा'] }
const STATUS: Record<string, [string, string]> = { learning: ['learning', 'सीख रहा है'], clear: ['clear', 'साफ़'], safe: ['safe', 'सुरक्षित'], 'danger-soon': ['danger soon', 'जल्द ख़तरा'], 'danger-now': ['danger now', 'अभी ख़तरा'] }
const KIND: Record<string, [string, string]> = { bedtime: ['the bedtime warning', 'सोने से पहले की चेतावनी'], alarm: ['wake up', 'जागिए'], safe: ['safe tonight', 'आज रात सुरक्षित'], 'all-clear': ['the air is clean again', 'हवा फिर साफ़ है'] }
const two = (m: Record<string, [string, string]>, k: string) => t(...(m[k] ?? [k, k]))

export function usePipeline(room: RoomView | undefined, incidents: Incident[] | undefined, onFlow?: (flow: Flow) => void, keep = 9) {
  const [log, setLog] = useState<LogLine[]>([])
  const [seen, setSeen] = useState(0)
  const counter = useRef(0)
  const flow = useRef(onFlow)
  flow.current = onFlow
  const say = useCallback((service: string, text: string, tone: LogLine['tone'] = 'muted') => setLog((l) => [{ key: ++counter.current, at: Date.now(), service, text, tone }, ...l].slice(0, keep)), [keep])
  const timers = useRef<number[]>([])
  useEffect(() => () => timers.current.forEach(clearTimeout), [])

  const prev = useRef<{ updatedAt?: number; status?: string; msg?: string; steps?: number }>({})
  useEffect(() => {
    const s = room?.state
    if (!s) return
    const p = prev.current
    const first = p.updatedAt === undefined
    if (s.updatedAt !== p.updatedAt) {
      if (!first) setSeen((n) => n + 1)
      flow.current?.(room.kind === 'sim' ? 'reading-sim' : 'reading-box')
      say(t('Reading', 'रीडिंग'), t(`weighed: air ${Math.round(s.index)}, ${two(DRIVER, s.driver)} leading`, `तौली गई: हवा ${Math.round(s.index)}, सबसे आगे ${two(DRIVER, s.driver)}`))
    }
    // the same verdict the server acts on: the air reaching its line or the oxygen its cut-off, whichever comes first
    const n = readRoom(room)
    const status = n?.status ?? s.forecast.status
    if (!first && status !== p.status) {
      const ev = status === 'danger-soon' ? t('a bedtime warning is due once this holds', 'यह टिके तो सोने से पहले की चेतावनी') : status === 'danger-now' ? t('the room has to be woken', 'कमरे को जगाना है') : status === 'safe' || status === 'clear' ? t('nothing to wake anyone for', 'किसी को जगाने की ज़रूरत नहीं') : null
      const at = n?.at ? (n.cause === 'oxygen' ? t(`, oxygen could be at 18% from ${clockEn(n.at)}`, `, ${clockEn(n.at)} से ऑक्सीजन 18% हो सकती है`) : t(`, crossing about ${clockEn(n.at)}`, `, लगभग ${clockEn(n.at)} पर रेखा पार`)) : ''
      say(t('Forecast', 'पूर्वानुमान'), t(`now ${two(STATUS, status)}${at}`, `अब ${two(STATUS, status)}${at}`), status.startsWith('danger') ? 'warn' : 'ok')
      if (ev) {
        flow.current?.('event')
        timers.current.push(window.setTimeout(() => say(t('Story', 'कहानी'), ev, status === 'danger-soon' || status === 'danger-now' ? 'warn' : 'ok'), 500))
      }
    }
    if (!first && room.lastMessage && room.lastMessage.id !== p.msg) {
      flow.current?.('voice')
      say(t('Voice', 'आवाज़'), t(`told the room in Hindi: ${KIND[room.lastMessage.kind]?.[0] ?? room.lastMessage.kind}`, `कमरे को हिन्दी में बताया: ${KIND[room.lastMessage.kind]?.[1] ?? room.lastMessage.kind}`), 'ok')
    }
    prev.current = { updatedAt: s.updatedAt, status, msg: room.lastMessage?.id, steps: p.steps }
  }, [room, say])

  useEffect(() => {
    const inc = incidents?.[0]
    const n = inc ? inc.steps.length + (inc.status === 'closed' ? 1 : 0) : 0
    const p = prev.current
    if (p.steps !== undefined && n > p.steps && inc) {
      const last = inc.status === 'closed' && n === inc.steps.length + 1 ? 'close' : inc.steps[inc.steps.length - 1]?.step
      flow.current?.(last === 'room-alarm' ? 'alarm' : last === 'family' || last === 'neighbour' || last === 'everyone' ? 'phone' : 'step')
      say(t('Alert', 'अलर्ट'), stepText(last ?? '') ?? last ?? t('step', 'क़दम'), last === 'close' || last === 'ack' ? 'ok' : 'bad')
    }
    prev.current.steps = n
  }, [incidents, say])

  return { log, seen }
}
