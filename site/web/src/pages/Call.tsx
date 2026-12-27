// The bedtime phone call, in the browser. A family with no box gets a call at 9:30 PM on a very cold night: five
// keypad questions, then tonight's forecast for the room they described, in Hindi. The page runs the same core code
// a phone line would (core/src/call.ts) and asks the server for the described room's air. Beside it: the neighbour's
// call from the night alert, and tonight's lows.
import { Phone, PhoneCall, PhoneOff, Volume2, VolumeX } from 'lucide-react'
import { useCallback, useEffect, useRef, useState } from 'react'
import {
  CALL_LINES,
  CALL_PERSON,
  COLD_NIGHT_C,
  QUESTIONS,
  bedtimeCallAt,
  callDescription,
  callForecast,
  clockEn,
  clockHi,
  neighbourAnswer,
  neighbourCall,
  nextQuestion,
  readAnswers,
  type CallAnswers,
  type CallForecast,
  type Message,
} from '../../../core/src/index.ts'
import { describeRooms, get, usePoll } from '../api.ts'
import { Foot, PageHead, Panel, Tag } from '../kit.tsx'
import { isHi, t } from '../lang.ts'
import { say, stop } from '../speech.ts'
import { Header } from '../TopBar.tsx'

type Line = Message & { url?: string }
type Mode = 'bedtime' | 'neighbour'
type Stage = 'ringing' | 'asking' | 'thinking' | 'told' | 'ended'

const KEYS = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '*', '0', '#']

/** What each key means, per question, for the answers list. */
const MEANS: Record<string, Record<string, [string, string]>> = {
  heater: { '1': ['Gas heater', 'गैस हीटर'], '2': ['Coal angithi', 'कोयले की अंगीठी'], '3': ['Nothing burning', 'कुछ नहीं जलेगा'] },
  size: { '1': ['Small, 10 × 10 ft', 'छोटा, 10 × 10 फ़ुट'], '2': ['Medium, 12 × 12 ft', 'मझोला, 12 × 12 फ़ुट'], '3': ['Large', 'बड़ा'] },
  window: { '1': ['Window shut', 'खिड़की बंद'], '2': ['Window open a little', 'खिड़की थोड़ी खुली'] },
  build: { '1': ['Brick and concrete roof', 'पक्की ईंट और छत'], '2': ['Brick under a tin roof', 'ईंट, टीन की छत'], '3': ['Mud or stone', 'मिट्टी या पत्थर'], '0': ['Not sure', 'पता नहीं'] },
}
const ASKS: Record<string, [string, string]> = {
  heater: ['What burns tonight', 'आज रात क्या जलेगा'],
  size: ['Room size', 'कमरे का आकार'],
  window: ['The window', 'खिड़की'],
  sleepers: ['People sleeping there', 'कितने लोग सोएँगे'],
  build: ['How the house is built', 'घर कैसा बना है'],
}
const meaning = (id: string, key: string) => (id === 'sleepers' ? t(`${key} ${key === '1' ? 'person' : 'people'}`, `${key} लोग`) : MEANS[id]?.[key] ? t(...MEANS[id][key]) : key)

/** Lines spoken one after another; the text is always on screen, the voice is extra. */
function useVoice() {
  const [on, setOn] = useState(true)
  const [by, setBy] = useState<'recording' | 'browser' | 'none'>()
  const run = useRef(0)
  const speak = useCallback(
    (lines: Line[], done?: () => void) => {
      const id = ++run.current
      if (!on) {
        stop()
        done?.()
        return
      }
      const next = (i: number) => {
        if (id !== run.current) return
        if (i >= lines.length) return done?.()
        void say(lines[i].hi, lines[i].url, () => next(i + 1)).then((who) => {
          if (id !== run.current) return
          setBy(who)
          if (who === 'none') done?.()
        })
      }
      next(0)
    },
    [on],
  )
  const hush = useCallback(() => {
    run.current++
    stop()
  }, [])
  useEffect(() => () => stop(), [])
  return { on, setOn, by, speak, hush }
}

function Keypad({ onKey, disabled }: { onKey: (k: string) => void; disabled: boolean }) {
  return (
    <div className="grid grid-cols-3 gap-2.5">
      {KEYS.map((k) => (
        <button
          key={k}
          type="button"
          disabled={disabled}
          onClick={() => onKey(k)}
          aria-label={t(`Key ${k}`, `बटन ${k}`)}
          className="tnum h-14 rounded-2xl border border-line-strong bg-surface-2 font-mono text-[1.5rem] text-ink transition-colors hover:border-ink focus-visible:border-ember focus-visible:outline-none active:bg-surface-3 disabled:opacity-35"
        >
          {k}
        </button>
      ))}
    </div>
  )
}

/** The phone in the family's hand: who is calling, what is being said, and the keypad. */
function Handset({
  title,
  sub,
  stage,
  says,
  keys,
  onKey,
  onAnswer,
  onHang,
  voice,
}: {
  title: string
  sub: string
  stage: Stage
  says?: Message
  keys: string
  onKey: (k: string) => void
  onAnswer: () => void
  onHang: () => void
  voice: ReturnType<typeof useVoice>
}) {
  return (
    <div className="mx-auto flex w-full max-w-[380px] flex-col rounded-[2.25rem] border border-line-strong bg-bg p-4 shadow-2xl">
      <div className="flex items-center justify-between px-2 text-[0.8125rem] text-faint">
        <span className="tnum font-mono">{clockEn(bedtimeCallAt(Date.now()))}</span>
        <button type="button" onClick={() => (voice.on ? (voice.hush(), voice.setOn(false)) : voice.setOn(true))} className="flex items-center gap-1.5 rounded-full px-2 py-1 hover:text-ink" aria-pressed={voice.on}>
          {voice.on ? <Volume2 size={14} /> : <VolumeX size={14} />}
          {voice.on ? t('Voice on', 'आवाज़ चालू') : t('Voice off', 'आवाज़ बंद')}
        </button>
      </div>
      <div className="mt-3 text-center">
        <span className={stage === 'ringing' ? 'mx-auto grid h-14 w-14 animate-pulse place-items-center rounded-full bg-good/15 text-good' : 'mx-auto grid h-14 w-14 place-items-center rounded-full bg-ember/15 text-ember'}>
          <PhoneCall size={24} />
        </span>
        <p className="mt-2 text-[1.25rem] font-bold">{title}</p>
        <p className="text-[0.875rem] text-faint">{sub}</p>
      </div>
      <div className="mt-4 max-h-[280px] min-h-[148px] overflow-y-auto rounded-2xl bg-surface-2 p-4" aria-live="polite">
        {says ? (
          <>
            <p className="hindi text-[1.0625rem] leading-snug text-ink">{says.hi}</p>
            {!isHi() && <p className="mt-2 text-[0.875rem] leading-snug text-muted">{says.en}</p>}
          </>
        ) : stage === 'ringing' ? (
          <div className="grid h-full place-items-center gap-3 py-2 text-center">
            <p className="text-[0.9375rem] text-faint">{t('Ringing…', 'घंटी बज रही है…')}</p>
            <button type="button" onClick={onAnswer} className="btn h-12 gap-2 rounded-full bg-good px-6 font-semibold text-accent-ink hover:brightness-110">
              <Phone size={18} /> {t('Answer', 'उठाइए')}
            </button>
          </div>
        ) : (
          <p className="text-[0.9375rem] text-faint">{stage === 'ended' ? t('Call ended.', 'कॉल ख़त्म।') : t('Working out tonight…', 'आज रात का हिसाब लग रहा है…')}</p>
        )}
      </div>
      <p className="tnum mt-2 h-6 text-center font-mono text-[1.125rem] tracking-[0.3em] text-muted">{keys}</p>
      <div className="mt-2">
        <Keypad onKey={onKey} disabled={stage !== 'asking'} />
      </div>
      <div className="mt-4 flex justify-center gap-6">
        {stage === 'ended' ? (
          <button type="button" onClick={onAnswer} className="btn btn-line">
            <PhoneCall size={16} /> {t('Call again', 'फिर से कॉल')}
          </button>
        ) : null}
        {stage !== 'ended' && (
          <button type="button" onClick={onHang} className="grid h-14 w-14 place-items-center rounded-full bg-danger text-white hover:brightness-110" aria-label={t('Hang up', 'काटिए')}>
            <PhoneOff size={22} />
          </button>
        )}
      </div>
      <p className="mt-3 text-center text-[0.75rem] text-faint">
        {voice.by === 'recording'
          ? t('Voice: a recording', 'आवाज़: रिकॉर्डिंग')
          : voice.by === 'browser'
            ? t('Voice: this browser’s Hindi voice', 'आवाज़: इस ब्राउज़र की हिंदी आवाज़')
            : voice.by === 'none'
              ? t('No Hindi voice in this browser: read along', 'इस ब्राउज़र में हिंदी आवाज़ नहीं: पढ़िए')
              : t('Keys 0–9 on your keyboard work too', 'कीबोर्ड के 0–9 बटन भी चलते हैं')}
      </p>
    </div>
  )
}

/** Tonight's forecast as the call works it out, with what it assumed. */
function Result({ f, answers, sensitive, setSensitive, air }: { f?: CallForecast; answers: CallAnswers; sensitive: boolean; setSensitive: (v: boolean) => void; air: 'server' | 'rules' | 'none' | 'asking' }) {
  const answered = QUESTIONS.filter((q) => answers[q.id] !== undefined)
  return (
    <Panel
      label={t('What the call worked out', 'कॉल ने क्या निकाला')}
      right={f ? f.risky ? <Tag tone="danger">{t('Risky tonight', 'आज रात ख़तरा')}</Tag> : <Tag tone="good">{t('Safe tonight', 'आज रात सुरक्षित')}</Tag> : <Tag>{t('Waiting for the keys', 'बटनों का इंतज़ार')}</Tag>}
    >
      {f?.risky && f.at !== undefined ? (
        <p className="title text-[clamp(1.5rem,2.3vw,2.125rem)]">
          {f.cause === 'oxygen'
            ? t(`The oxygen could run low from about ${clockEn(f.at)}.`, `लगभग ${clockHi(f.at)} से ऑक्सीजन कम हो सकती है।`)
            : t(`The air could turn dangerous by about ${clockEn(f.at)}.`, `लगभग ${clockHi(f.at)} तक हवा ख़तरनाक हो सकती है।`)}
        </p>
      ) : f ? (
        <p className="title text-[clamp(1.5rem,2.3vw,2.125rem)]">
          {f.room.heater === 'off' ? t('Nothing burns tonight: no forecast needed.', 'आज रात कुछ नहीं जलेगा: अनुमान की ज़रूरत नहीं।') : t('This room should stay safe tonight as described.', 'जैसा बताया, यह कमरा आज रात सुरक्षित रहना चाहिए।')}
        </p>
      ) : (
        <p className="text-[1.0625rem] leading-relaxed text-muted">
          {t(
            'Answer the call and press the keys. The forecast plays the night forward in this room, minute by minute until 7 AM, with the same code as the planner.',
            'कॉल उठाइए और बटन दबाइए। अनुमान इस कमरे की रात को सुबह 7 बजे तक मिनट-दर-मिनट आगे चलाता है, उसी कोड से जो प्लानर में है।',
          )}
        </p>
      )}
      {f?.risky && (
        <p className="mt-2 text-[1rem] text-ember">
          {f.fix === 'window'
            ? t('Enough tonight: keep the window open a little.', 'आज रात काफ़ी है: खिड़की थोड़ी खुली रखिए।')
            : t('A crack of window is not enough: take the heater out before sleeping.', 'खिड़की थोड़ी खोलना काफ़ी नहीं: सोने से पहले हीटर बाहर रखिए।')}
        </p>
      )}
      <ul className="mt-4 grid gap-1.5 sm:grid-cols-2">
        {QUESTIONS.map((q) => (
          <li key={q.id} className="flex items-baseline justify-between gap-3 border-t border-line pt-1.5 text-[0.9375rem]">
            <span className="text-faint">{t(...ASKS[q.id])}</span>
            <span className={answers[q.id] !== undefined ? 'text-right text-ink' : 'text-right text-faint'}>{answers[q.id] !== undefined ? meaning(q.id, answers[q.id]!) : q.id === 'build' ? t('optional', 'वैकल्पिक') : '—'}</span>
          </li>
        ))}
        <li className="flex items-baseline justify-between gap-3 border-t border-line pt-1.5 text-[0.9375rem]">
          <span className="text-faint">{t('Air changes an hour, shut', 'बंद कमरे में हवा का बदलाव, प्रति घंटा')}</span>
          <span className="tnum text-right font-mono text-ink">
            {f && f.room.heater !== 'off' ? f.ach.toFixed(2) : '—'}{' '}
            <span className="font-sans text-[0.8125rem] text-faint">
              {f && f.room.heater !== 'off'
                ? f.achSource === 'model'
                  ? t('leak formula', 'रिसाव फ़ॉर्मूला')
                  : f.achSource === 'described'
                    ? t('leakage rules', 'रिसाव के नियम')
                    : t('a tight room', 'कसा हुआ कमरा')
                : air === 'asking'
                  ? t('asking the server', 'सर्वर से पूछ रहे')
                  : ''}
            </span>
          </span>
        </li>
      </ul>
      <label className="mt-4 flex cursor-pointer items-center gap-2.5 text-[0.9375rem] text-muted">
        <input type="checkbox" checked={sensitive} onChange={(e) => setSensitive(e.target.checked)} className="h-4 w-4 accent-[var(--ember)]" />
        {t('A baby or an elder sleeps here (from the registration): the air’s line drops to 80', 'यहाँ बच्चा या बुज़ुर्ग सोते हैं (पंजीकरण से): हवा की रेखा 80 हो जाती है')}
      </label>
      {answered.length > 0 && !f && <p className="mt-3 text-[0.8125rem] text-faint">{t(`${answered.length} of ${QUESTIONS.length} answered`, `${QUESTIONS.length} में से ${answered.length} जवाब`)}</p>}
    </Panel>
  )
}

interface Tonight {
  at: number
  date: string
  threshold: number
  source: string
  areas: { id: string; name: string; nameHi: string; low?: number; cold: boolean }[]
}

/** Tonight's lows in the sample areas, asked by the server, and which of them make it a call night. */
function TonightPanel() {
  const { data, error, refresh } = usePoll<Tonight>(() => get('/tonight'), 10 * 60_000)
  const cold = data?.areas.filter((a) => a.cold).length
  return (
    <Panel label={t('Is tonight a call night?', 'क्या आज कॉल की रात है?')} right={<Tag>{data?.source === 'saved' ? t('Saved forecast', 'सहेजा पूर्वानुमान') : t('Real weather', 'असली मौसम')}</Tag>}>
      <p className="leading-relaxed text-muted">
        {t(
          `The server asks Open-Meteo for each area’s overnight low. Where it drops to ${COLD_NIGHT_C} °C or below, the families there are due a bedtime call.`,
          `सर्वर Open-Meteo से हर इलाक़े का रात का न्यूनतम तापमान पूछता है। जहाँ यह ${COLD_NIGHT_C} °C या नीचे जाए, वहाँ के परिवारों को सोने से पहले कॉल मिलनी चाहिए।`,
        )}
      </p>
      {!data ? (
        <p className="mt-4 text-faint">{error ? t('The server could not be reached.', 'सर्वर से जुड़ नहीं पाए।') : t('Asking…', 'पूछ रहे हैं…')}</p>
      ) : (
        <>
          <p className="title mt-4 text-[1.5rem]">{t(`${cold} of ${data.areas.length} areas are that cold tonight.`, `${data.areas.length} में से ${cold} इलाक़े आज रात इतने ठंडे हैं।`)}</p>
          <ul className="mt-3 flex flex-wrap gap-1.5">
            {data.areas.map((a) => (
              <li key={a.id}>
                <Tag tone={a.cold ? 'ember' : 'muted'}>
                  {isHi() ? a.nameHi : a.name} {a.low !== undefined ? `${a.low.toFixed(1)} °C` : ''}
                </Tag>
              </li>
            ))}
          </ul>
          <button type="button" onClick={refresh} className="btn btn-line mt-4">
            {t('Check again', 'फिर जाँचिए')}
          </button>
        </>
      )}
    </Panel>
  )
}

export function CallPage() {
  const [mode, setMode] = useState<Mode>('bedtime')
  const [stage, setStage] = useState<Stage>('ringing')
  const [answers, setAnswers] = useState<CallAnswers>({})
  const [says, setSays] = useState<Message>()
  const [keys, setKeys] = useState('')
  const [f, setF] = useState<CallForecast>()
  const [sensitive, setSensitive] = useState(false)
  const [air, setAir] = useState<'server' | 'rules' | 'none' | 'asking'>('none')
  const [reply, setReply] = useState<'going' | 'cannot'>()
  const voice = useVoice()
  const at = useRef(bedtimeCallAt(Date.now()))
  const words = neighbourCall(CALL_PERSON)

  const reset = useCallback(() => {
    voice.hush()
    setStage('ringing')
    setAnswers({})
    setSays(undefined)
    setKeys('')
    setF(undefined)
    setAir('none')
    setReply(undefined)
  }, [voice])

  const ask = useCallback(
    (a: CallAnswers, lead?: Message) => {
      const q = nextQuestion(a)
      if (q) {
        setSays(q)
        voice.speak(lead ? [lead, q] : [q])
        return
      }
      setStage('thinking')
      setSays(undefined)
      void (async () => {
        const room = readAnswers(a)!
        const d = callDescription(room)
        let ach: number | undefined
        if (d && room.heater !== 'off') {
          setAir('asking')
          const r = await Promise.race([describeRooms([d]), new Promise<undefined>((ok) => setTimeout(() => ok(undefined), 10_000))])
          ach = r?.ach[0]
          setAir(ach ? 'server' : 'rules')
        }
        const result = callForecast(room, { now: at.current, ach, sensitive })
        setF(result)
        setStage('told')
        const lines: Line[] = result.lines
        setSays({ hi: lines.map((l) => l.hi).join(' '), en: lines.map((l) => l.en).join(' ') })
        voice.speak(lines, () => setStage('ended'))
      })()
    },
    [voice, sensitive],
  )

  const answer = () => {
    reset()
    setStage('asking')
    if (mode === 'neighbour') {
      setSays(words.prompt)
      voice.speak([words.prompt])
      return
    }
    setSays(CALL_LINES.greeting)
    voice.speak([CALL_LINES.greeting, QUESTIONS[0]])
    window.setTimeout(() => setSays((s) => (s === CALL_LINES.greeting ? QUESTIONS[0] : s)), 2500)
  }

  const press = useCallback(
    (k: string) => {
      if (stage !== 'asking') return
      setKeys((s) => (s + k).slice(-12))
      if (mode === 'neighbour') {
        const r = neighbourAnswer(k)
        if (!r) return
        setReply(r)
        setStage('told')
        setSays(words[r])
        voice.speak([words[r]], () => setStage('ended'))
        return
      }
      const q = nextQuestion(answers)
      if (!q) return
      if (!q.keys.includes(k)) {
        setSays(q)
        voice.speak([CALL_LINES.again, q])
        return
      }
      const next = { ...answers, [q.id]: k }
      setAnswers(next)
      ask(next)
    },
    [stage, mode, answers, ask, voice, words],
  )

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.target instanceof HTMLInputElement || e.metaKey || e.ctrlKey || e.altKey) return
      if (/^[0-9*#]$/.test(e.key)) press(e.key)
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [press])

  const pick = (m: Mode) => {
    reset()
    setMode(m)
  }

  return (
    <div className="min-h-dvh">
      <Header />
      <PageHead crumb={t('The bedtime call', 'सोने से पहले की कॉल')} title={t('No box? A phone call at 9:30 PM.', 'बॉक्स नहीं? रात 9:30 बजे एक फ़ोन कॉल।')} hi="बॉक्स नहीं? रात 9:30 बजे एक फ़ोन कॉल।">
        {t(
          'For a family with only a basic phone. On a very cold night it rings before bed: five questions on the keypad, then tonight’s forecast for their own room, in Hindi, with the one change that keeps it safe. Here the call runs in your browser; no phone line is attached yet. Pick up.',
          'उस परिवार के लिए जिसके पास सिर्फ़ साधारण फ़ोन है। बहुत ठंडी रात को सोने से पहले घंटी बजती है: कीपैड पर पाँच सवाल, फिर उनके अपने कमरे का आज रात का अनुमान, हिंदी में, और वह एक बदलाव जो उसे सुरक्षित रखे। यहाँ कॉल आपके ब्राउज़र में चलती है; अभी कोई फ़ोन लाइन नहीं जुड़ी है। फ़ोन उठाइए।',
        )}
      </PageHead>
      <main className="wrap grid gap-4 pb-4">
        <section className="grid gap-4 lg:grid-cols-12">
          <Panel
            label={t('The call, in your browser', 'कॉल, आपके ब्राउज़र में')}
            right={
              <div className="flex gap-1.5" role="tablist">
                {(
                  [
                    ['bedtime', t('Bedtime call', 'सोने से पहले')],
                    ['neighbour', t('Neighbour’s call', 'पड़ोसी की कॉल')],
                  ] as const
                ).map(([m, label]) => (
                  <button
                    key={m}
                    type="button"
                    role="tab"
                    aria-selected={mode === m}
                    onClick={() => pick(m)}
                    className={mode === m ? 'mono rounded-full border border-ink px-2.5 py-1 text-ink' : 'mono rounded-full border border-line-strong px-2.5 py-1 text-faint hover:text-ink'}
                  >
                    {label}
                  </button>
                ))}
              </div>
            }
            className="lg:col-span-5"
          >
            <Handset
              title="Subah Tak"
              sub={mode === 'bedtime' ? t(`Bedtime call · ${clockEn(at.current)}`, `सोने से पहले की कॉल · ${clockHi(at.current)}`) : t(`The alarm in ${CALL_PERSON}’s room went unanswered`, `${CALL_PERSON} के कमरे का अलार्म अनसुना रहा`)}
              stage={stage}
              says={says}
              keys={keys}
              onKey={press}
              onAnswer={answer}
              onHang={() => {
                voice.hush()
                setStage('ended')
                setSays(undefined)
              }}
              voice={voice}
            />
          </Panel>
          <div className="grid content-start gap-4 lg:col-span-7">
            {mode === 'bedtime' ? (
              <Result f={f} answers={answers} sensitive={sensitive} setSensitive={setSensitive} air={air} />
            ) : (
              <Panel
                label={t('The neighbour’s call, in the night alert chain', 'पड़ोसी की कॉल, रात की अलर्ट कड़ी में')}
                right={
                  reply ? (
                    <Tag tone={reply === 'going' ? 'good' : 'ember'}>{reply === 'going' ? t('Going: the chain waits', 'जा रहे हैं: कड़ी रुकती है') : t('Cannot: everyone is told now', 'नहीं जा सकते: अभी सबको ख़बर')}</Tag>
                  ) : (
                    <Tag>{t('Press 1 or 2', '1 या 2 दबाइए')}</Tag>
                  )
                }
              >
                <p className="leading-relaxed text-muted">
                  {t(
                    'When the room’s alarm and the family’s messages go unanswered, the neighbour is next. One key is enough: 1 holds the alert while they knock, 2 moves it on to everyone at once.',
                    'जब कमरे का अलार्म और परिवार के संदेश अनसुने रहें, तो अगला नंबर पड़ोसी का है। एक बटन काफ़ी है: 1 पर कड़ी रुकती है जब तक वे दरवाज़ा खटखटाएँ, 2 पर अभी सबको ख़बर जाती है।',
                  )}
                </p>
                <ol className="mt-4 grid gap-2">
                  {[
                    ['1', words.going],
                    ['2', words.cannot],
                    ['—', words.noAnswer],
                  ].map(([k, m]) => (
                    <li key={k as string} className={reply && words[reply] === m ? 'tile flex gap-3 border border-ember/50 p-3' : 'tile flex gap-3 p-3'}>
                      <span className="tnum grid h-8 w-8 shrink-0 place-items-center rounded-full bg-surface-3 font-mono">{k as string}</span>
                      <span className="text-[0.9375rem] leading-snug text-muted">{isHi() ? (m as Message).hi : (m as Message).en}</span>
                    </li>
                  ))}
                </ol>
              </Panel>
            )}
            <TonightPanel />
          </div>
        </section>
      </main>
      <Foot />
    </div>
  )
}
