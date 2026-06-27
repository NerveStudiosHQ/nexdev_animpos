// Small number formatters for the live read-outs (tabular figures keep them stable).
const num = (n) => (typeof n === 'number' && isFinite(n) ? n : 0);

export const f1 = (n) => num(n).toFixed(1);
export const f2 = (n) => num(n).toFixed(2);
export const f3 = (n) => num(n).toFixed(3);

export const signed2 = (n) => {
  const v = num(n);
  return (v >= 0 ? '+' : '') + v.toFixed(2);
};

export const degStr = (n) => `${num(n).toFixed(1)}°`;
