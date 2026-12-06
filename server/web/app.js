// The phone page: joins the room in the address (or the code typed), shows
// the story's answers when a vote opens, and sends the phone's vote. Its
// messages are the protocol package's (lib/src/voting.dart).
'use strict';

const TEXTS = {
  en: {
    codeLabel: 'Room code',
    join: 'Join',
    joinNote: 'The code is on the screen the story plays on.',
    connecting: 'Connecting…',
    reconnecting: 'Connection lost. Reconnecting…',
    watching: 'Watching. The next choice will show here.',
    vote: 'Vote! You can change your vote until voting ends.',
    voted: 'Voted. You can still change it.',
    locked: 'Voting is over. The answer is being decided…',
    decided: 'The story goes on.',
    hostAway: 'The story\'s computer lost its connection. Waiting for it…',
    noRoom: 'There\'s no room with this code. Check it and try again.',
    privacy: 'No account, and nothing is kept: your vote lasts only while the room is open.',
    source: 'Nutria FMV, free software',
  },
  el: {
    codeLabel: 'Κωδικός δωματίου',
    join: 'Είσοδος',
    joinNote: 'Ο κωδικός φαίνεται στην οθόνη όπου παίζει η ιστορία.',
    connecting: 'Σύνδεση…',
    reconnecting: 'Η σύνδεση χάθηκε. Επανασύνδεση…',
    watching: 'Παρακολουθείτε. Η επόμενη επιλογή θα εμφανιστεί εδώ.',
    vote: 'Ψηφίστε! Μπορείτε να αλλάξετε ψήφο μέχρι να κλείσει η ψηφοφορία.',
    voted: 'Ψηφίσατε. Μπορείτε ακόμα να την αλλάξετε.',
    locked: 'Η ψηφοφορία έκλεισε. Η απάντηση αποφασίζεται…',
    decided: 'Η ιστορία συνεχίζεται.',
    hostAway: 'Ο υπολογιστής της ιστορίας έχασε τη σύνδεσή του. Αναμονή…',
    noRoom: 'Δεν υπάρχει δωμάτιο με αυτόν τον κωδικό. Ελέγξτε τον και δοκιμάστε ξανά.',
    privacy: 'Χωρίς λογαριασμό, και τίποτα δεν αποθηκεύεται: η ψήφος σας ισχύει μόνο όσο είναι ανοιχτό το δωμάτιο.',
    source: 'Nutria FMV, ελεύθερο λογισμικό',
  },
  fr: {
    codeLabel: 'Code de la salle',
    join: 'Rejoindre',
    joinNote: 'Le code est sur l\'écran où l\'histoire est jouée.',
    connecting: 'Connexion…',
    reconnecting: 'Connexion perdue. Reconnexion…',
    watching: 'Regardez. Le prochain choix s\'affichera ici.',
    vote: 'Votez ! Vous pouvez changer votre vote jusqu\'à la fin du vote.',
    voted: 'Vote enregistré. Vous pouvez encore le changer.',
    locked: 'Le vote est terminé. La réponse est en cours de choix…',
    decided: 'L\'histoire continue.',
    hostAway: 'L\'ordinateur de l\'histoire a perdu sa connexion. En attente…',
    noRoom: 'Aucune salle avec ce code. Vérifiez-le et réessayez.',
    privacy: 'Pas de compte, rien n\'est conservé : votre vote ne dure que tant que la salle est ouverte.',
    source: 'Nutria FMV, logiciel libre',
  },
};

const LETTERS = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
const language = (navigator.languages || [navigator.language || 'en'])
  .map((l) => l.slice(0, 2).toLowerCase())
  .find((l) => l in TEXTS) || 'en';
const t = TEXTS[language];
const $ = (id) => document.getElementById(id);

document.documentElement.lang = language;
$('codeLabel').textContent = t.codeLabel;
$('joinButton').textContent = t.join;
$('joinNote').textContent = t.joinNote;
$('privacy').textContent = t.privacy;
$('source').textContent = t.source;

/** The phone's own id, so it keeps its vote when it reconnects. */
function voterId() {
  let id = null;
  try { id = localStorage.getItem('nutria-voter'); } catch (_) { /* private mode */ }
  if (!id) {
    id = (crypto.randomUUID ? crypto.randomUUID()
      : Array.from(crypto.getRandomValues(new Uint8Array(16)),
        (b) => b.toString(16).padStart(2, '0')).join(''));
    try { localStorage.setItem('nutria-voter', id); } catch (_) { /* fine */ }
  }
  return id;
}

function isCode(code) {
  return code.length === 4 && [...code].every((c) => LETTERS.includes(c));
}

/** [text] with **bold** and *italic* shown, as the Player shows them. */
function markdown(text) {
  const out = document.createDocumentFragment();
  const re = /(\*\*[^*]+\*\*|\*[^*]+\*)/g;
  let at = 0;
  for (const m of text.matchAll(re)) {
    if (m.index > at) out.append(text.slice(at, m.index));
    const bold = m[0].startsWith('**');
    const el = document.createElement(bold ? 'strong' : 'em');
    el.textContent = m[0].slice(bold ? 2 : 1, bold ? -2 : -1);
    out.append(el);
    at = m.index + m[0].length;
  }
  if (at < text.length) out.append(text.slice(at));
  return out;
}

const state = {
  room: null,
  socket: null,
  ask: null,
  vote: null,
  locked: false,
  picked: null,
  hostAway: false,
  gone: false,
  retry: 0,
};

function showJoin(note) {
  $('room').hidden = true;
  $('join').hidden = false;
  $('joinNote').textContent = note || t.joinNote;
  $('code').focus();
}

function render(status) {
  $('join').hidden = true;
  $('room').hidden = false;
  const ask = state.ask;
  $('question').textContent = '';
  if (ask && ask.question) $('question').append(markdown(ask.question));
  const answers = $('answers');
  answers.textContent = '';
  if (ask) {
    ask.answers.forEach((text, i) => {
      const b = document.createElement('button');
      b.type = 'button';
      b.append(markdown(text));
      b.classList.toggle('mine', state.vote === i);
      b.classList.toggle('picked', state.picked === i);
      b.disabled = state.locked || state.picked !== null;
      b.setAttribute('aria-pressed', state.vote === i ? 'true' : 'false');
      b.addEventListener('click', () => vote(i));
      answers.append(b);
    });
  }
  let text = status;
  if (!text) {
    if (state.hostAway) text = t.hostAway;
    else if (!ask) text = t.watching;
    else if (state.picked !== null) text = t.decided;
    else if (state.locked) text = t.locked;
    else text = state.vote === null ? t.vote : t.voted;
  }
  $('status').textContent = text;
  $('status').classList.toggle('warn', text === t.hostAway || text === t.reconnecting);
}

function send(message) {
  if (state.socket && state.socket.readyState === WebSocket.OPEN) {
    state.socket.send(JSON.stringify(message));
  }
}

function vote(answer) {
  if (!state.ask || state.locked || state.picked !== null) return;
  state.vote = answer;
  send({ t: 'vote', id: state.ask.id, answer });
  if (navigator.vibrate) navigator.vibrate(20);
  render();
}

function receive(m) {
  switch (m.t) {
    case 'welcome':
      state.retry = 0;
      $('title').textContent = '';
      $('title').append(markdown(m.title || 'Nutria FMV'));
      document.title = $('title').textContent;
      state.ask = m.ask || null;
      state.vote = typeof m.vote === 'number' ? m.vote : null;
      state.locked = !!m.locked;
      state.picked = null;
      state.hostAway = !!m.hostAway;
      break;
    case 'ask':
      state.ask = m;
      state.vote = null;
      state.locked = false;
      state.picked = null;
      break;
    case 'lock':
      if (state.ask && state.ask.id === m.id) state.locked = true;
      break;
    case 'end':
      if (state.ask && state.ask.id === m.id) {
        state.picked = typeof m.picked === 'number' ? m.picked : null;
        state.locked = true;
        // The decided answer shows for a moment, then the page waits.
        const id = m.id;
        setTimeout(() => {
          if (state.ask && state.ask.id === id) {
            state.ask = null;
            state.picked = null;
            render();
          }
        }, 4000);
      }
      break;
    case 'away':
      state.hostAway = !!m.away;
      break;
    case 'noroom':
      state.gone = true;
      history.replaceState(null, '', '/');
      showJoin(t.noRoom);
      return;
    default:
      return;
  }
  render();
}

function connect() {
  const scheme = location.protocol === 'https:' ? 'wss:' : 'ws:';
  const socket = new WebSocket(`${scheme}//${location.host}/ws`);
  state.socket = socket;
  state.gone = false;
  render(state.retry ? t.reconnecting : t.connecting);
  socket.addEventListener('open', () => {
    socket.send(JSON.stringify({ t: 'join', room: state.room, voter: voterId() }));
  });
  socket.addEventListener('message', (e) => {
    try { receive(JSON.parse(e.data)); } catch (_) { /* not a message */ }
  });
  socket.addEventListener('close', () => {
    if (state.socket !== socket || state.gone) return;
    // Back again, waiting longer each time (up to 10 s).
    state.retry++;
    render(t.reconnecting);
    setTimeout(connect, Math.min(10000, 500 * 2 ** state.retry));
  });
}

function join(code) {
  state.room = code;
  if (location.pathname !== `/${code}`) history.replaceState(null, '', `/${code}`);
  connect();
}

$('join').addEventListener('submit', (e) => {
  e.preventDefault();
  const code = $('code').value.trim().toUpperCase();
  if (isCode(code)) join(code);
  else showJoin(t.noRoom);
});

$('code').addEventListener('input', () => {
  const code = $('code').value.trim().toUpperCase();
  if (isCode(code)) join(code);
});

// A phone coming back from sleep reconnects at once.
document.addEventListener('visibilitychange', () => {
  if (document.visibilityState === 'visible' && state.room && !state.gone &&
      (!state.socket || state.socket.readyState > WebSocket.OPEN)) {
    state.retry = 0;
    connect();
  }
});

const fromLink = location.pathname.slice(1).toUpperCase();
if (isCode(fromLink)) join(fromLink);
else showJoin();
