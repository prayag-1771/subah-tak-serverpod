// Health workers: the evening before a cold night, which areas are coldest, which registered rooms could reach a
// dangerous oxygen level before morning and from when, and who to visit or call. The list comes from the
// server; until it answers, the same rules run here on the bundled sample, so the page never goes blank.
import clsx from 'clsx'
import { Box, MapPin, Phone, Printer, RefreshCw, Share2, Snowflake } from 'lucide-react'
import { useEffect, useMemo, useState } from 'react'
import { toast } from 'sonner'
import { BEDTIME_HOUR, COLD, HEATER_BELOW_C, HEATED_ROOM_C, clockEn, type AreaReport, type ColdLevel, type RoomRisk, type WardData } from '../../../core/src/index.ts'
import { Foot, PageHead, Panel, Tag } from '../kit.tsx'
import { isHi, t } from '../lang.ts'
import { Header } from '../TopBar.tsx'
import { liveWard, sampleWard } from '../ward/data.ts'
import { LEVEL_COLOR, WardMap, levelText, roomName, whenText } from '../ward/WardMap.tsx'

const cityOf = (a: AreaReport) => (isHi() ? a.area.cityHi : a.area.city)
const deg = (c: number) => `${c.toFixed(1)} °C`

const COLD_TEXT: Record<ColdLevel, () => string> = {
  severe: () => t('Severe cold-wave level', 'भीषण शीत लहर का स्तर'),
  wave: () => t('Cold-wave level', 'शीत लहर का स्तर'),
  cold: () => t(`Cold night, ${COLD.night} °C or under`, `ठंडी रात, ${COLD.night} °C या कम`),
  mild: () => t(`Above ${COLD.night} °C`, `${COLD.night} °C से ऊपर`),
}

const AIR_TEXT: Record<RoomRisk['air'], () => string> = {
  box: () => t('air measured by its box', 'हवा बॉक्स ने मापी'),
  described: () => t('air from how it is built', 'हवा, बनावट के हिसाब से'),
  formula: () => t('air from the leak formula', 'हवा रिसाव के फ़ॉर्मूले से'),
  assumed: () => t('not described: taken as a tight room', 'विवरण नहीं: बंद कमरा माना'),
}

function about(r: RoomRisk) {
  const heater = r.room.heater === 'angithi' ? t('Angithi', 'अंगीठी') : r.room.heater === 'gas-heater' ? t('Gas heater', 'गैस हीटर') : t('No heater', 'हीटर नहीं')
  const size = r.room.size > 1.8 ? t('large room', 'बड़ा कमरा') : r.room.size > 1.2 ? t('medium room', 'मंझला कमरा') : t('small room', 'छोटा कमरा')
  return [heater, size, t(`${r.room.sleepers} sleep here`, `${r.room.sleepers} लोग सोते हैं`), r.room.sensitive ? t('baby or elder', 'बच्चा या बुज़ुर्ग') : ''].filter(Boolean).join(' · ')
}

function weatherText(a?: AreaReport) {
  const w = a?.weather
  if (!w) return ''
  if (w.source === 'open-meteo') return t(`Open-Meteo forecast, fetched ${clockEn(w.fetchedAt!)}`, `Open-Meteo का पूर्वानुमान, ${clockEn(w.fetchedAt!)} पर लिया`)
  if (w.source === 'cached') return t(`Open-Meteo forecast, fetched ${clockEn(w.fetchedAt!)} and kept for the evening`, `Open-Meteo का पूर्वानुमान, ${clockEn(w.fetchedAt!)} पर लिया और शाम भर रखा`)
  if (w.source === 'fallback') return t('Open-Meteo could not be reached: the forecast saved for 20 Dec 2026 stands in', 'Open-Meteo से जुड़ नहीं पाए: 20 दिसंबर 2026 का सहेजा पूर्वानुमान लगाया है')
  return t('Sample: the Open-Meteo forecast saved for the night of 20 Dec 2026', 'नमूना: 20 दिसंबर 2026 की रात का सहेजा हुआ Open-Meteo पूर्वानुमान')
}

const nightDate = (d: WardData) => new Date(d.night.bedtime).toLocaleDateString(isHi() ? 'hi-IN' : 'en-IN', { timeZone: 'Asia/Kolkata', day: 'numeric', month: 'short' })

/** The worker's list as plain text, to share on a phone. */
function listText(d: WardData, areas: AreaReport[]) {
  const lines = [t(`Subah Tak · cold-night list · night of ${nightDate(d)} (SAMPLE DATA)`, `सुबह तक · सर्द रात की सूची · ${nightDate(d)} की रात (नमूना डेटा)`)]
  for (const a of areas) {
    lines.push('', `${cityOf(a)}: ${t(`lowest ${deg(a.min!.temp)}`, `न्यूनतम ${deg(a.min!.temp)}`)}`)
    const visits = a.rooms.filter((r) => r.visit)
    const calls = a.rooms.filter((r) => r.call)
    if (visits.length) lines.push(t('Visit:', 'जाइए:'), ...visits.map((r, i) => `${i + 1}. ${roomName(r)}: ${whenText(r)}`))
    if (calls.length) lines.push(t('Bedtime call:', 'सोने से पहले कॉल:'), ...calls.map((r) => `- ${roomName(r)}`))
    if (!visits.length && !calls.length) lines.push(t('Nobody to visit or call.', 'किसी के पास जाना या कॉल नहीं।'))
  }
  lines.push(
    '',
    t(
      'Keep a window open a little all night, or put the heater out before sleeping. Headache, dizziness or sleepiness: everyone into fresh air, call 112 or 108.',
      'रात भर खिड़की थोड़ी खुली रखें, या सोने से पहले हीटर बुझा दें। सिरदर्द, चक्कर या बहुत नींद: सबको ताज़ी हवा में ले जाएँ, 112 या 108 पर फ़ोन करें।',
    ),
  )
  return lines.join('\n')
}

export function WardPage() {
  const [sample] = useState<WardData>(sampleWard)
  const [live, setLive] = useState<WardData>()
  const [liveError, setLiveError] = useState<string>()
  const [busy, setBusy] = useState(false)
  const [tick, setTick] = useState(0)
  const [selected, setSelected] = useState<string | undefined>(() => new URLSearchParams(window.location.search).get('area') ?? undefined)
  const [room, setRoom] = useState<string>()
  const [every, setEvery] = useState(false)

  // the server's list, refreshed every minute (the demo room's box moves); the sample stands in until it answers
  useEffect(() => {
    let alive = true
    const load = () => {
      setBusy(true)
      liveWard()
        .then((d) => alive && (setLive(d), setLiveError(undefined)))
        .catch((e: Error) => alive && setLiveError(e.message))
        .finally(() => alive && setBusy(false))
    }
    load()
    const id = setInterval(load, 60_000)
    return () => {
      alive = false
      clearInterval(id)
    }
  }, [tick])

  const data = live ?? sample
  const isLive = Boolean(live)
  const areas = data?.areas ?? []
  const area = areas.find((a) => a.area.id === selected) ?? areas[0]
  const pick = (id: string) => {
    setSelected(id)
    setRoom(undefined)
    const q = new URLSearchParams(window.location.search)
    q.set('area', id)
    window.history.replaceState(null, '', `/ward?${q}`)
  }
  const pickRoom = (id: string) => {
    const a = areas.find((x) => x.rooms.some((r) => r.room.id === id))
    if (a && a.area.id !== area?.area.id) pick(a.area.id)
    setRoom(id)
    requestAnimationFrame(() => document.getElementById(`room-${id}`)?.scrollIntoView({ block: 'nearest', behavior: 'smooth' }))
  }
  const printed = every ? areas : area ? [area] : []
  const totals = useMemo(
    () => areas.reduce((s, a) => ({ likely: s.likely + a.counts.likely, visits: s.visits + a.counts.visits, calls: s.calls + a.counts.calls, rooms: s.rooms + a.counts.rooms }), { likely: 0, visits: 0, calls: 0, rooms: 0 }),
    [areas],
  )

  const share = async () => {
    if (!data) return
    const text = listText(data, printed)
    try {
      if (navigator.share) await navigator.share({ title: 'Subah Tak', text })
      else {
        await navigator.clipboard.writeText(text)
        toast.success(t('The list is copied: paste it in a message', 'सूची कॉपी हो गई: किसी संदेश में चिपकाइए'))
      }
    } catch {
      /* the share sheet was closed */
    }
  }

  return (
    <div className="min-h-dvh">
      <Header />
      <div className="no-print">
        <PageHead
          crumb={t('Health workers · the evening before', 'स्वास्थ्य कर्मी · रात से पहले की शाम')}
          title={t('Tonight’s cold-night list', 'आज की सर्द रात की सूची')}
          hi="आज की सर्द रात की सूची"
          right={<Access live={isLive} busy={busy} error={liveError} data={data} onRefresh={() => setTick((n) => n + 1)} />}
        >
          {t(
            'For an ASHA worker or a ward officer, the evening before: which areas face the coldest night, which registered rooms could reach a dangerous oxygen level before morning and from when, and who to visit or call before the heaters go on.',
            'आशा कार्यकर्ता या वार्ड अधिकारी के लिए, रात से पहले की शाम: किन इलाक़ों में सबसे ठंडी रात है, कौन से दर्ज कमरों में सुबह से पहले ऑक्सीजन ख़तरनाक हद तक गिर सकती है और कब से, और हीटर जलने से पहले किसके पास जाना है या किसे फ़ोन करना है।',
          )}
        </PageHead>
      </div>

      <main className="wrap grid gap-4 pb-4">
        <p className="no-print flex flex-wrap items-center gap-x-3 gap-y-1.5 rounded-xl border border-warn/40 bg-warn/5 px-4 py-2.5 text-[0.9375rem] text-muted">
          <Tag tone="ember">{t('Sample data', 'नमूना डेटा')}</Tag>
          <span>
            {t(
              'The five cities are real, for the weather only. Every house, family, phone and box here is made up from a seed. No real household is stored.',
              'पाँचों शहर असली हैं, सिर्फ़ मौसम के लिए। यहाँ हर मकान, परिवार, फ़ोन और बॉक्स एक बीज से गढ़ा गया है। कोई असली परिवार दर्ज नहीं है।',
            )}
          </span>
        </p>

        {/* coldest first */}
        <section className="no-print -mx-5 flex snap-x gap-3 overflow-x-auto px-5 pb-1 lg:mx-0 lg:grid lg:grid-cols-5 lg:overflow-visible lg:px-0" aria-label={t('Areas, coldest first', 'इलाक़े, सबसे ठंडा पहले')}>
          {areas.map((a, i) => (
            <button
              key={a.area.id}
              type="button"
              onClick={() => pick(a.area.id)}
              aria-pressed={a.area.id === area?.area.id}
              className={clsx('panel w-[250px] shrink-0 snap-start p-4 text-left transition-colors lg:w-auto', a.area.id === area?.area.id ? 'border-ember/70 bg-surface-2' : 'hover:border-line-strong')}
            >
              <p className="flex items-baseline justify-between gap-2">
                <span className="truncate text-[1.0625rem] font-bold">
                  <span className="mono mr-1.5 text-faint">{i + 1}</span>
                  {cityOf(a)}
                </span>
                <span className="mono text-faint">{t('sample area', 'नमूना इलाक़ा')}</span>
              </p>
              <p className="mt-2 flex items-baseline gap-2">
                <Snowflake size={16} className="shrink-0 self-center text-ok" aria-hidden />
                <span className="tnum text-[1.75rem] leading-none font-extrabold">{a.min ? deg(a.min.temp) : '—'}</span>
                {a.min && <span className="text-[0.8125rem] text-faint">{t(`at ${clockEn(a.min.t)}`, `${clockEn(a.min.t)} पर`)}</span>}
              </p>
              <p className={clsx('mt-1 text-[0.8125rem]', a.cold === 'mild' ? 'text-faint' : 'text-ok')}>{COLD_TEXT[a.cold]()}</p>
              <p className="mt-3 text-[0.9375rem] leading-snug">
                <span className={clsx('tnum font-bold', a.counts.likely ? 'text-bad' : 'text-good')}>{a.counts.likely}</span>
                <span className="text-muted">{t(` of ${a.counts.rooms} rooms likely to reach danger`, ` / ${a.counts.rooms} कमरों में ख़तरा संभावित`)}</span>
              </p>
              <p className="text-[0.875rem] text-muted">{a.counts.firstAt ? t(`the first from ${clockEn(a.counts.firstAt)}`, `पहला ${clockEn(a.counts.firstAt)} से`) : t('none before morning', 'सुबह तक कोई नहीं')}</p>
              <p className="mt-3 flex flex-wrap gap-1.5">
                <Tag tone="danger" title={t('Rooms to visit', 'जिन कमरों में जाना है')}>
                  <MapPin size={12} /> {a.counts.visits}
                </Tag>
                <Tag tone="tg" title={t('Families who get the bedtime call', 'जिन परिवारों को सोने से पहले कॉल जाएगी')}>
                  <Phone size={12} /> {a.counts.calls}
                </Tag>
                <Tag tone="ok" title={t('Boxes online, of all boxes', 'ऑनलाइन बॉक्स, कुल बॉक्स में से')}>
                  <Box size={12} /> {a.counts.boxesOnline}/{a.counts.boxes}
                </Tag>
              </p>
            </button>
          ))}
          {!areas.length &&
            Array.from({ length: 5 }, (_, i) => (
              <div key={i} className="panel grid h-[214px] w-[250px] shrink-0 place-items-center text-[0.875rem] text-faint lg:w-auto">
                {t('Working out tonight…', 'आज रात की गिनती…')}
              </div>
            ))}
        </section>

        {area && (
          <section className="no-print grid gap-4 lg:grid-cols-[minmax(0,1.1fr)_minmax(0,1fr)]">
            <Panel
              label={t(`Map · ${cityOf(area)}`, `नक्शा · ${cityOf(area)}`)}
              right={
                <span className="flex flex-wrap items-center gap-x-3 gap-y-1 text-[0.8125rem] text-muted">
                  {(['likely', 'possible', 'ok'] as const).map((l) => (
                    <span key={l} className="inline-flex items-center gap-1.5">
                      <span className="h-2.5 w-2.5 rounded-full" style={{ background: LEVEL_COLOR[l] }} />
                      {levelText(l)}
                    </span>
                  ))}
                  <span className="inline-flex items-center gap-1.5">
                    <span className="h-3 w-3 rounded-full border-2 border-ok" />
                    {t('box online', 'बॉक्स ऑनलाइन')}
                  </span>
                </span>
              }
              className="flex flex-col"
            >
              <div className="h-[360px] lg:h-[480px]">
                <WardMap areas={areas} selected={area.area.id} room={room} onArea={pick} onRoom={pickRoom} />
              </div>
              <p className="mt-3 text-[0.8125rem] leading-snug text-faint">
                {t('Room positions are sample points near the city centre, not addresses.', 'कमरों की जगहें शहर के बीच के पास नमूना बिंदु हैं, पते नहीं।')}
              </p>
            </Panel>

            <Panel
              label={t(`${cityOf(area)}: rooms by risk tonight`, `${cityOf(area)}: आज रात ख़तरे के क्रम में कमरे`)}
              right={<Tag tone={area.counts.likely ? 'danger' : 'good'}>{t(`${area.counts.likely} likely · ${area.counts.possible} if high`, `${area.counts.likely} संभावित · ${area.counts.possible} तेज़ आँच पर`)}</Tag>}
              className="flex min-h-0 flex-col"
            >
              <p className="mb-3 text-[0.875rem] text-muted">
                {area.litAt
                  ? t(`Heaters taken as lit from ${clockEn(area.litAt)} to 6 AM, window and door shut. ${weatherText(area)}.`, `हीटर ${clockEn(area.litAt)} से सुबह 6 बजे तक जले माने गए, खिड़की-दरवाज़ा बंद। ${weatherText(area)}।`)
                  : t(`Warmer than ${HEATER_BELOW_C} °C all night: heaters taken as off. ${weatherText(area)}.`, `रात भर ${HEATER_BELOW_C} °C से गरम: हीटर बंद माने गए। ${weatherText(area)}।`)}
              </p>
              <ol className="-mr-2 grid max-h-[480px] content-start gap-2 overflow-y-auto pr-2" aria-label={t('Rooms, most urgent first', 'कमरे, सबसे ज़रूरी पहले')}>
                {area.rooms.map((r) => (
                  <li key={r.room.id} id={`room-${r.room.id}`}>
                    <button
                      type="button"
                      onClick={() => setRoom(r.room.id)}
                      className={clsx('tile grid w-full grid-cols-[auto_minmax(0,1fr)] gap-x-3 px-3.5 py-2.5 text-left transition-colors', room === r.room.id ? 'ring-2 ring-ink/70' : 'hover:bg-surface-3')}
                    >
                      <span className={clsx('mt-1.5 h-3 w-3 rounded-full', r.level === 'now' && 'pulse-soft')} style={{ background: LEVEL_COLOR[r.level] }} aria-hidden />
                      <span className="min-w-0">
                        <span className="flex flex-wrap items-baseline justify-between gap-x-2">
                          <span className="font-semibold">
                            {roomName(r)}
                            {r.room.tonight?.from === 'demo' && <span className="text-ok">{t(' · the live demo room', ' · लाइव डेमो कमरा')}</span>}
                          </span>
                          <span className={clsx('mono', r.level === 'now' || r.level === 'likely' ? 'text-bad' : r.level === 'possible' ? 'text-warn' : 'text-faint')}>{levelText(r.level)}</span>
                        </span>
                        <span className="block text-[0.8125rem] text-faint">{about(r)}</span>
                        <span className={clsx('mt-0.5 block text-[0.9375rem] leading-snug', r.level === 'likely' || r.level === 'now' ? 'text-ink' : 'text-muted')}>{whenText(r)}</span>
                        <span className="mt-1.5 flex flex-wrap items-center gap-1.5">
                          {r.visit && (
                            <Tag tone="danger">
                              <MapPin size={12} /> {t('Visit', 'जाइए')}
                            </Tag>
                          )}
                          {r.call && (
                            <Tag tone="tg">
                              <Phone size={12} /> {t('Bedtime call', 'सोने से पहले कॉल')}
                            </Tag>
                          )}
                          {r.boxOnline && (
                            <Tag tone="ok">
                              <Box size={12} /> {t('Box online', 'बॉक्स ऑनलाइन')}
                            </Tag>
                          )}
                          {r.room.box && !r.boxOnline && <Tag>{t('Box offline', 'बॉक्स ऑफ़लाइन')}</Tag>}
                          {!r.room.phone && <Tag>{t('No phone', 'फ़ोन नहीं')}</Tag>}
                          <span className="text-[0.75rem] text-faint">
                            {AIR_TEXT[r.air]()} · {t(`${r.ach.toFixed(2)} changes an hour`, `${r.ach.toFixed(2)} बार प्रति घंटा`)}
                          </span>
                        </span>
                      </span>
                    </button>
                  </li>
                ))}
              </ol>
            </Panel>
          </section>
        )}

        {data && area && (
          <section className="panel p-5 print:border-0 print:p-0" aria-label={t('The evening list', 'शाम की सूची')}>
            <header className="flex flex-wrap items-start justify-between gap-3">
              <div>
                <p className="mono text-faint">{t('The evening list', 'शाम की सूची')}</p>
                <h2 className="mt-1 text-[1.375rem] font-bold">
                  {every ? t(`Every area · night of ${nightDate(data)}`, `सभी इलाक़े · ${nightDate(data)} की रात`) : t(`${cityOf(area)} · night of ${nightDate(data)}`, `${cityOf(area)} · ${nightDate(data)} की रात`)}
                </h2>
                <p className="text-[0.875rem] text-muted">
                  {t('Sample data, made up from a seed', 'नमूना डेटा, बीज से गढ़ा')} ·{' '}
                  {isLive ? t(`worked out by the server at ${clockEn(data.generatedAt)}`, `सर्वर ने ${clockEn(data.generatedAt)} पर निकाला`) : t('sample view, worked out in this browser', 'नमूना दृश्य, इसी ब्राउज़र में गिना')}
                </p>
              </div>
              <div className="no-print flex flex-wrap gap-2">
                <button type="button" onClick={() => setEvery(!every)} aria-pressed={every} className="btn btn-line">
                  {every ? t('Only this area', 'सिर्फ़ यह इलाक़ा') : t('Every area', 'सभी इलाक़े')}
                </button>
                <button type="button" onClick={() => window.print()} className="btn btn-line">
                  <Printer size={16} /> {t('Print', 'प्रिंट')}
                </button>
                <button type="button" onClick={share} className="btn btn-main">
                  <Share2 size={16} /> {t('Share', 'भेजिए')}
                </button>
              </div>
            </header>
            <div className="mt-4 grid gap-5">
              {printed.map((a) => (
                <EveningList key={a.area.id} a={a} titled={every} />
              ))}
            </div>
            <div className="mt-5 rounded-xl border border-line p-4 text-[0.9375rem] leading-relaxed">
              <p className="font-semibold">{t('What to tell each family', 'हर परिवार से क्या कहना है')}</p>
              <ul className="mt-1.5 list-disc space-y-1 pl-5 text-muted">
                <li>{t('Keep a window open a hand’s width all night, or put the heater out and take it outside before sleeping.', 'रात भर खिड़की एक हथेली भर खुली रखें, या सोने से पहले हीटर बुझाकर कमरे से बाहर रख दें।')}</li>
                <li>{t('Never sleep with an angithi in a shut room, least of all with a baby or an elder.', 'बंद कमरे में अंगीठी जलाकर कभी न सोएँ, ख़ासकर बच्चे या बुज़ुर्ग के साथ।')}</li>
                <li>
                  {t(
                    'Headache, dizziness, sickness or heavy sleepiness: open the door and windows, get everyone into fresh air, call 112 or 108 for an ambulance.',
                    'सिरदर्द, चक्कर, उल्टी या बहुत भारी नींद: दरवाज़ा-खिड़की खोलें, सबको ताज़ी हवा में ले जाएँ, एम्बुलेंस के लिए 112 या 108 पर फ़ोन करें।',
                  )}
                </li>
              </ul>
            </div>
          </section>
        )}

        <section className="no-print grid gap-4 lg:grid-cols-[minmax(0,1.4fr)_minmax(0,1fr)]">
          <Panel label={t('How the list is worked out: plain rules', 'सूची कैसे बनती है: सीधे नियम')}>
            <ul className="grid gap-2.5 text-[0.9375rem] leading-relaxed text-muted">
              <li>
                <b className="text-ink">{t('Heaters.', 'हीटर।')}</b>{' '}
                {t(
                  `Taken as lit at ${BEDTIME_HOUR - 12} PM, or later once it is colder than ${HEATER_BELOW_C} °C outside, and left on till 6 AM with the window and door shut. These are our assumptions, not survey figures.`,
                  `रात ${BEDTIME_HOUR - 12} बजे जले माने जाते हैं, या बाद में जब बाहर ${HEATER_BELOW_C} °C से ठंड हो, और सुबह 6 बजे तक खिड़की-दरवाज़ा बंद रखकर जलते रहते हैं। ये हमारी मान्यताएँ हैं, सर्वे के आँकड़े नहीं।`,
                )}
              </li>
              <li>
                <b className="text-ink">{t('Oxygen.', 'ऑक्सीजन।')}</b>{' '}
                {t(
                  'Estimated the way a box does on its first night: the heater’s strength, the sleepers, the room’s size and how fast the shut room changes its air.',
                  'वैसे ही अनुमान, जैसे बॉक्स अपनी पहली रात लगाता है: हीटर की ताक़त, सोने वाले, कमरे का आकार और बंद कमरा कितनी जल्दी हवा बदलता है।',
                )}
              </li>
              <li>
                <b className="text-ink">{t('Danger.', 'ख़तरा।')}</b>{' '}
                {t(
                  'At 18% a gas heater’s safety cut-off must put the flame out; where a baby, an elder or someone ill sleeps, the line is 19.5%, the oxygen-deficient mark. “Likely” is the heater on its usual setting reaching the line before 6 AM; the time shown is the earliest, with it on high.',
                  '18% पर गैस हीटर का सुरक्षा कट-ऑफ़ लौ बुझा देता है; जहाँ बच्चा, बुज़ुर्ग या बीमार सोता है, वहाँ रेखा 19.5% है, ऑक्सीजन की कमी का निशान। “संभावित” का मतलब है हीटर अपनी सामान्य आँच पर सुबह 6 बजे से पहले रेखा तक पहुँचता है; दिखाया गया समय सबसे पहला है, तेज़ आँच पर।',
                )}
              </li>
              <li>
                <b className="text-ink">{t('The room’s air.', 'कमरे की हवा।')}</b>{' '}
                {t(
                  `Its own box’s rate first; then the leak formula from how the room is built, with tonight’s cold and wind (a heated room taken as ${HEATED_ROOM_C} °C); with nothing known, a tight room.`,
                  `पहले उसके अपने बॉक्स की दर; फिर कमरे की बनावट से रिसाव फ़ॉर्मूला, आज की ठंड और हवा के साथ (गरम कमरा ${HEATED_ROOM_C} °C माना); कुछ पता न हो तो कसा हुआ कमरा।`,
                )}
              </li>
              <li>
                <b className="text-ink">{t('Visit and call.', 'जाना और कॉल।')}</b>{' '}
                {t(
                  'Visit: likely to reach its line, no box online, and either no phone or a vulnerable sleeper; also any room whose box sees danger now. Bedtime call: no box online, a phone registered, and the room could reach its line on any setting.',
                  'जाइए: रेखा तक पहुँचना संभावित, कोई बॉक्स ऑनलाइन नहीं, और या तो फ़ोन नहीं या कोई कमज़ोर सोने वाला; और वह हर कमरा जिसका बॉक्स अभी ख़तरा देख रहा है। सोने से पहले कॉल: कोई बॉक्स ऑनलाइन नहीं, फ़ोन दर्ज, और कमरा किसी भी आँच पर रेखा तक पहुँच सकता है।',
                )}
              </li>
              <li>
                <b className="text-ink">{t('Cold.', 'ठंड।')}</b>{' '}
                {t(
                  `Named by IMD’s thresholds for plains on the actual minimum: a cold wave at ${COLD.wave} °C or less, a severe one at ${COLD.severe} °C or less, when the minimum is ${COLD.night} °C or less. Only IMD declares a cold wave.`,
                  `मैदानी इलाक़ों के लिए IMD की असली न्यूनतम तापमान वाली सीमाओं से: ${COLD.wave} °C या कम पर शीत लहर, ${COLD.severe} °C या कम पर भीषण, जब न्यूनतम ${COLD.night} °C या कम हो। शीत लहर की घोषणा सिर्फ़ IMD करता है।`,
                )}
              </li>
            </ul>
            <p className="mt-4 text-[0.875rem] text-faint">{t('In an emergency call 112, or 108 for an ambulance.', 'आपात स्थिति में 112 पर, या एम्बुलेंस के लिए 108 पर फ़ोन करें।')}</p>
          </Panel>
          <Panel label={t('Tonight, in numbers', 'आज रात, अंकों में')} right={<Tag tone={isLive ? 'good' : 'muted'}>{isLive ? t('Live', 'लाइव') : t('Sample view', 'नमूना दृश्य')}</Tag>}>
            <div className="grid grid-cols-3 gap-2 text-center">
              {(
                [
                  [totals.likely, t(`of ${totals.rooms} rooms likely`, `${totals.rooms} में से संभावित`)],
                  [totals.visits, t('to visit', 'के पास जाना')],
                  [totals.calls, t('to call', 'को फ़ोन')],
                ] as const
              ).map(([v, l]) => (
                <div key={l} className="tile px-3 py-3">
                  <p className="tnum font-mono text-[1.5rem] font-medium">{v}</p>
                  <p className="text-[0.8125rem] leading-tight text-faint">{l}</p>
                </div>
              ))}
            </div>
            <p className="mt-4 text-[0.9375rem] leading-relaxed text-muted">
              {t(
                'The server asks Open-Meteo for the night’s cold and wind once an evening, sending only the cities’ coordinates, then plays every room forward. One of the rooms is the live demo room, so its line here moves with it.',
                'सर्वर हर शाम एक बार Open-Meteo से रात की ठंड और हवा पूछता है, सिर्फ़ शहरों के निर्देशांक भेजकर, फिर हर कमरे की रात आगे चलाता है। इनमें से एक कमरा लाइव डेमो कमरा है, इसलिए उसकी लाइन उसी के साथ बदलती है।',
              )}
            </p>
          </Panel>
        </section>
      </main>
      <Foot />
    </div>
  )
}

/** Who to visit and who gets the call in one area, printable. */
function EveningList({ a, titled }: { a: AreaReport; titled: boolean }) {
  const visits = a.rooms.filter((r) => r.visit)
  const calls = a.rooms.filter((r) => r.call)
  const watched = a.rooms.filter((r) => r.boxOnline && !r.visit)
  return (
    <div className="break-inside-avoid">
      {titled && (
        <p className="mb-2 font-bold">
          {cityOf(a)} <span className="font-normal text-muted">· {t(`lowest ${deg(a.min!.temp)}`, `न्यूनतम ${deg(a.min!.temp)}`)}</span>
        </p>
      )}
      <div className="grid gap-4 md:grid-cols-2">
        <div>
          <p className="mono flex items-center gap-1.5 text-bad">
            <MapPin size={13} /> {t(`Visit · ${visits.length}`, `जाइए · ${visits.length}`)}
          </p>
          <p className="text-[0.8125rem] text-faint">{a.litAt ? t(`Before ${clockEn(a.litAt)}, when the heaters go on`, `${clockEn(a.litAt)} से पहले, जब हीटर जलते हैं`) : t('No heaters expected tonight', 'आज रात हीटर अपेक्षित नहीं')}</p>
          <ol className="mt-2 grid gap-1.5">
            {visits.map((r) => (
              <li key={r.room.id} className="flex gap-2.5 text-[0.9375rem] leading-snug">
                <span className="mt-0.5 inline-block h-4 w-4 shrink-0 rounded border border-line-strong" aria-hidden />
                <span>
                  <b>{roomName(r)}</b> <span className="text-muted">· {about(r)}</span>
                  <br />
                  <span className="text-muted">{whenText(r)}</span>
                </span>
              </li>
            ))}
            {!visits.length && <li className="text-[0.9375rem] text-muted">{t('Nobody needs a visit tonight.', 'आज रात किसी के पास जाने की ज़रूरत नहीं।')}</li>}
          </ol>
        </div>
        <div>
          <p className="mono flex items-center gap-1.5 text-tg">
            <Phone size={13} /> {t(`Bedtime call · ${calls.length}`, `सोने से पहले कॉल · ${calls.length}`)}
          </p>
          <p className="text-[0.8125rem] text-faint">{t('A short call before bed is enough for these. Say: keep the window open a little.', 'इनके लिए सोने से पहले एक छोटी कॉल काफ़ी है। कहिए: खिड़की थोड़ी खुली रखिए।')}</p>
          <ol className="mt-2 grid gap-1.5">
            {calls.map((r) => (
              <li key={r.room.id} className="flex gap-2.5 text-[0.9375rem] leading-snug">
                <span className="mt-0.5 inline-block h-4 w-4 shrink-0 rounded border border-line-strong" aria-hidden />
                <span>
                  <b>{roomName(r)}</b> <span className="text-muted">· {r.dangerAt ? t(`from ${clockEn(r.dangerAt)}`, `${clockEn(r.dangerAt)} से`) : ''}</span>
                  {r.visit && <span className="text-bad"> · {t('visit too', 'जाना भी है')}</span>}
                </span>
              </li>
            ))}
            {!calls.length && <li className="text-[0.9375rem] text-muted">{t('No bedtime calls tonight.', 'आज रात कोई कॉल नहीं।')}</li>}
          </ol>
          {watched.length > 0 && (
            <p className="mt-3 flex items-start gap-1.5 text-[0.875rem] text-muted">
              <Box size={14} className="mt-0.5 shrink-0 text-ok" />
              {t(
                `${watched.length} watched by their own box tonight: if the air turns bad, its alarm, fan, family and neighbour chain runs.`,
                `${watched.length} पर आज रात उनका अपना बॉक्स नज़र रखेगा: हवा बिगड़ी तो उसका अलार्म, पंखा, परिवार और पड़ोसी की कड़ी चलेगी।`,
              )}
            </p>
          )}
        </div>
      </div>
    </div>
  )
}

/** Where the list on screen came from, and a way to ask again. */
function Access({ live, busy, error, data, onRefresh }: { live: boolean; busy: boolean; error?: string; data: WardData; onRefresh: () => void }) {
  return (
    <div className="panel w-full p-4 lg:w-[400px]">
      <p className="mono flex items-center justify-between text-faint">
        <span>{t('This list', 'यह सूची')}</span>
        {live ? <Tag tone="good">{t('From the server', 'सर्वर से')}</Tag> : <Tag tone="ember">{t('Sample data', 'नमूना डेटा')}</Tag>}
      </p>
      <p className="mt-2 text-[0.9375rem] text-muted">
        {live
          ? t(`Real weather, sample families. Worked out at ${clockEn(data.generatedAt)}.`, `असली मौसम, नमूना परिवार। ${clockEn(data.generatedAt)} पर निकाली।`)
          : error
            ? t('The server could not be reached, so this page worked the list out itself from a saved forecast.', 'सर्वर से जुड़ नहीं पाए, इसलिए इसी पन्ने ने सहेजे पूर्वानुमान से सूची निकाली।')
            : t('Asking the server for tonight’s list…', 'सर्वर से आज रात की सूची पूछ रहे हैं…')}
      </p>
      <button type="button" onClick={onRefresh} disabled={busy} className="btn btn-line mt-3">
        <RefreshCw size={15} className={busy ? 'animate-spin' : undefined} /> {t('Refresh', 'ताज़ा कीजिए')}
      </button>
    </div>
  )
}
