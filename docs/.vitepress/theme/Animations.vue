<script setup>
// The animations of the game. They are one file, public/animations.txt.gz, fetched when the page opens: a line for each
// dictionary, a tab, where it was found when it is only a number, a tab, then its clips as name,seconds with | between them.
import { computed, onMounted, ref, shallowRef, watch } from 'vue'
import { withBase } from 'vitepress'

const FAMILIES = [
  ['ambient', 'People in the street'], ['gameplay', 'Moves and gestures'], ['scripted', 'Scenes'],
  ['recordings', 'Recordings'], ['face', 'Faces'], ['', 'Others'],
]
const PAGE = 60, CLIPS = 24
const all = shallowRef([]), state = ref('loading'), total = ref(0)
const typed = ref(''), search = ref(''), family = ref('all'), copies = ref('command'), page = ref(PAGE), open = ref(new Set()), copied = ref('')
const number = n => n.toLocaleString('en-US')
let text = ''

onMounted(async () => {
  try {
    const answer = await fetch(withBase('/animations.txt.gz'))
    if (!answer.ok) throw new Error(answer.status)
    const bytes = new Uint8Array(await answer.arrayBuffer())
    // Some servers unpack it on the way: then it is text already.
    text = bytes[0] === 0x1f && bytes[1] === 0x8b
      ? await new Response(new Blob([bytes]).stream().pipeThrough(new DecompressionStream('gzip'))).text()
      : new TextDecoder().decode(bytes)
    let n = 0
    all.value = text.trimEnd().split('\n').map(line => {
      const [dict, where, clips] = line.split('\t'), name = where ? `${where} ${dict}` : dict, first = name.replace(/^mega_/, '').split(/[@_]/, 1)[0]
      for (let i = clips.indexOf('|'); i >= 0; i = clips.indexOf('|', i + 1)) n++
      n++
      return { dict, where, name, clips, family: FAMILIES.some(f => f[0] === first) ? first : '' }
    })
    total.value = n
    typed.value = new URLSearchParams(location.search).get('q') ?? ''
    state.value = 'ready'
  } catch { state.value = 'failed' }
})

let wait
watch(typed, value => { clearTimeout(wait); wait = setTimeout(() => { search.value = value }, 180) })
watch([search, family], () => { page.value = PAGE; open.value = new Set() })

// Every word must be in the dictionary's name or in the clip's. A short one, and "male", only where a word begins: "sit"
// isn't in "position", nor "male" in "female". -word: without it.
function has(name, word) {
  if (word.length > 3 && word !== 'male') return name.includes(word)
  for (let i = name.indexOf(word); i >= 0; i = name.indexOf(word, i + 1)) if (i === 0 || !/[a-z]/.test(name[i - 1])) return true
  return false
}
const found = computed(() => {
  const words = search.value.toLowerCase().split(/[\s,:]+/).filter(w => w && w !== '-')
  const yes = words.filter(w => w[0] !== '-'), no = words.filter(w => w[0] === '-').map(w => w.slice(1))
  const list = []
  let clips = 0
  for (const a of all.value) {
    if (family.value !== 'all' && a.family !== family.value) continue
    if (no.some(w => has(a.name, w))) continue
    const left = yes.filter(w => !has(a.name, w))
    if (left.some(w => !a.clips.includes(w))) continue
    let own = a.clips.split('|')
    if (left.length || no.length) own = own.filter(c => { const name = c.split(',', 1)[0]; return left.every(w => has(name, w)) && !no.some(w => has(name, w)) })
    if (!own.length) continue
    clips += own.length
    list.push({ dict: a.dict, where: a.where, own })
  }
  return { list, clips }
})
const shown = computed(() => found.value.list.slice(0, page.value).map(({ dict, where, own }) => ({
  dict, where, more: open.value.has(dict) ? 0 : Math.max(0, own.length - CLIPS),
  clips: (open.value.has(dict) ? own : own.slice(0, CLIPS)).map(c => { const [name, seconds] = c.split(','); return { name, seconds } }),
})))
const unfold = dict => { open.value = new Set(open.value).add(dict) }

let timer
async function copy(dict, clip) {
  const what = clip === undefined ? dict : copies.value === 'command' ? `/dev anim ${dict} ${clip}` : `"${dict}", "${clip}"`
  try { await navigator.clipboard.writeText(what) } catch { return }
  copied.value = what
  clearTimeout(timer)
  timer = setTimeout(() => { copied.value = '' }, 2500)
}
function download() {
  const lines = []
  for (const { dict, own } of found.value.list) for (const c of own) lines.push(`${dict}\t${c.replace(',', '\t')}`)
  const a = document.createElement('a')
  a.href = URL.createObjectURL(new Blob([lines.join('\n') + '\n'], { type: 'text/plain;charset=utf-8' }))
  a.download = 'animations.txt'
  a.click()
  setTimeout(() => URL.revokeObjectURL(a.href), 1000)
}
</script>

<template>
  <div class="animations">
    <div class="bar">
      <input v-model="typed" type="search" placeholder="Search: sit phone, dance female, weld -helmet…" aria-label="Search an animation" :disabled="state !== 'ready'">
      <select v-model="family" aria-label="Family">
        <option value="all">Every family</option>
        <option v-for="[id, title] in FAMILIES" :key="id" :value="id">{{ title }}</option>
      </select>
      <select v-model="copies" aria-label="What a click copies">
        <option value="command">Copy the command to try it</option>
        <option value="names">Copy the names for a script</option>
      </select>
      <button type="button" :disabled="state !== 'ready' || !found.clips" @click="download">Download</button>
      <span class="count" aria-live="polite">
        <template v-if="state === 'loading'">Loading the list (1.5 MB)…</template>
        <template v-else-if="state === 'failed'">The list could not be loaded. Reload the page.</template>
        <template v-else-if="copied">Copied: {{ copied }}</template>
        <template v-else>{{ number(found.clips) }} animations in {{ number(found.list.length) }} dictionaries, of {{ number(total) }}</template>
      </span>
    </div>
    <section v-for="a in shown" :key="a.dict">
      <h3><button type="button" title="Click to copy the dictionary" @click="copy(a.dict)">{{ a.dict.replaceAll('@', '@\u200b') }}</button><small v-if="a.where"> in {{ a.where.replaceAll('@', '@\u200b') }}</small></h3>
      <div class="clips">
        <button v-for="c in a.clips" :key="c.name" type="button" title="Click to copy" @click="copy(a.dict, c.name)">{{ c.name }}<small v-if="c.seconds">{{ c.seconds }} s</small></button>
        <button v-if="a.more" type="button" class="more" @click="unfold(a.dict)">{{ a.more }} more</button>
      </div>
    </section>
    <button v-if="found.list.length > page" type="button" class="next" @click="page += PAGE">Show more dictionaries</button>
    <p v-if="state === 'ready' && !found.list.length">Nothing has all these words. Try with fewer.</p>
  </div>
</template>

<style scoped>
.bar { position: sticky; top: calc(var(--vp-nav-height, 64px) + var(--vp-layout-top-height, 0px)); z-index: 5; display: flex; flex-wrap: wrap; gap: 8px; align-items: center; padding: 12px 0; background: var(--vp-c-bg); }
.bar input, .bar select, .bar button, .next { height: 38px; padding: 0 12px; border: 1px solid var(--vp-c-divider); border-radius: 8px; background: var(--vp-c-bg-alt); color: var(--vp-c-text-1); font: inherit; font-size: 14px; }
.bar input { flex: 1 1 100%; min-width: 0; }
.bar select { flex: 1 1 150px; min-width: 0; }
.bar button:not(:disabled), .next, .clips button, h3 button { cursor: pointer; }
.bar :disabled { opacity: .5; }
.animations :is(input, select, button):focus-visible { outline: 2px solid var(--vp-c-brand-1); outline-offset: 1px; }
.count { flex: 1 1 100%; font-size: 13px; color: var(--vp-c-text-2); overflow-wrap: anywhere; }
h3 { margin: 22px 0 8px; font-size: 14px; line-height: 1.5; font-weight: 600; letter-spacing: 0; }
h3 button { padding: 0; font: inherit; text-align: left; color: var(--vp-c-text-1); overflow-wrap: anywhere; }
h3 small { font-weight: 400; color: var(--vp-c-text-2); overflow-wrap: anywhere; }
h3 button:hover { color: var(--vp-c-brand-1); }
.clips { display: flex; flex-wrap: wrap; gap: 6px; }
.clips button { max-width: 100%; padding: 3px 9px; border: 1px solid transparent; border-radius: 6px; background: var(--vp-c-bg-alt); font-family: var(--vp-font-family-mono); font-size: 12.5px; line-height: 1.6; text-align: left; color: var(--vp-c-text-2); overflow-wrap: anywhere; }
.clips button:hover { border-color: var(--vp-c-brand-1); color: var(--vp-c-text-1); }
.clips small { margin-left: 6px; color: var(--vp-c-text-3); }
.clips .more { font-family: inherit; color: var(--vp-c-brand-1); }
.next { display: block; margin: 24px auto; }
</style>
