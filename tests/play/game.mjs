// Pilote du vrai client dans un navigateur : clics et clavier d'un côté, messages du protocole et couleurs de l'écran de l'autre.
import { createRequire } from 'node:module';
const { chromium } = createRequire(import.meta.url)('playwright');

// Taille de la scène du jeu : un pixel de la page est un pixel du jeu.
const VIEWPORT = { width: 742, height: 556 };
// Sans carte graphique, Ruffle dessinerait sans cesse et le jeu n'avancerait plus : une image toutes les 125 ms suffit.
const FRAME_DELAY_MS = 125;
const COLOR_TOLERANCE = 14;

const colorDistance = (a, b) => Math.max(...a.map((value, i) => Math.abs(value - b[i])));
const isColor = (seen, color) => colorDistance(seen, color) <= COLOR_TOLERANCE;

// Part des points nettement différents entre deux dessins de la même zone.
const REDRAWN_SHARE = 0.1;
const changedShare = (a, b) => {
  let changed = 0;
  for (let i = 0; i < a.length; i += 4) if (colorDistance(a.slice(i, i + 3), b.slice(i, i + 3)) > 60) changed++;
  return changed / (a.length / 4);
};

async function post(api, path, options) {
  const response = await fetch(`${api}/api${path}`, { method: 'POST', ...options });
  if (!response.ok) throw new Error(`${path}: ${response.status}`);
  return response;
}

// Le compte et le jeton que le site donne à la page d'un joueur connecté.
export async function automaticLogin(api) {
  const session = await post(api, '/session', {
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ username: 'admin', password: 'admin' }),
  });
  const cookie = session.headers.getSetCookie().map(value => value.split(';')[0]).join('; ');
  return (await post(api, '/session/play-token', { headers: { Cookie: cookie } })).json();
}

export class Game {
  constructor(browser, page, output) {
    Object.assign(this, { browser, page, output, messages: [], accessories: [], shots: 0, startedAt: Date.now() });
  }

  // `login` : celui d'automaticLogin, pour un joueur connecté sur le site.
  static async open(url, output, login) {
    const browser = await chromium.launch({
      args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'],
    });
    const page = await browser.newPage({ viewport: VIEWPORT });
    const game = new Game(browser, page, output);
    page.on('websocket', socket => {
      const name = new URL(socket.url()).pathname.split('/').pop();
      game.record(`${name}:open`);
      socket.on('close', () => game.record(`${name}:close`));
      socket.on('framereceived', ({ payload }) => {
        for (const message of Buffer.from(payload).toString('utf8').split('\0')) {
          if (message.trim()) game.record(message.trim());
        }
      });
    });
    if (login) {
      await page.route('**/api/session/play-token', route => route.fulfill({ json: login }));
      // Le site vise le serveur « En ligne » de son config.xml ; ici, le seul serveur est « Local ».
      await page.route('**/config.xml*', async route => {
        const response = await route.fetch();
        await route.fulfill({ response, body: (await response.text()).replace('name="Local"', 'name="En ligne"') });
      });
    }
    await page.routeWebSocket(/\/ws\//, socket => {
      game.server = socket.connectToServer();
      game.connection = socket;
    });
    // Un accessoire porté est un fichier à part : accessories/<type>/<dessin>.swf.
    page.on('request', request => {
      const [, accessory] = /\/accessories\/(\d+\/\d+)\.swf/.exec(request.url()) ?? [];
      if (accessory) game.accessories.push(accessory);
    });
    page.on('crash', () => game.record('page:crash'));
    page.on('pageerror', error => game.record(`page:error ${error.message}`));
    await page.addInitScript(delay => {
      let last = 0;
      window.requestAnimationFrame = callback => {
        const wait = Math.max(0, last + delay - performance.now());
        last = performance.now() + wait;
        return setTimeout(() => callback(performance.now()), wait);
      };
      window.cancelAnimationFrame = clearTimeout;
    }, FRAME_DELAY_MS);
    await page.goto(url);
    // Un clic avant que Ruffle ait chargé le jeu lui ferait croire que la page n'a pas la main : plus aucune touche n'arriverait.
    await page.waitForFunction(() => document.querySelector('ruffle-player')?.metadata, null, { timeout: 60_000 });
    await page.waitForTimeout(2000);
    return game;
  }

  record(message) {
    this.messages.push(message);
  }

  // Coupe la connexion en cours, comme un serveur qui s'arrête.
  cut() {
    return this.connection.close();
  }

  // Fait croire au jeu que le serveur lui envoie ce message.
  receive(message) {
    this.connection.send(Buffer.from(`${message}\0`));
  }

  // Envoie ce message au serveur, comme si le jeu le faisait.
  send(message) {
    this.server.send(Buffer.from(`${message}\n\0`));
  }

  // Attend que le jeu charge le dessin d'un objet porté, par exemple 18/81 pour le Salar.
  async accessory(expected, timeout = 20_000) {
    const deadline = Date.now() + timeout;
    while (!this.accessories.includes(expected)) {
      if (Date.now() > deadline) throw new Error(`Accessory ${expected} never loaded, only: ${this.accessories.join(' ')}`);
      await this.wait(100);
    }
  }

  log(text) {
    console.log(`${((Date.now() - this.startedAt) / 1000).toFixed(1).padStart(6)} s  ${text}`);
  }

  wait(ms) {
    return this.page.waitForTimeout(ms);
  }

  async shot(name) {
    this.shots++;
    await this.page.screenshot({ path: `${this.output}/${String(this.shots).padStart(2, '0')}-${name}.png` });
  }

  // La souris arrive avant le clic, comme celle d'un joueur : le jeu ne connaît la cible qu'après son survol.
  async hover([x, y]) {
    await this.page.mouse.move(x, y);
    await this.wait(300);
  }

  async click([x, y], button = 'left') {
    await this.hover([x, y]);
    await this.page.mouse.click(x, y, { delay: 150, button });
  }

  // Le jeu veut les deux clics en moins de 250 ms : ils partent ensemble, sans attendre la page qui dessine lentement.
  async doubleClick([x, y]) {
    const { mouse } = this.page;
    await this.hover([x, y]);
    await Promise.all([mouse.down(), mouse.up(), mouse.down(), mouse.up()]);
  }

  // Par étapes : le jeu ne commence le déplacement qu'une fois la souris sortie de l'objet, bouton enfoncé.
  async drag(from, [x, y]) {
    const { mouse } = this.page;
    await this.hover(from);
    await mouse.down();
    await this.wait(300);
    await mouse.move(from[0], from[1] - 25, { steps: 3 });
    await this.wait(300);
    await mouse.move(x, y, { steps: 3 });
    await this.wait(300);
    await mouse.up();
    await this.wait(500);
  }

  type(text) {
    return this.page.keyboard.type(text, { delay: 80 });
  }

  // Remplace le contenu d'un champ : une écriture trop tôt, avant que l'écran soit prêt, peut n'en laisser qu'un bout.
  async fill(position, text) {
    await this.click(position);
    await this.page.keyboard.press('End');
    for (let i = 0; i < text.length; i++) await this.page.keyboard.press('Backspace');
    await this.type(text);
  }

  // Appui sur Ctrl dont le jeu ne voit pas le relâchement, comme quand la fenêtre perd la main entre les deux.
  async loseControlKey() {
    await this.page.evaluate(() => window.dispatchEvent(new KeyboardEvent('keydown', {
      key: 'Control', code: 'ControlLeft', location: 1, ctrlKey: true, bubbles: true,
    })));
    await this.wait(300);
  }

  // Touche que Playwright ne sait pas taper.
  async key(options) {
    for (const event of ['keydown', 'keyup']) {
      await this.page.evaluate(([type, init]) => window.dispatchEvent(new KeyboardEvent(type, init)), [event, { ...options, bubbles: true }]);
      await this.wait(200);
    }
  }

  // Attend `pattern` parmi les messages arrivés depuis `since` et rend le résultat de l'expression.
  async message(pattern, since = 0, timeout = 60_000) {
    const deadline = Date.now() + timeout;
    for (;;) {
      const lost = this.messages.find(message => /^page:|^game:close|^M0/.test(message));
      if (lost) throw new Error(`The game stopped: ${lost}`);
      for (const message of this.messages.slice(since)) {
        const match = pattern.exec(message);
        if (match) return match;
      }
      if (Date.now() > deadline) {
        throw new Error(`No message ${pattern} after ${timeout / 1000} s, last ones: ${this.messages.slice(-8).map(m => m.slice(0, 120)).join(' ¤ ')}`);
      }
      await this.wait(100);
    }
  }

  // Refait `action` tant que le serveur n'a pas répondu : une fenêtre peut s'ouvrir après le premier essai.
  async until(pattern, action, { tries = 4, timeout = 8_000 } = {}) {
    const since = this.messages.length;
    for (let i = 1; ; i++) {
      await action();
      try {
        return await this.message(pattern, since, timeout);
      } catch (error) {
        if (i === tries || error.message.startsWith('The game stopped')) throw error;
      }
    }
  }

  // Plus longue durée, en ms, pendant laquelle le jeu n'a pas rendu la main à la page au cours de `action`.
  async longestFreeze(action) {
    await this.page.evaluate(() => {
      let last = performance.now();
      window.longestFreeze = 0;
      window.freezeTimer = setInterval(() => {
        const now = performance.now();
        window.longestFreeze = Math.max(window.longestFreeze, now - last);
        last = now;
      }, 20);
    });
    await action();
    return this.page.evaluate(() => {
      clearInterval(window.freezeTimer);
      return Math.round(window.longestFreeze);
    });
  }

  // Couleur moyenne d'un rectangle de l'écran.
  async color(area) {
    const data = await this.pixels(area);
    const sum = [0, 0, 0];
    data.forEach((value, i) => { if (i % 4 < 3) sum[i % 4] += value; });
    return sum.map(total => Math.round(total / (data.length / 4)));
  }

  // Les octets rouge, vert, bleu et opacité de chaque point.
  async pixels([x, y, width, height]) {
    const image = await this.page.screenshot({ clip: { x, y, width, height } });
    return this.page.evaluate(async base64 => {
      const bytes = Uint8Array.from(atob(base64), character => character.charCodeAt(0));
      const bitmap = await createImageBitmap(new Blob([bytes], { type: 'image/png' }));
      const canvas = new OffscreenCanvas(bitmap.width, bitmap.height).getContext('2d');
      canvas.drawImage(bitmap, 0, 0);
      return [...canvas.getImageData(0, 0, bitmap.width, bitmap.height).data];
    }, image.toString('base64'));
  }

  // Attend qu'un bouton ou une fenêtre soit dessiné.
  screen(screen, timeout = 90_000) {
    return this.#look(screen, seen => isColor(seen, screen.color), timeout);
  }

  // Attend que l'écran ne montre plus cette couleur.
  differs(screen, timeout = 20_000) {
    return this.#look(screen, seen => !isColor(seen, screen.color), timeout);
  }

  // Attend une couleur plus proche de `color` que de `other`.
  closer(screen, timeout = 20_000) {
    return this.#look(screen, seen => colorDistance(seen, screen.color) < colorDistance(seen, screen.other), timeout);
  }

  // Attend qu'un dessin ait changé, point par point : deux dessins différents peuvent avoir la même couleur moyenne.
  redrawn(name, area, before, timeout = 20_000) {
    return this.#drawing(name, area, seen => changedShare(seen, before) >= REDRAWN_SHARE, timeout);
  }

  // Attend un dessin plus proche de `drawing` que de `other` : un personnage animé ne rend jamais deux fois la même image.
  restored(name, area, drawing, other, timeout = 20_000) {
    return this.#drawing(name, area, seen => changedShare(seen, drawing) < changedShare(seen, other), timeout);
  }

  async #drawing(name, area, expected, timeout) {
    const deadline = Date.now() + timeout;
    while (!expected(await this.pixels(area))) {
      if (Date.now() > deadline) throw new Error(`${name} never appeared in ${area}`);
      await this.wait(250);
    }
  }

  // Refait `action` jusqu'à voir l'écran voulu.
  async reach(screen, action, tries = 6) {
    for (let i = 1; ; i++) {
      await action();
      try {
        return await this.screen(screen, 5000);
      } catch (error) {
        if (i === tries) throw error;
      }
    }
  }

  async #look({ name, area, color }, expected, timeout) {
    const deadline = Date.now() + timeout;
    for (;;) {
      const seen = await this.color(area);
      if (expected(seen)) return;
      if (Date.now() > deadline) throw new Error(`${name} never appeared: ${area} is ${seen}, reference ${color}`);
      await this.wait(300);
    }
  }
}
