// The phone of someone who is not in the room: the family in another city, or next door. It stays quiet until the
// room has not answered and it is this person's turn; then it rings, says in Hindi what is wrong, and one tap answers.
import clsx from 'clsx'
import { BellRing, Check, Heater, MoonStar, Phone, PhoneCall, Volume2, Wind } from 'lucide-react'
import { useEffect, useRef, useState } from 'react'
import { O2_CUTOFF, clockEn } from '../../../core/src/index.ts'
import { get, post, usePoll, type RoomView } from '../api.ts'
import { isHi, t } from '../lang.ts'
import { readRoom } from '../live.ts'
import { useWakeLock } from '../phone.ts'
import { siren } from '../siren.ts'
import { say, stop } from '../speech.ts'
import { LivePill, Logo } from '../TopBar.tsx'

type Who = 'family' | 'neighbour'

export function AlertPage({ roomId }: { roomId: string }) {
  const [who, setWho] = useState<Who>(() => (new URLSearchParams(window.location.search).get('who') === 'neighbour' ? 'neighbour' : 'family'))
  const [on, setOn] = useState(false)
  const [sent, setSent] = useState(false)
  const { data: room, error, refresh } = usePoll(() => get<RoomView>(`/rooms/${roomId}`), 2_000, roomId)
  useWakeLock(on)

  const me = room?.contacts.find((c) => c.role === who)
  const n = room && readRoom(room)
  const step = room?.waiting?.step
  const everyone = room?.called?.to === 'everyone'
  const ringing = Boolean(room?.called) && !sent && (step === who || (everyone && !step))
  const words = ringing ? room!.called! : undefined
  const inRoom = Boolean(step === 'room' || (who === 'neighbour' && step === 'family'))

  // a new call clears the last answer
  const calledAt = room?.called?.at
  useEffect(() => setSent(false), [calledAt])

  // ring, then speak, then ring again until someone answers
  const hi = words?.hi
  const ring = useRef(0)
  useEffect(() => {
    if (!on || !hi) return
    let live = true
    const round = () => {
      if (!live) return
      siren.start()
      navigator.vibrate?.([400, 200, 400])
      ring.current = window.setTimeout(() => {
        siren.stop()
        void say(hi, undefined, () => live && (ring.current = window.setTimeout(round, 1200))).then((by) => {
          if (by === 'none' && live) ring.current = window.setTimeout(round, 5000)
        })
      }, 2500)
    }
    round()
    return () => {
      live = false
      clearTimeout(ring.current)
      siren.stop()
      stop()
    }
  }, [on, hi])

  const answer = async () => {
    setSent(true)
    await post(`/rooms/${roomId}/ack`, { by: me?.name ?? who }).catch(() => setSent(false))
    refresh()
  }

  const person = room?.person ?? '…'
  const status = n?.status ?? 'learning'
  return (
    <div className={clsx('flex min-h-dvh flex-col transition-colors duration-500', ringing ? 'bg-[#3a100c]' : 'bg-bg')}>
      <header className="mx-auto flex w-full max-w-[560px] items-center justify-between px-5 py-4">
        <a href="/" aria-label={t('Home', 'मुख्य पन्ना')}>
          <Logo />
        </a>
        <LivePill room={room} />
      </header>
      <main className="mx-auto flex w-full max-w-[560px] flex-1 flex-col px-5 pb-8">
        <div className="inline-flex self-start rounded-[10px] bg-surface-2 p-1" role="group" aria-label={t('Whose phone is this?', 'यह किसका फ़ोन है?')}>
          {(
            [
              ['family', t('Family', 'परिवार')],
              ['neighbour', t('Neighbour', 'पड़ोसी')],
            ] as const
          ).map(([v, label]) => (
            <button key={v} type="button" onClick={() => setWho(v)} aria-pressed={who === v} className={clsx('min-h-9 rounded-[7px] px-3.5 text-[0.9375rem]', who === v ? 'bg-ink text-bg' : 'text-muted hover:bg-surface-3')}>
              {label}
            </button>
          ))}
        </div>

        {ringing ? (
          <section className="flex flex-1 flex-col justify-center py-8 text-center" aria-live="assertive">
            <span className="mx-auto grid h-24 w-24 animate-pulse place-items-center rounded-full bg-danger text-white">
              <PhoneCall size={42} />
            </span>
            <p className="mono mt-5 text-[#ffb9ae]">{t(`About ${person}'s room`, `${person} के कमरे के बारे में`)}</p>
            <p className="hindi mt-2 text-[clamp(1.5rem,6vw,2rem)] leading-snug font-semibold">{words!.hi}</p>
            {!isHi() && <p className="mt-3 text-[1.0625rem] leading-relaxed text-[#f1cfc8]">{words!.en}</p>}
            {everyone && !step ? (
              <p className="mt-8 rounded-2xl bg-black/30 p-4 text-[1.0625rem]">{t('Everyone has been told now. Whoever is closest, go.', 'अब सबको बता दिया गया है। जो सबसे पास है, वह जाए।')}</p>
            ) : (
              <button type="button" onClick={answer} className="mt-8 flex min-h-20 w-full items-center justify-center gap-3 rounded-2xl bg-good px-5 text-[1.375rem] font-bold text-accent-ink hover:brightness-110">
                <Check size={26} /> {who === 'neighbour' ? t('I am going there', 'मैं जा रहा हूँ') : t('I am on it', 'मैं संभाल रहा हूँ')}
              </button>
            )}
            <a href="tel:112" className="mt-3 flex min-h-14 items-center justify-center gap-2 rounded-2xl border border-white/30 text-[1.0625rem] font-semibold">
              <Phone size={18} /> {t('Call 112', '112 पर फ़ोन कीजिए')}
            </a>
          </section>
        ) : (
          <section className="flex flex-1 flex-col justify-center py-8">
            <p className="mono text-ember">{me?.name ?? t('This phone', 'यह फ़ोन')}</p>
            <h1 className="title mt-2 text-[clamp(1.875rem,7vw,2.5rem)]">
              {sent || (room?.called && !ringing && !step)
                ? t('Answered. Nobody else is being woken.', 'जवाब मिल गया। अब और किसी को नहीं जगाया जा रहा।')
                : inRoom
                  ? t(`${person}'s alarm is ringing now.`, `${person} के कमरे में अभी अलार्म बज रहा है।`)
                  : status === 'danger-soon' && n?.at
                    ? n.cause === 'oxygen'
                      ? t(`${person}'s oxygen could reach ${O2_CUTOFF}% from ${clockEn(n.at)}.`, `${person} के कमरे में ${clockEn(n.at)} से ऑक्सीजन ${O2_CUTOFF}% हो सकती है।`)
                      : t(`${person}'s room could turn dangerous by ${clockEn(n.at)}.`, `${person} का कमरा ${clockEn(n.at)} तक ख़तरनाक हो सकता है।`)
                    : status === 'learning'
                      ? t(`Watching ${person}'s room.`, `${person} के कमरे पर नज़र है।`)
                      : t(`${person}'s room is fine.`, `${person} का कमरा ठीक है।`)}
            </h1>
            <p className="mt-3 text-[1.0625rem] leading-relaxed text-muted">
              {inRoom
                ? t('If nobody there answers, this phone rings next.', 'वहाँ से किसी ने जवाब नहीं दिया तो अगली घंटी इस फ़ोन पर बजेगी।')
                : t('Keep this page open on your phone at night. It rings only if the room does not answer.', 'रात को यह पन्ना अपने फ़ोन पर खुला रखिए। यह तभी बजेगा जब कमरे से जवाब न आए।')}
            </p>
            <div className="mt-6 grid grid-cols-3 gap-2">
              {[
                [<Wind key="i" size={16} />, room?.state ? String(Math.round(room.state.index)) : '…', t(`air, line ${room?.sensitive ? 80 : 100}`, `हवा, रेखा ${room?.sensitive ? 80 : 100}`)],
                [<MoonStar key="i" size={16} />, n?.o2 ? `${n.o2.now.toFixed(1)}%` : '…', t('oxygen, estimated', 'ऑक्सीजन, अनुमान')],
                [<Heater key="i" size={16} />, room?.state ? `${Math.round(room.state.reading.temp)} °C` : '…', t('in the room', 'कमरे में')],
              ].map(([icon, v, label], i) => (
                <div key={i} className="tile px-3 py-3">
                  <span className="text-faint">{icon}</span>
                  <p className="tnum mt-1 text-[1.375rem] leading-tight font-bold">{v}</p>
                  <p className="text-[0.8125rem] leading-snug text-faint">{label}</p>
                </div>
              ))}
            </div>
            {on ? (
              <p className="mt-6 flex items-center gap-2 text-[0.9375rem] text-good">
                <Volume2 size={17} /> {t('Sound is on. This phone will ring.', 'आवाज़ चालू है। यह फ़ोन बजेगा।')}
              </p>
            ) : (
              <button
                type="button"
                onClick={() => {
                  siren.unlock()
                  setOn(true)
                }}
                className="btn btn-main mt-6 min-h-14 w-full justify-center text-[1.0625rem]"
              >
                <BellRing size={19} /> {t('Let this phone ring', 'इस फ़ोन को बजने दीजिए')}
              </button>
            )}
            {error && !room && <p className="mt-4 text-[0.9375rem] text-bad">{t('The server could not be reached. Trying again.', 'सर्वर से जुड़ नहीं पाए। फिर कोशिश हो रही है।')}</p>}
          </section>
        )}
        <p className="text-[0.8125rem] leading-snug text-faint">
          {room?.kind === 'sim'
            ? t('This is the simulated demo room, where a whole night takes about half an hour.', 'यह सिम्युलेटेड डेमो कमरा है, जहाँ पूरी रात लगभग आधे घंटे में बीतती है।')
            : t('In an emergency do not wait for this page: call 112.', 'आपात स्थिति में इस पन्ने का इंतज़ार मत कीजिए: 112 पर फ़ोन कीजिए।')}
        </p>
      </main>
    </div>
  )
}
