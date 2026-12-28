// Cases d'une carte du jeu : numéro, écriture sur deux lettres dans le protocole, place à l'écran.
const CELL_LETTERS = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_';
const CELL_WIDTH = 53;
const CELL_HEIGHT = 27;
const LONG_ROW = 15;
const TWO_ROWS = 2 * LONG_ROW - 1;

// Une rangée de 15 cases, puis une de 14 décalée d'une demi-case.
function grid(cell) {
  const row = Math.floor(cell / TWO_ROWS);
  const column = cell % TWO_ROWS;
  return column < LONG_ROW ? { u: column, v: row } : { u: column - LONG_ROW + 0.5, v: row + 0.5 };
}

export function cellPosition(cell) {
  const { u, v } = grid(cell);
  return [Math.round(u * CELL_WIDTH), Math.round(v * CELL_HEIGHT)];
}

export function cellDistance(first, second) {
  const [a, b] = [grid(first), grid(second)];
  return Math.abs(a.u + a.v - b.u - b.v) + Math.abs(a.v - a.u - b.v + b.u);
}

export function decodeCells(text) {
  return text.match(/../g).map(pair => CELL_LETTERS.indexOf(pair[0]) * 64 + CELL_LETTERS.indexOf(pair[1]));
}
