// The family's view of one room (a real box, or the demo): the same live instrument as the home page.
import { useState } from 'react'
import { Dashboard } from '../Dashboard.tsx'
import { Foot } from '../kit.tsx'
import { useRoom } from '../live.ts'
import { Shortcuts, type Shortcut } from '../keys.tsx'
import { Presenter, SCENES, setScene } from '../Presenter.tsx'
import { Header } from '../TopBar.tsx'
import { t } from '../lang.ts'

export function FamilyPage({ roomId }: { roomId: string }) {
  const live = useRoom(roomId, 300)
  const [demo, setDemo] = useState(false)
  const sim = live.room?.kind === 'sim'
  const keys: Shortcut[] = sim
    ? [
        { key: 'p', label: t('Demo controls', 'डेमो कंट्रोल'), run: () => setDemo((d) => !d) },
        ...SCENES.map((sc, k) => ({ key: sc.key, label: t(sc.name, sc.hi), run: () => void setScene(live, k) })),
        { key: 'Escape', shows: 'Esc', label: t('Close', 'बंद कीजिए'), run: () => setDemo(false) },
      ]
    : []

  return (
    <div className="min-h-dvh">
      <Header room={live.room} />
      <main className="wrap">
        {live.error && !live.room ? (
          <p className="py-24 text-center text-[1.25rem] text-muted">{t('This room could not be found. Check the link, or open the demo room.', 'यह कमरा नहीं मिला। लिंक देखिए, या डेमो कमरा खोलिए।')}</p>
        ) : (
          <Dashboard live={live} onDemo={sim ? () => setDemo(true) : undefined} />
        )}
      </main>
      <Foot />
      {sim && <Presenter live={live} open={demo} onClose={() => setDemo(false)} />}
      <Shortcuts keys={keys} />
    </div>
  )
}
