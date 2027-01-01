// Parcours d'un joueur dans le vrai client : connexion, création du personnage, déplacement, inventaire, combat.
// Chaque étape n'est réussie que si le serveur a répondu, ou si l'écran montre ce qui est attendu.
//
//   node tests/play/journey.mjs <adresse de la page> <dossier des captures>     (voir run.sh, qui lance tout)
import { Game } from './game.mjs';
import { cellDistance, cellPosition, decodeCells } from './cells.mjs';

const [url, output] = process.argv.slice(2);

const ACCOUNT = 'admin';
const NAME = 'Essaiclient';
const ITEM = 39;            // Petite Amulette du Hibou
const MONSTER = 31;         // Larve Bleue
const MEETING_MAP = 10298;
const ZAAP_MAP = 10297;     // celui d'Incarnam
const ZAAP_CELL = 170;
const SHOP_MAP = 10114;     // le Duty Free
const COSMETIC_SELLER = 2012;
const MEETING_CELL = 425;   // sur la carte MEETING_MAP
const SIDE_CELL = 424;
const FAR_CELL = 153;       // en haut de la carte : un menu ouvert ici tient à l'écran
const CRUSHER_MAP = 8731;    // un concasseur de Munster
const CRUSHER_CELL = 241;
const NEAR_CRUSHER_CELL = 255;
const CRUSHER_ITEM = 13166;  // au moins 31 en force : il donne toujours une rune, un objet faible peut n'en donner aucune
const BLOP_FLOWERS = [1772, 1774, 1776, 1778];
const CRUSHED_FLOWERS = 1882;
const CRUSH_ITEM_LINE = 2;   // dans son menu
const CRUSH_RESOURCES_LINE = 1;
// Objets portés, en hexadécimal comme dans le protocole. Dessins : Salar 18/81, Dakal 18/82.
const [LIVING_HAT, LIVING_CAPE, SALAR, DAKAL] = [9234, 9233, 13018, 13022].map(template => template.toString(16));
// Chapeau et Cape de l'Aventurier Polykromes.
const [POLYCHROME_HAT, POLYCHROME_CAPE] = [11477, 13418].map(template => template.toString(16));
// Un Écaflip (dessin 60) de face, où la cape a un autre dessin (EMU129-475), ou de dos. Zones : un bout du chapeau et de la cape.
const FRONT = { orientation: 1, hatArea: [186, 254, 3, 4], capeArea: [162, 356, 3, 8] };
const BACK = { orientation: 6, hatArea: [187, 260, 4, 6], capeArea: [180, 365, 5, 8] };
// Ses couleurs 1, 2 et 3 (-1 : celles de sa classe), et celle qu'en montrent le chapeau et la cape.
const POLYCHROME_LOOKS = {
  front: { side: FRONT, colors: ['ff00ff', '00ff00', '00ffff'], shown: [0, 255, 255] },
  chosen: { side: BACK, colors: ['ff00ff', '00ff00', '00ffff'], shown: [0, 255, 255] },
  default: { side: BACK, colors: [-1, -1, -1], shown: [247, 240, 227] },
};
const ACCESSORIES_FIELD = 12;   // place des objets portés dans la description d'un personnage (GM)
const OTHER_PLAYER = 99999;
const OTHER_NAME = 'Autrejoueur';
// Sort que chaque classe peut lancer dès le niveau 1, de Féca à Pandawa : la classe est tirée au sort par le client.
// Les attaques du Pandawa demandent d'être saoul : il lance Picole, sur lui-même.
const DRINK = 686;
const FIRST_SPELLS = [3, 21, 51, 43, 61, 83, 102, 125, 141, 161, 183, 432, DRINK];

const SCREENS = {
  loader: { name: 'The server choice of the loader', area: [640, 157, 25, 10], color: [255, 101, 0] },
  custom: { name: 'The selected "Perso" line', area: [525, 69, 20, 12], color: [255, 153, 17] },
  login: { name: 'The login screen', area: [104, 180, 40, 16], color: [250, 244, 238] },
  servers: { name: 'The server choice', area: [240, 452, 120, 16], color: [213, 211, 208] },
  server: { name: 'The chosen server', area: [590, 372, 60, 16], color: [161, 152, 142] },
  creation: { name: 'The character creation', area: [575, 458, 70, 16], color: [239, 158, 39] },
  cinematic: { name: 'The introduction', area: [10, 10, 14, 14], color: [207, 108, 47] },
  skip: { name: 'The question of the introduction', area: [290, 242, 28, 14], color: [246, 108, 24] },
  welcome: { name: 'The welcome window', area: [360, 344, 48, 14], color: [246, 102, 13] },
  inventory: { name: 'The inventory', area: [252, 90, 12, 100], color: [81, 74, 60] },
  // Bord intérieur de la colonne du bouton « + », à gauche de sa première case.
  moreButtons: { name: 'The column of the "+" button', area: [704, 408, 3, 18], color: [213, 207, 170] },
  options: { name: 'The options window', area: [470, 408, 20, 10], color: [251, 109, 22] },
  // Sous le champ « Pack graphique et sonore », sur le titre « Ecran » que la liste ouverte recouvre.
  packList: { name: 'The open list of the packs', area: [400, 186, 50, 30], color: [255, 255, 255] },
  levelUp: { name: 'The level up window', area: [345, 256, 20, 12], color: [251, 98, 5] },
  fightResult: { name: 'The fight result', area: [572, 320, 12, 12], color: [250, 95, 0] },
};

// Le menu d'un groupe s'ouvre sous la souris, ou remonte jusqu'ici pour ne pas couvrir le bandeau. « Attaquer » est 27 pixels plus bas.
const LOWEST_MENU = 375;

// Cercle de la barre du bas. Son menu, ouvert par un clic droit au centre, s'arrête au bas de l'écran : ses dernières lignes
// sont toujours au même endroit.
const CIRCLE = [418, 505];
const CIRCLE_LOOK = [400, 484, 36, 32];
const CLOCK_LINE = [440, 490];
const MAP_LINE = [440, 544];

// Plus d'objets que les 10 cases d'une ligne de la fin de combat : une bulle annonce les autres au bout de la ligne.
const MANY_ITEMS = [287, 373, 385, 387, 366, 367, 384, 312, 303, 473, 476, 289, 400, 533];
const MORE_ITEMS_BUBBLE = [699, 207];
const MORE_ITEMS_TOOLTIP = [600, 240, 80, 60];

const MORE_BUTTON = [720, 452];
const ZAAP_BUTTON = [720, 273];    // en haut de la colonne dépliée
const BANK_BUTTON = [650, 105];    // sous les filtres de l'inventaire
const ADMIN_CHECK_BOX = [216, 448];

// Fenêtre d'options, onglet Affichage : elle s'ouvre 50 pixels plus haut que sa place d'origine.
const OPTIONS_BUTTON = [699, 8];
const DISPLAY_TAB = [430, 64];
const PACK_FIELD = [330, 174];
const CLOSE_OPTIONS = [554, 38];

const CHAT_INPUT = [150, 541];
const CHAT_TEXT = [24, 456, 320, 72];
const CHAT_FLOOD = 100;
const MAX_FREEZE_MS = 1500;

// Boutons ronds de la barre du bas, de gauche à droite.
const bannerButton = position => [488 + 29 * (position - 1), 452];

const spellSlot = position => [530 + 28.5 * (position - 1), 498];

const game = await Game.open(url, output);
const see = async (screen, settle = 500) => {
  await game.screen(screen);
  await game.wait(settle);
};

// Console du maître du jeu : Ctrl + ², touche que Playwright ne connaît pas.
async function command(text, answer) {
  await game.page.keyboard.down('Control');
  await game.wait(300);
  await game.key({ key: '²', code: 'Backquote', ctrlKey: true });
  await game.wait(500);
  await game.page.keyboard.up('Control');
  await game.wait(1000);
  const since = game.messages.length;
  await game.type(text);
  await game.page.keyboard.press('Enter');
  const found = await game.message(answer, since);
  await game.click([29, 30]);
  await game.wait(800);
  return found;
}

function fighterCells(message) {
  const cells = new Map();
  for (const [, cell, id] of message.matchAll(/\|\+(\d+);\d+;[^;]*;(-?\d+);/g)) cells.set(Number(id), Number(cell));
  return cells;
}

const steps = {
  async 'choose the server of the loader'() {
    // Sans carte graphique, un avertissement de Ruffle assombrit le jeu : un clic l'enlève.
    await game.reach(SCREENS.loader, () => game.click([5, 300]), 15);
    await game.reach(SCREENS.custom, () => game.click([570, 75]));
    await game.click([680, 163]);
    // Le champ du compte prend la main une seconde après l'affichage.
    await see(SCREENS.login, 2500);
  },

  async 'log in'() {
    await game.until(/^AlK1/, async () => {
      await game.fill([189, 190], ACCOUNT);
      await game.fill([189, 253], ACCOUNT);
      await game.click([160, 316]);
    });
    await see(SCREENS.servers);
  },

  async 'enter the game server'() {
    await game.reach(SCREENS.server, () => game.click([297, 459]));
    await game.until(/^ATK0/, () => game.click([616, 379]));
    await see(SCREENS.creation, 3000);
  },

  async 'create a character'() {
    const [, id] = await game.until(new RegExp(`^ASK\\|(\\d+)\\|${NAME}\\|`), async () => {
      await game.fill([370, 468], NAME);
      await game.click([608, 466]);
    });
    game.playerId = Number(id);
    game.spells = (await game.message(/^SL(\d.*)/))[1];
    // Chaque classe commence au pied de sa statue : la carte dépend de la classe tirée.
    await game.message(/^GDM\|\d+\|/);
  },

  async 'skip the introduction'() {
    await see(SCREENS.cinematic);
    await game.reach(SCREENS.skip, () => game.click([17, 17]));
    await game.click([304, 249]);
    await see(SCREENS.welcome);
    await game.click([384, 351]);
    await game.wait(1500);
  },

  async 'go to the meeting map'() {
    await command(`TELEPORT ${MEETING_MAP}`, new RegExp(`^GDM\\|${MEETING_MAP}\\|`));
    await game.wait(3000);
  },

  async 'change the content of the circle with the right button'() {
    await chooseContent('The minimap', MAP_LINE);
    await chooseContent('The clock instead of the minimap', CLOCK_LINE);
  },

  // Le canal d'un message est le symbole qui suit cMK : aucun pour le général, % pour la guilde.
  async 'speak in the channels of the chat'() {
    await command('GUILD NEW Essaiguilde', /^gS/);
    await game.click(CHAT_INPUT);
    await say('general', '', 'general');
    await say('/g guild', '%', 'guild');
    await say('/b trade', ':', 'trade');
    await say('/r recruitment', '\\?', 'recruitment');
    // Ctrl resté enfoncé pour le jeu (EMU129-267) : sans clic, qui le relâcherait.
    await game.loseControlKey();
    await say('still general', '', 'still general');
    await say('/s general again', '', 'general again');
    await say('control enter', '%', 'control enter', 'Control+Enter');
    // Le canal des admins et sa case rose (EMU129-376) : le compte admin est maître du jeu
    await say('/q between us', '@', 'between us');
    for (const answer of [/^cC-@/, /^cC\+@/]) {
      const since = game.messages.length;
      await game.click(ADMIN_CHECK_BOX);
      await game.message(answer, since, 10_000);
      await game.shot('admin-channel');
    }
  },

  // Remettre tout le tchat en page plusieurs fois par message figeait le jeu (EMU129-319).
  async 'receive many messages at once'() {
    const before = await game.pixels(CHAT_TEXT);
    const freeze = await game.longestFreeze(async () => {
      for (let i = 0; i < CHAT_FLOOD; i++) {
        game.receive(`cMK%|${OTHER_PLAYER}|${OTHER_NAME}|Message ${i} : un long message de guilde, qui prend deux lignes dans le tchat du jeu|`);
      }
      await game.redrawn('The last messages', CHAT_TEXT, before);
      await game.wait(2000);
    });
    game.log(`    longest freeze: ${freeze} ms`);
    if (freeze > MAX_FREEZE_MS) throw new Error(`The game froze for ${freeze} ms, at most ${MAX_FREEZE_MS} expected`);
  },

  // Le compte admin est maître du jeu, donc VIP (EMU129-375). Un zaap déjà visité, puis une carte sans zaap.
  async 'open the zaaps from a map without any'() {
    await command(`TELEPORT ${ZAAP_MAP}`, new RegExp(`^GDM\\|${ZAAP_MAP}\\|`));
    await game.wait(3000);
    // Un zaap a deux actions, mais le clic droit l'utilise sans demander.
    const [x, y] = cellPosition(ZAAP_CELL);
    await game.until(/^WC/, () => game.click([x, y - 15], 'right'), { tries: 1 });
    await game.wait(1000);
    await game.until(/^WV/, () => game.page.keyboard.press('Escape'));
    await command(`TELEPORT ${MEETING_MAP}`, new RegExp(`^GDM\\|${MEETING_MAP}\\|`));
    await game.wait(3000);
    await game.reach(SCREENS.moreButtons, () => game.click(MORE_BUTTON));
    await game.hover(ZAAP_BUTTON);
    await game.wait(700);
    await game.shot('zaap-button');
    await game.until(new RegExp(`^WC\\d+\\|(.*\\|)?${ZAAP_MAP};`), () => game.click(ZAAP_BUTTON), { tries: 1 });
    await game.wait(1500);
    await game.shot('zaaps');
    await game.until(/^WV/, () => game.page.keyboard.press('Escape'));
    await game.until(/^WC/, () => typeInChat('/zaap'), { tries: 1 });
    await game.wait(1000);
    await game.until(/^WV/, () => game.page.keyboard.press('Escape'));
  },

  async 'walk on the map'() {
    await walk(MEETING_CELL);
  },

  async 'unfold the buttons of the bottom bar'() {
    await game.reach(SCREENS.moreButtons, () => game.click(MORE_BUTTON));
    await game.hover([200, 478]);
    await game.wait(500);
    await game.shot('more-buttons');
    await game.click(MORE_BUTTON);
    await game.wait(500);
  },

  async 'open the bank from the inventory'() {
    await game.reach(SCREENS.inventory, () => game.click(bannerButton(3)));
    await game.hover(BANK_BUTTON);
    await game.wait(700);
    await game.shot('bank-button');
    await game.until(/^ECK5/, () => game.click(BANK_BUTTON), { tries: 1 });
    await game.wait(1500);
    await game.shot('bank');
    await game.until(/^EV/, () => game.page.keyboard.press('Escape'));
    await game.until(/^ECK5/, () => typeInChat('/banque'), { tries: 1 });
    await game.wait(1000);
    await game.until(/^EV/, () => game.page.keyboard.press('Escape'));
  },

  // Le panel ouvert sur un joueur vise ce joueur (EMU129-354). Le serveur ne le connaît pas : il répond par son nom.
  async 'open the admin panel on another player'() {
    await showOtherPlayer({ 0: FAR_CELL });
    await game.wait(1500);
    const [x, y] = cellPosition(FAR_CELL);
    const player = [x, y - 20];
    await game.click(player);
    await game.wait(1000);
    await game.shot('player-menu');
    // Une ligne de menu fait 18 pixels ; la première est le nom du joueur, puis « Admin », et « Rejoindre » dans le panel.
    const admin = [player[0] + 20, player[1] + 27];
    await game.click(admin);
    await game.wait(1000);
    await game.shot('player-panel');
    const since = game.messages.length;
    await game.click([admin[0] + 20, admin[1] + 27]);
    await game.message(new RegExp(`^BAT.*${OTHER_NAME}`), since, 10_000);
    await game.wait(800);
    // La réponse a ouvert la console.
    await game.click([29, 30]);
    game.receive(`GM|-${OTHER_PLAYER}`);
    await game.wait(500);
  },

  // La liste d'une fenêtre décalée s'ouvrait 50 pixels trop haut, sur le champ du dessus (EMU129-309).
  async 'open a list of the options under its field'() {
    await game.reach(SCREENS.options, () => game.click(OPTIONS_BUTTON));
    await game.click(DISPLAY_TAB);
    await game.wait(1500);
    await game.reach(SCREENS.packList, () => game.click(PACK_FIELD), 1);
    await game.shot('options-list');
    await game.click(PACK_FIELD);
    await game.differs(SCREENS.packList);
    await game.click(CLOSE_OPTIONS);
    await game.differs(SCREENS.options);
    await game.wait(500);
  },

  async 'put on an item of the inventory'() {
    await command(`ITEM ${ITEM}`, new RegExp(`^OAKO\\w+~${ITEM.toString(16)}~1~`));
    // Les ogrines s'affichent à côté des kamas (EMU129-435)
    const since = game.messages.length;
    await game.reach(SCREENS.inventory, () => game.click(bannerButton(3)));
    await game.message(/^EO\d+$/, since);
    await game.shot('inventory');
    await game.until(/^OM\w+\|0/, () => game.doubleClick([596, 161]));
    await game.wait(500);
    await game.click([718, 32]);
    await game.wait(1000);
  },

  // L'inventaire, qu'on vient d'ouvrir, faisait perdre la souris à la barre : l'icône glissée restait affichée et son
  // bouton ne répondait plus (EMU129-270).
  async 'swap two buttons of the bar'() {
    await game.drag(bannerButton(3), bannerButton(2));
    await game.shot('swapped-buttons');
    await toggleInventory(bannerButton(2));
    await game.drag(bannerButton(2), bannerButton(3));
    await toggleInventory(bannerButton(3));
  },

  // Après un Obvijevan (« modèle~type~apparence »), le familier garde son propre dessin (EMU129-274).
  async 'show a pet after a living item'() {
    game.receive(`Oa${game.playerId}|,${LIVING_HAT}~16~1,,${SALAR},`);
    await game.accessory('18/81');
    await game.wait(1500);
    await game.shot('salar');
    // Un autre personnage arrive avec une cape vivante.
    await showOtherPlayer({ 0: SIDE_CELL, [ACCESSORIES_FIELD]: `,,${LIVING_CAPE}~17~1,${DAKAL},` });
    await game.accessory('18/82');
    await game.wait(1500);
    await game.shot('dakal');
    game.receive(`GM|-${OTHER_PLAYER}`);
    game.receive(`Oa${game.playerId}|,,,,`);
    await game.wait(1000);
  },

  // Chapeau et cape polykromes prennent les couleurs du personnage, ou celles de sa classe s'il a gardé les siennes (EMU129-442).
  async 'show polychrome items in the colors of the character'() {
    for (const [name, { side, colors, shown }] of Object.entries(POLYCHROME_LOOKS)) {
      await showOtherPlayer({ 0: SIDE_CELL, 1: side.orientation, 6: '60^300', 9: colors[0], 10: colors[1], 11: colors[2],
        [ACCESSORIES_FIELD]: `,${POLYCHROME_HAT},${POLYCHROME_CAPE},,` });
      await game.wait(1500);
      await game.shot(`polychrome-${name}`);
      await game.screen({ name: `The hat in ${name} colors`, area: side.hatArea, color: shown }, 10_000);
      await game.screen({ name: `The cape in ${name} colors`, area: side.capeArea, color: shown }, 10_000);
      game.receive(`GM|-${OTHER_PLAYER}`);
      await game.wait(500);
    }
  },

  // Le clic droit lançait toujours la même des deux actions, et « Briser un objet » s'ouvrait sur un sac vide (EMU129-444).
  async 'use both actions of the crusher'() {
    for (const item of [CRUSHER_ITEM, ...BLOP_FLOWERS]) await command(`ITEM ${item}`, new RegExp(`^OAKO\\w+~${item.toString(16)}~1~`));
    await command(`TELEPORT ${CRUSHER_MAP} ${NEAR_CRUSHER_CELL}`, new RegExp(`^GDM\\|${CRUSHER_MAP}\\|`));
    await game.wait(3000);

    await openCrusher(CRUSH_ITEM_LINE, '50;181');
    await game.shot('crusher-items');
    let since = game.messages.length;
    await game.doubleClick([568, 176]);
    await game.wait(1000);
    await game.click([470, 404]);
    await game.message(/^EmKO\+/, since, 10_000);
    await game.wait(1000);
    await game.shot('crushed-item');
    await game.until(/^EV/, () => game.page.keyboard.press('Escape'));
    await game.wait(1000);

    await openCrusher(CRUSH_RESOURCES_LINE, '8;121');
    await game.shot('crusher-resources');
    for (const _ of BLOP_FLOWERS) {
      await game.until(/^EMKO\+/, () => game.doubleClick([433, 216]), { timeout: 3000 });
      await game.hover([600, 300]);
      await game.wait(500);
    }
    await game.shot('placed-resources');
    since = game.messages.length;
    await game.click([676, 398]);
    await game.message(new RegExp(`^OAKO\\w+~${CRUSHED_FLOWERS.toString(16)}~1~`), since, 10_000);
    await game.wait(1000);
    await game.shot('crushed-resources');
    await game.until(/^EV/, () => game.page.keyboard.press('Escape'));
    await game.wait(1000);
  },

  // Les objets d'apparat se paient avec les ogrines du compte (EMU129-364).
  async 'buy a cosmetic item for ogrines'() {
    await command(`OGRINES 700 ${NAME}`, /^BAT/);
    const since = game.messages.length;
    await command(`TELEPORT ${SHOP_MAP}`, new RegExp(`^GDM\\|${SHOP_MAP}\\|`));
    const [, cell] = await game.message(new RegExp(`^GM.*\\|\\+(\\d+);\\d+;[^;|]*;-\\d+;${COSMETIC_SELLER};`), since);
    await game.wait(3000);
    const [x, y] = cellPosition(Number(cell));
    await game.click([x, y - 20]);
    await game.wait(1000);
    await game.shot('seller-menu');
    await game.until(/^EO700$/, () => game.click([x + 20, y + 7]), { tries: 1 });
    await game.wait(3000);
    await game.click([90, 216]);
    await game.wait(1500);
    await game.shot('ogrine-shop');
    await game.click([288, 351]);
    await game.wait(1500);
    await game.shot('ogrine-quantity');
    await game.until(/^EO500$/, () => game.page.keyboard.press('Enter'), { tries: 1 });
    await game.wait(1500);
    await game.shot('ogrine-bought');
    await game.until(/^EV/, () => game.page.keyboard.press('Escape'));
    await command(`TELEPORT ${MEETING_MAP} ${MEETING_CELL}`, new RegExp(`^GDM\\|${MEETING_MAP}\\|`));
    await game.wait(3000);
  },

  async 'attack a monster'() {
    const since = game.messages.length;
    const [, group] = await command(`MOBSPAWN ${MONSTER}`, new RegExp(`^GM\\|\\+${MEETING_CELL};\\d+;[^;]*;(-\\d+);${MONSTER};`));
    // Le personnage est sur la case du groupe : le premier pas engage souvent le combat, sinon le menu du groupe.
    await walk(SIDE_CELL);
    for (let tries = 5; ; tries--) {
      try {
        await game.message(/^GJK/, since, 4000);
        break;
      } catch (error) {
        if (tries === 0) throw error;
      }
      const [x, y] = cellPosition(groupCell(group, since));
      await game.click([x, y]);
      await game.wait(1500);
      await game.click([x + 18, Math.min(y, LOWEST_MENU) + 27]);
    }
    // « - » est une lettre de cellule (62, 126… 382, 446).
    game.startCells = await game.message(/^GP([\w-]*)\|([\w-]*)\|(\d)/, since);
    // Le personnage a une fiche de combattant dès le placement ; le groupe de la carte n'en avait pas.
    const [placed] = await game.message(new RegExp(`^GM(?=.*;${NAME};)(?=.*;${MONSTER};).*`), since);
    game.fighters = fighterCells(placed.slice(2));
    game.monsterId = [...game.fighters.keys()].find(id => id !== game.playerId);
    await game.wait(3000);
  },

  async 'take a start cell'() {
    const [, first, second, team] = game.startCells;
    const monsterCell = game.fighters.get(game.monsterId);
    const cells = decodeCells(team === '0' ? first : second)
      .filter(cell => cell !== game.fighters.get(game.playerId))
      .filter(cell => cellPosition(cell)[0] < 640 && cellPosition(cell)[1] < 420)
      // Pas la case juste derrière le personnage (29 de moins) : son dessin est dessus et peut prendre le clic
      .filter(cell => cell !== game.fighters.get(game.playerId) - 29)
      .sort((a, b) => cellDistance(a, monsterCell) - cellDistance(b, monsterCell));
    await game.until(new RegExp(`^GIC\\|(?:.*\\|)?${game.playerId};${cells[0]};`), () => game.click(cellPosition(cells[0])));
    game.fighters.set(game.playerId, cells[0]);
    await game.wait(1500);
  },

  async 'start the fight'() {
    await game.until(/^GS$/, () => game.click([690, 406]));
  },

  async 'show and hide the creature mode'() {
    await game.message(new RegExp(`^GTS${game.playerId}\\|`));
    await game.wait(2500);
    const [x, y] = cellPosition(game.fighters.get(game.playerId));
    const look = [x - 10, y - 45, 20, 40];
    const toggle = [690, 378];
    // Après « Prêt », la souris est sur le portrait du personnage, ce qui le colore et montre ses déplacements.
    await game.hover(toggle);
    await game.wait(1500);
    const normal = await game.pixels(look);
    await game.click(toggle);
    await game.redrawn('The creature mode', look, normal);
    await game.wait(500);
    const creature = await game.pixels(look);
    await game.shot('creature-mode');
    await game.click(toggle);
    await game.restored('The normal look', look, normal, creature);
  },

  async 'change the content of the circle in a fight'() {
    await chooseContent('The minimap in a fight', MAP_LINE);
  },

  async 'cast a spell'() {
    const known = game.spells.split(';').map(spell => spell.split('~')).find(([id]) => FIRST_SPELLS.includes(Number(id)));
    if (!known) throw new Error(`No known first spell among ${game.spells}`);
    const slot = spellSlot(known[2].charCodeAt(0) - 'a'.charCodeAt(0));
    const cast = new RegExp(`^GA;300;${game.playerId};${known[0]},`);
    const target = Number(known[0]) === DRINK ? game.playerId : game.monsterId;
    let since = 0;
    // Le monstre s'approche à chaque tour : un sort de contact peut attendre quelques tours.
    for (let turn = 1; ; turn++) {
      await game.message(new RegExp(`^GTS${game.playerId}\\|`), since);
      since = game.messages.length;
      await game.wait(2500);
      await game.click(slot);
      await game.wait(600);
      await game.click(cellPosition(cellNow(target)));
      try {
        await game.message(cast, since, 5000);
        await game.shot('spell');
        await game.wait(3000);
        return;
      } catch (error) {
        if (turn === 5) throw error;
        await game.until(new RegExp(`^GTF${game.playerId}`), () => game.click([486, 533]));
      }
    }
  },

  async 'win the fight'() {
    const since = game.messages.length;
    await command('WIN', /^GE\d+/);
    await game.message(new RegExp(`^GDM\\|${MEETING_MAP}\\|`), since);
    await see(SCREENS.levelUp);
    await game.click([371, 263]);
    await see(SCREENS.fightResult);
    await game.shot('fight-result');
    await game.click([606, 326]);
    await game.wait(1000);
  },

  // Au survol, la bulle ne montrait rien (EMU129-401).
  async 'see every item won in a fight'() {
    const items = MANY_ITEMS.map(item => `${item}~2`).join();
    const winner = `2;${game.playerId};${NAME};12;0;100;150;200;30;;;${items};137;80;1;0`;
    game.receive(`GE60000;0;3|${game.playerId}|0|${winner}|0;-1;31;2;1;0;0;0;;;;;;1563;1;0|`);
    await see(SCREENS.fightResult);
    const before = await game.pixels(MORE_ITEMS_TOOLTIP);
    await game.hover(MORE_ITEMS_BUBBLE);
    await game.redrawn('The list of the items won', MORE_ITEMS_TOOLTIP, before);
    await game.shot('items-won');
    await game.click([606, 326]);
    await game.differs(SCREENS.fightResult);
    await game.wait(1000);
  },

  async 'walk again after the fight'() {
    await walk(MEETING_CELL);
  },
};

// Le clic droit montre le menu ; la première fenêtre ouverte doit être celle de la ligne choisie.
async function openCrusher(line, workshop) {
  const [x, y] = cellPosition(CRUSHER_CELL);
  const since = game.messages.length;
  await game.click([x, y - 25], 'right');
  await game.wait(1500);
  await game.shot('crusher-menu');
  await game.click([x + 30, y - 16 + 18 * line]);
  const [, opened] = await game.message(/^ECK3\|(.*)/, since, 15_000);
  if (opened !== workshop) throw new Error(`The crusher opened ${opened}, not ${workshop}`);
  await game.wait(2000);
}

async function say(text, channel, received, keys = 'Enter') {
  const since = game.messages.length;
  await game.type(text);
  await game.page.keyboard.press(keys, { delay: 200 });
  await game.message(new RegExp(`^cMK${channel}\\|\\d+\\|${NAME}\\|${received}\\|`), since, 10_000);
  await game.wait(500);
}

// Un autre personnage arrive : c'est le nôtre, tel que le serveur l'a décrit, sous un autre nom.
async function showOtherPlayer(changes) {
  const [character] = await game.message(new RegExp(`(?<=^GM\\|\\+)[^|]*;${game.playerId};${NAME};[^|]*`));
  const fields = character.split(';');
  Object.assign(fields, { 3: OTHER_PLAYER, 4: OTHER_NAME, ...changes });
  game.receive(`GM|+${fields.join(';')}`);
}

// Le raccourci de la console laisse un « ² » dans le chat quand il avait le curseur : la ligne est vidée d'abord.
async function typeInChat(text) {
  await game.click(CHAT_INPUT);
  await game.page.keyboard.press('End');
  for (let i = 0; i < 3; i++) await game.page.keyboard.press('Backspace', { delay: 50 });
  await game.type(text);
  await game.page.keyboard.press('Enter');
}

async function toggleInventory(button) {
  await game.reach(SCREENS.inventory, () => game.click(button), 2);
  await game.click([718, 32]);
  await game.differs(SCREENS.inventory);
  await game.wait(500);
}

async function chooseContent(name, line) {
  const before = await game.color(CIRCLE_LOOK);
  await game.click(CIRCLE, 'right');
  await game.wait(800);
  await game.shot('circle-menu');
  await game.click(line);
  await game.hover([200, 478]);
  await game.differs({ name, area: CIRCLE_LOOK, color: before });
  await game.wait(500);
  await game.shot('circle');
}

function walk(cell) {
  return game.until(/^GA0;1;/, () => game.click(cellPosition(cell)), { timeout: 5000 }).then(() => game.wait(5000));
}

// Un groupe se promène : sa case est la fin de son dernier trajet, GA0;1;<groupe>;<cases sur trois lettres, direction comprise>.
function groupCell(group, since) {
  const move = game.messages.slice(since).findLast(message => message.startsWith(`GA0;1;${group};`));
  return move ? decodeCells(move.slice(-2))[0] : MEETING_CELL;
}

// Dernière case d'un combattant donnée par le bilan du tour : GTM|id;mort;vie;PA;PM;case;…
function cellNow(fighterId) {
  const summary = game.messages.findLast(message => message.startsWith('GTM|'));
  const fighter = summary?.split('|').map(fields => fields.split(';')).find(([id]) => Number(id) === fighterId);
  return fighter ? Number(fighter[5]) : game.fighters.get(fighterId);
}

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
