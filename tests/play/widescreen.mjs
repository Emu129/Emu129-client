// Tchat de l'affichage « Moderne (16/9) » (EMU129-306) : la page le dessine à côté du jeu, qui garde toute la logique.
// Se joue après journey.mjs : le personnage existe et a une guilde.
//
//   node tests/play/widescreen.mjs <adresse de la page> <adresse de l'API> <dossier des captures>     (voir run.sh)
import assert from 'node:assert/strict';
import { Game, automaticLogin } from './game.mjs';

const [url, api, output] = process.argv.slice(2);

const NAME = 'Essaiclient';
const SMALL = { width: 742, height: 556 };
const WIDE = { width: 1280, height: 720 };
// Le tchat ne prend alors que la moitié de la place libre
const VERY_WIDE = { width: 2000, height: 720 };
const PANEL_WIDTH = 330;
const GAME_WIDTH = WIDE.width - PANEL_WIDTH;

const SERVER = [117, 270];
const CHARACTER = [116, 300];
const CHAT_INPUT = [150, 541];
// En 1280 × 720, le jeu en 4/3 est au milieu
const OPTIONS_BUTTON = [1064, 10];
const DISPLAY_TAB = [707, 83];
const SCREEN_SIZES = [720, 315];
const WIDESCREEN = [660, 366];
// Une fois le jeu à gauche du panneau
const DARK_CHAT = [286, 345];
const MAP = [500, 300];
const INVENTORY_BUTTON = [700, 582];
const WORN_AMULET = [515, 122];     // mise par journey.mjs
const CLOSE_INVENTORY = [919, 45];
const MORE_BUTTONS = [921, 583];
const TITLES_BUTTON = [922, 428];
const VIP_TITLE = [350, 202];
const SAVE_TITLE = [711, 471];
const CLOSE_TITLES = [913, 47];
const CHARACTER_ON_MAP = [511, 278];   // là où le clic sur MAP l'a mené
// Les menus s'ouvrent contre le panneau, en bas pour celui des canaux : son titre, sombre sur une carte claire. Le reste du
// menu a presque la couleur de la carte.
const PREFIX_MENU = [GAME_WIDTH - 60, 463, 40, 14];
const MENU_TITLE_COLOR = [93, 86, 69];

const game = await Game.open(url, output, await automaticLogin(api));
const { page } = game;
const input = page.locator('#chat .chat-entry input');
const button = name => page.locator(`#chat [data-button=${name}]`);
const line = (list, text) => page.locator(`#chat .chat-${list} .chat-message`, { hasText: text });
const channel = type => page.locator(`#chat .chat-filters input[data-type="${type}"]`);

const said = (text, symbol = '') => new RegExp(`^cMK${symbol}\\|\\d+\\|${NAME}\\|${text}\\|`);

async function say(text, received = text, symbol = '', keys = 'Enter') {
  const since = game.messages.length;
  await input.fill(text);
  await input.press(keys);
  await game.message(said(received, symbol), since, 10_000);
}

async function eventually(expected, read, name) {
  let seen;
  for (let tries = 0; tries < 50; tries++) {
    seen = await read();
    if (seen === expected) return;
    await game.wait(100);
  }
  assert.equal(seen, expected, name);
}

// Le jeu touche le tchat, et la place libre, noire, est de l'autre côté
async function isNextToChat(isOnRight) {
  await game.wait(1500);
  const { x, width } = await page.locator('#game').boundingBox();
  const gameWidth = Math.round(VERY_WIDE.height * SMALL.width / SMALL.height);
  const free = isOnRight ? x : x + gameWidth;
  const gap = [Math.round(free) + 4, 300, Math.round(width) - gameWidth - 8, 100];
  const edge = isOnRight ? x + width - 20 : x + 10;
  assert.deepEqual(await game.color(gap), [0, 0, 0], 'the free space is black');
  assert.notDeepEqual(await game.color([Math.round(edge), 300, 10, 100]), [0, 0, 0], 'the game is next to the chat');
}

const steps = {
  async 'enter the game'() {
    await game.message(/^AxK/);
    await game.wait(3000);
    // Sans carte graphique, un avertissement de Ruffle prend le premier clic.
    await game.click([5, 300]);
    await game.shot('server-choice');
    await game.until(/^ALK/, () => game.doubleClick(SERVER));
    await game.wait(2000);
    await game.shot('character-choice');
    await game.until(/^GDM\|/, () => game.doubleClick(CHARACTER));
    await game.wait(3000);
    assert.equal(await page.locator('#chat').isVisible(), false, 'no panel in 4/3');
  },

  async 'choose the widescreen display'() {
    await page.setViewportSize(WIDE);
    await game.wait(1500);
    for (const place of [OPTIONS_BUTTON, DISPLAY_TAB, SCREEN_SIZES, WIDESCREEN]) {
      await game.click(place);
      await game.wait(1200);
    }
    await page.locator('#chat').waitFor({ state: 'visible', timeout: 10_000 });
    const box = await page.locator('#game').boundingBox();
    assert.deepEqual([box.x, box.width], [0, GAME_WIDTH]);
  },

  async 'choose the beige chat, then the black one'() {
    const background = () => page.locator('#chat').evaluate(chat => getComputedStyle(chat).backgroundColor);
    assert.equal(await background(), 'rgb(20, 18, 13)');
    await game.click(DARK_CHAT);
    await eventually('rgb(213, 207, 170)', background, 'beige chat');
    await game.shot('beige-chat');
    await game.click(DARK_CHAT);
    await eventually('rgb(20, 18, 13)', background, 'black chat');
    await page.keyboard.press('Escape');
    await game.wait(1000);
  },

  async 'send a message from the page'() {
    await say('un <3 généreux', 'un &lt;3 généreux');
    await line('conversation', 'un <3 généreux').waitFor();
    assert.equal(await input.inputValue(), '');
  },

  async 'start a message while the game has the keyboard'() {
    await game.click(MAP);
    await game.wait(1000);
    await page.keyboard.type('on y va ?', { delay: 40 });
    await eventually('on y va ?', () => input.inputValue(), 'typed text');
    const since = game.messages.length;
    await page.keyboard.press('Enter');
    await game.message(said('on y va \\?'), since, 10_000);
  },

  async 'find the previous messages'() {
    await input.press('ArrowUp');
    await eventually('on y va ?', () => input.inputValue(), 'last message');
    await input.press('ArrowUp');
    await eventually('un <3 généreux', () => input.inputValue(), 'message before');
    await input.fill('');
  },

  async 'show the commands in the information list'() {
    await input.fill('!help');
    await input.press('Enter');
    await line('information', '!help').waitFor();
  },

  async 'send to the guild with Ctrl and Enter'() {
    await say('la guilde', 'la guilde', '%', 'Control+Enter');
    await line('conversation', 'la guilde').waitFor();
  },

  // Le compte admin est maître du jeu, donc VIP (EMU129-345)
  async 'talk in the VIP channel'() {
    await say('/v entre VIP', 'entre VIP', '&');
    const message = line('conversation', '(VIP) Essaiclient : entre VIP');
    await message.waitFor();
    await channel(11).uncheck();
    await message.waitFor({ state: 'hidden' });
    await channel(11).check();
    await message.waitFor({ state: 'visible' });
  },

  // Avec les autres canaux, pas avec les informations ; sans lui, les réponses des commandes restent (EMU129-376)
  async 'talk in the admin channel'() {
    await say('/q entre nous', 'entre nous', '@');
    const message = line('conversation', '(Admin) Essaiclient : entre nous');
    await message.waitFor();
    await channel(9).uncheck();
    await message.waitFor({ state: 'hidden' });
    await input.fill('/version');
    await input.press('Enter');
    await line('information', '1.29.1').last().waitFor();
    await channel(9).check();
    await message.waitFor({ state: 'visible' });
    await game.shot('admin-channel');
  },

  // Écrit à soi-même : le message reçu, puis celui que voit l'expéditeur, comme avec /w (EMU129-469)
  async 'write in red as a moderator'() {
    await input.fill('/wa Essaiclient viens me voir');
    await input.press('Enter');
    const [received, sent] = ['[Modération] Essaiclient : viens me voir', '[Modération] à Essaiclient : viens me voir'];
    for (const text of [received, sent]) await line('conversation', text).waitFor();
    assert.equal(await line('information', 'viens me voir').count(), 0, 'nothing with the information');
    await game.shot('moderator-message');
  },

  // Le seul titre de la liste, après « Aucun » : numéro 903, réservé aux VIP
  async 'wear the VIP title'() {
    await game.click(MORE_BUTTONS);
    await game.wait(1000);
    await game.until(/^nT0\|903:903\*/, () => game.click(TITLES_BUTTON));
    await game.wait(1000);
    await game.click(VIP_TITLE);
    await game.wait(500);
    await game.until(/^GM\|.*;\d+,903\*?;/, () => game.click(SAVE_TITLE));
    await game.click(CLOSE_TITLES);
    await game.wait(500);
    await game.hover(CHARACTER_ON_MAP);
    await game.wait(500);
    await game.shot('VIP-title');
  },

  async 'open the menu of the channels'() {
    await game.click(MAP);
    const color = await game.color(PREFIX_MENU);
    await button('prefix').click();
    await game.differs({ name: 'The menu of the channels', area: PREFIX_MENU, color });
    await game.shot('prefix-menu');
    await page.locator('#chat .chat-information').click();
    await game.closer({ name: 'The map without the menu', area: PREFIX_MENU, color, other: MENU_TITLE_COLOR });
  },

  async 'open the menu of a player'() {
    const name = line('conversation', 'on y va ?').locator('a').first();
    const { y } = await name.boundingBox();
    const area = [GAME_WIDTH - 60, Math.round(y) + 4, 40, 30];
    const color = await game.color(area);
    await name.click();
    await game.differs({ name: 'The menu of the player', area, color });
    await game.shot('player-menu');
    await page.locator('#chat .chat-information').click();
    await game.wait(500);
  },

  // Maj est enfoncé pendant que la saisie de la page a la main : le jeu doit le savoir au clic.
  async 'insert an item with Shift and a click'() {
    await game.click(INVENTORY_BUTTON);
    await game.wait(2500);
    await input.fill('je vends ');
    await page.keyboard.down('Shift');
    await game.click(WORN_AMULET);
    // Le jeu attend 250 ms un second clic avant de lire Maj : la touche est tenue jusqu'à l'insertion
    await eventually('je vends [Petite Amulette du Hibou]', () => input.inputValue(), 'inserted item');
    await page.keyboard.up('Shift');
    await page.keyboard.press('Enter');
    await line('conversation', 'je vends').locator('a', { hasText: 'Petite Amulette du Hibou' }).waitFor();
    await game.click(CLOSE_INVENTORY);
    await game.wait(700);
  },

  async 'hide and show a channel'() {
    const message = line('conversation', 'on y va ?');
    await channel(2).uncheck();
    await message.waitFor({ state: 'hidden' });
    assert.equal(await line('conversation', 'la guilde').isVisible(), true);
    await channel(2).check();
    await message.waitFor({ state: 'visible' });
  },

  async 'search in the messages'() {
    await button('search').click();
    await page.keyboard.type('GENEREUX');
    await line('conversation', 'on y va ?').waitFor({ state: 'hidden' });
    assert.equal(await line('conversation', 'un <3 généreux').isVisible(), true);
    await page.keyboard.press('Escape');
    await line('conversation', 'on y va ?').waitFor({ state: 'visible' });
  },

  async 'select the text of a message'() {
    await line('conversation', 'on y va ?').click({ clickCount: 3 });
    assert.match(await page.evaluate(() => getSelection().toString()), /Essaiclient : on y va \?/);
    await game.click(MAP);
  },

  async 'move the chat to the other side and back'() {
    const left = async () => (await page.locator('#game').boundingBox()).x;
    await button('side').click();
    await eventually(PANEL_WIDTH, left, 'game on the right');
    await game.wait(1000);
    await game.shot('chat-on-the-left');
    await button('side').click();
    await eventually(0, left, 'game on the left');
  },

  async 'give the chat back to the game in a small window'() {
    await page.setViewportSize(SMALL);
    await page.locator('#chat').waitFor({ state: 'hidden' });
    await game.wait(1500);
    await game.click(CHAT_INPUT);
    const since = game.messages.length;
    await game.type('petit');
    await page.keyboard.press('Enter');
    await game.message(said('petit'), since, 10_000);
    await game.wait(500);
    await game.shot('small-window');
    await page.setViewportSize(WIDE);
    await line('conversation', 'petit').waitFor();
    assert.equal(await line('conversation', 'on y va ?').isVisible(), true, 'the messages come back');
  },

  async 'clear the chat'() {
    await button('clear').click();
    assert.equal(await page.locator('#chat .chat-message').count(), 0);
    await say('après', 'après');
    await line('conversation', 'après').waitFor();
    assert.equal(await page.locator('#chat .chat-conversation .chat-message').count(), 1);
  },

  async 'leave the free space on the other side of the game'() {
    await page.setViewportSize(VERY_WIDE);
    await isNextToChat(true);
    await game.shot('free-space-on-the-left');
    await button('side').click();
    await isNextToChat(false);
  },

  async 'show an empty chat before the game'() {
    await game.wait(4000);      // la page n'enregistre les options que 3 secondes après
    await page.reload();
    game.messages.length = 0;
    await game.message(/^AxK/);
    await page.locator('#chat').waitFor({ state: 'visible', timeout: 20_000 });
    assert.equal(await page.locator('#chat .chat-message').count(), 0);
    assert.equal(await input.isDisabled(), true);
    assert.equal(await channel(2).isVisible(), true);
    await game.wait(3000);
    await isNextToChat(false);
    await button('side').click();
    await isNextToChat(true);
  },

  async 'keep the chat when the game starts'() {
    const place = async ([x, y]) => {
      const box = await page.locator('#game').boundingBox();
      const scale = VERY_WIDE.height / SMALL.height;
      return [box.x + box.width - (SMALL.width - x) * scale, y * scale];
    };
    await game.click(await place([5, 300]));
    await game.until(/^ALK/, async () => game.doubleClick(await place(SERVER)));
    await game.wait(2000);
    assert.equal(await page.locator('#chat').isVisible(), true, 'the chat at the choice of the character');
    await game.shot('chat-at-the-choice-of-the-character');
    await game.until(/^GDM\|/, async () => game.doubleClick(await place(CHARACTER)));
    await eventually(false, () => input.isDisabled(), 'the player can write');
    await say('me revoilà');
    await line('conversation', 'me revoilà').waitFor();
    await isNextToChat(true);
  },
};

let current;
try {
  for (const [name, step] of Object.entries(steps)) {
    current = name;
    await step();
    await game.shot(name.replaceAll(' ', '-'));
    game.log(`ok  ${name}`);
  }
} catch (error) {
  await game.shot('failure').catch(() => {});
  game.log(`FAILED  ${current}: ${error.message}`);
  process.exitCode = 1;
} finally {
  await game.browser.close();
}
