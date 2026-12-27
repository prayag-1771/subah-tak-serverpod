// How it works, in six steps, with the live room's own last reading beside each step it touches, and a plain list
// of what is real here and what is played.
import clsx from 'clsx'
import { BellRing, Clock, Database, Gauge as GaugeIcon, Users, Wind } from 'lucide-react'
import { useCallback, useRef, useState } from 'react'
import { get, usePoll, type Incident, type RoomView } from '../api.ts'
import { Foot, PageHead, Panel, Tag } from '../kit.tsx'
import { t } from '../lang.ts'
import { usePipeline } from '../pipeline.ts'
import { Header } from '../TopBar.tsx'

/** Which step lights up for each thing the server does. */
const LIGHTS: Record<string, number> = { 'reading-sim': 1, 'reading-box': 1, event: 2, voice: 3, alarm: 4, phone: 4, step: 5 }

export function SystemPage() {
  const { data: room } = usePoll(() => get<RoomView>('/rooms/demo'), 2_000)
  const { data: incidents } = usePoll(() => get<Incident[]>('/rooms/demo/incidents'), 4_000)
  const [lit, setLit] = useState<number>()
  const off = useRef(0)
  const flow = useCallback((f: string) => {
    setLit(LIGHTS[f])
    clearTimeout(off.current)
    off.current = window.setTimeout(() => setLit(undefined), 1400)
  }, [])
  const { log, seen } = usePipeline(room, incidents, flow, 12)
  const s = room?.state

  const steps = [
    {
      icon: Wind,
      name: t('A box on the wall', 'दीवार पर एक बॉक्स'),
      text: t('A gas sensor, an air sensor and a dust sensor read the room every few seconds. In the demo room, a simulated room makes the same readings.', 'गैस, हवा और धूल के सेंसर हर कुछ सेकंड में कमरा पढ़ते हैं। डेमो कमरे में एक सिम्युलेटेड कमरा वही रीडिंग बनाता है।'),
      now: s && t(`gas ${Math.round(s.reading.gas)} · air ${Math.round(s.reading.air)}`, `गैस ${Math.round(s.reading.gas)} · हवा ${Math.round(s.reading.air)}`),
    },
    {
      icon: GaugeIcon,
      name: t('One number for the air', 'हवा का एक नंबर'),
      text: t('The server turns them into one number with a danger line, and works out the oxygen left from the heater, the people and how the air changes.', 'सर्वर इन्हें एक नंबर में बदलता है जिसकी एक ख़तरे की रेखा है, और हीटर, लोगों और बदलती हवा से बची ऑक्सीजन निकालता है।'),
      now: s && t(`air ${Math.round(s.index)} · oxygen about ${s.oxygen ? s.oxygen.now.toFixed(1) : '…'}%`, `हवा ${Math.round(s.index)} · ऑक्सीजन लगभग ${s.oxygen ? s.oxygen.now.toFixed(1) : '…'}%`),
    },
    {
      icon: Clock,
      name: t('The rest of the night', 'बाक़ी की रात'),
      text: t('From the last minutes it draws the night ahead and finds when a line would be crossed. A verdict has to hold before anyone hears it.', 'पिछले कुछ मिनटों से आगे की रात बनाता है और देखता है कि रेखा कब पार होगी। किसी को बताने से पहले नतीजा टिकना चाहिए।'),
      now: s && t(`now: ${{ learning: 'learning the room', clear: 'clear', safe: 'safe', 'danger-soon': 'danger later', 'danger-now': 'danger now' }[s.forecast.status] ?? s.forecast.status}`, `अभी: ${{ learning: 'कमरा समझ रहे हैं', clear: 'साफ़', safe: 'सुरक्षित', 'danger-soon': 'आगे ख़तरा', 'danger-now': 'अभी ख़तरा' }[s.forecast.status] ?? s.forecast.status}`),
    },
    {
      icon: BellRing,
      name: t('A sentence before sleep', 'सोने से पहले एक वाक्य'),
      text: t('The old phone in the room says in Hindi when the danger would come and the one thing to do now.', 'कमरे का पुराना फ़ोन हिन्दी में बताता है कि ख़तरा कब आएगा और अभी कौन सा एक काम करना है।'),
      now: room?.lastMessage && t(`last: ${room.lastMessage.en}`, `आख़िरी: ${room.lastMessage.hi}`),
    },
    {
      icon: Users,
      name: t('Somebody always answers', 'कोई न कोई जवाब देता है'),
      text: t('If the line is reached: the room’s alarm, then the family after 1 minute, next door after 2 more, everyone after 3 more. One tap stops it.', 'रेखा पार हो तो पहले कमरे का अलार्म, 1 मिनट बाद परिवार, 2 मिनट बाद पड़ोसी, 3 मिनट बाद सब। एक टैप से रुक जाता है।'),
      now: room?.waiting && t(`waiting for: ${room.waiting.step}`, `इंतज़ार: ${{ room: 'कमरा', family: 'परिवार', neighbour: 'पड़ोसी' }[room.waiting.step] ?? room.waiting.step}`),
    },
    {
      icon: Database,
      name: t('Kept for the morning', 'सुबह के लिए सहेजा'),
      text: t('Readings and alerts are in the server’s database, so the morning report, the health worker’s list and every phone show the same story.', 'रीडिंग और अलर्ट सर्वर के डेटाबेस में हैं, इसलिए सुबह की रिपोर्ट, स्वास्थ्य कर्मी की सूची और हर फ़ोन एक ही बात दिखाते हैं।'),
      now: incidents && t(`${incidents.length} recent alerts`, `${incidents.length} हाल के अलर्ट`),
    },
  ]

  return (
    <div className="min-h-dvh">
      <Header />
      <PageHead crumb={t('How it works', 'कैसे काम करता है')} title={t('From a reading to a knock on the door.', 'एक रीडिंग से दरवाज़े की दस्तक तक।')}>
        {t('Everything below runs on one Serverpod server written in Dart: the rooms, the forecast, the alerts, the database and this website.', 'नीचे का सब कुछ Dart में लिखे एक Serverpod सर्वर पर चलता है: कमरे, पूर्वानुमान, अलर्ट, डेटाबेस और यह वेबसाइट।')}
      </PageHead>
      <main className="wrap grid gap-4 pb-4 lg:grid-cols-12">
        <ol className="grid gap-3 sm:grid-cols-2 lg:col-span-8">
          {steps.map((x, i) => (
            <li key={i} className={clsx('panel flex flex-col p-5 transition-colors duration-300', lit === i && 'border-ember!')}>
              <p className="flex items-center gap-3">
                <span className={clsx('grid h-10 w-10 shrink-0 place-items-center rounded-full transition-colors duration-300', lit === i ? 'bg-ember text-accent-ink' : 'bg-surface-3 text-muted')}>
                  <x.icon size={18} />
                </span>
                <span className="text-[1.125rem] font-semibold">
                  <span className="tnum text-faint">{i + 1}. </span>
                  {x.name}
                </span>
              </p>
              <p className="mt-3 text-[0.9375rem] leading-relaxed text-muted">{x.text}</p>
              {x.now && <p className="tnum mt-auto pt-3 text-[0.875rem] text-ember">{x.now}</p>}
            </li>
          ))}
        </ol>
        <Panel label={t('The server, right now', 'सर्वर, अभी')} right={<Tag tone="ok">{t(`Readings seen: ${seen}`, `रीडिंग देखीं: ${seen}`)}</Tag>} className="lg:col-span-4">
          <ul className="grid gap-2.5">
            {log.map((l) => (
              <li key={l.key} className="border-t border-line pt-2.5 text-[0.875rem] leading-snug first:border-0 first:pt-0">
                <span className="mono text-faint">{l.service}</span>
                <span className={clsx('block', l.tone === 'bad' ? 'text-bad' : l.tone === 'warn' ? 'text-ember' : l.tone === 'ok' ? 'text-good' : 'text-muted')}>{l.text}</span>
              </li>
            ))}
            {!log.length && <li className="text-[0.9375rem] text-faint">{t('Waiting for the next reading…', 'अगली रीडिंग का इंतज़ार…')}</li>}
          </ul>
        </Panel>
        <Panel label={t('Real, and played', 'असली, और दिखाया गया')} className="lg:col-span-12">
          <div className="grid gap-x-10 gap-y-2 text-[0.9375rem] leading-relaxed text-muted md:grid-cols-2">
            <p>
              <b className="text-ink">{t('Real:', 'असली:')}</b>{' '}
              {t('the forecast, the database, the alert and its timers, the phones that ring when this site is open on them, tonight’s weather, and the published studies the numbers are checked against.', 'पूर्वानुमान, डेटाबेस, अलर्ट और उसका समय, वे फ़ोन जिन पर यह साइट खुली हो तो बजते हैं, आज रात का मौसम, और छपे अध्ययन जिनसे आँकड़े जाँचे गए हैं।')}
            </p>
            <p>
              <b className="text-ink">{t('Played:', 'दिखाया गया:')}</b>{' '}
              {t('the demo room, its people, the families on the health worker’s list, and the bedtime call, which runs in the browser because no phone line is attached.', 'डेमो कमरा, उसके लोग, स्वास्थ्य कर्मी की सूची के परिवार, और सोने से पहले की कॉल, जो ब्राउज़र में चलती है क्योंकि कोई फ़ोन लाइन नहीं जुड़ी है।')}
            </p>
          </div>
        </Panel>
      </main>
      <Foot />
    </div>
  )
}
