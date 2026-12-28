// Joueur connecté sur le site : le jeu entre tout seul, puis la connexion est coupée. L'écran de connexion garde le
// compte et le jeton : OK suffit pour revenir, sans relancer le client.
//
//   node tests/play/reconnect.mjs <adresse de la page> <adresse de l'API> <dossier des captures>     (voir run.sh)
import { Game, automaticLogin } from './game.mjs';

const [url, api, output] = process.argv.slice(2);

const OK_BUTTON = [160, 316];
// « Voulez-vous tenter de vous reconnecter en jeu ? »
const QUESTION = { name: 'The question after the cut', area: [262, 308, 20, 12], color: [255, 97, 0] };
const YES_BUTTON = [303, 315];
const NO_BUTTON = [443, 315];

async function comeBack(name, action) {
  await game.cut();
  await game.screen(QUESTION);
  await game.wait(2500);
  await game.shot(`cut-${name}`);
  const since = game.messages.length;
  await action();
  await game.message(/^AlK1/, since, 20_000);
  await game.message(/^AxK/, since);
  await game.wait(3000);
  await game.shot(`back-${name}`);
  game.log(`ok  come back after a cut: ${name}`);
}

const game = await Game.open(url, output, await automaticLogin(api));
try {
  await game.message(/^AlK1/);
  await game.message(/^AxK/);
  await game.wait(3000);
  // Sans carte graphique, un avertissement de Ruffle prend le premier clic.
  await game.click([5, 300]);
  await game.shot('logged-in');
  game.log('ok  log in without typing anything');

  await comeBack('yes', async () => game.click(YES_BUTTON));
  await comeBack('no-then-ok', async () => {
    await game.click(NO_BUTTON);
    await game.wait(1500);
    await game.shot('login-screen');
    await game.click(OK_BUTTON);
  });
} catch (error) {
  await game.shot('failure').catch(() => {});
  game.log(`FAILED  ${error.message}`);
  process.exitCode = 1;
} finally {
  await game.browser.close();
}
