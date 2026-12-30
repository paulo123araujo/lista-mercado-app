// Converte um desenho (lista de traços das primitivas) em SVG 64×64.
// rgba(r,g,b,a) vira #rrggbb + opacidade; transparent vira none.
const cor = (valor) => {
  if (!valor || valor === 'none' || valor === 'transparent') {
    return { cor: 'none', opacidade: null };
  }
  const rgba = valor.match(/^rgba\((\d+),\s*(\d+),\s*(\d+),\s*([\d.]+)\)$/);
  if (rgba) {
    const hex = rgba
      .slice(1, 4)
      .map((n) => Number(n).toString(16).padStart(2, '0'))
      .join('');
    return { cor: `#${hex}`, opacidade: rgba[4] };
  }
  if (!/^#[0-9a-fA-F]{6}$/.test(valor)) throw new Error(`cor desconhecida: ${valor}`);
  return { cor: valor.toLowerCase(), opacidade: null };
};

const svg = (desenho) => {
  const traços = desenho.map(({ d, f, s, w }) => {
    const preenchimento = cor(f);
    const atributos = [`d="${d}"`, `fill="${preenchimento.cor}"`];
    if (preenchimento.opacidade) atributos.push(`fill-opacity="${preenchimento.opacidade}"`);
    if (w > 0) {
      const contorno = cor(s);
      atributos.push(`stroke="${contorno.cor}"`, `stroke-width="${w}"`);
      if (contorno.opacidade) atributos.push(`stroke-opacity="${contorno.opacidade}"`);
    }
    atributos.push('stroke-linecap="round"', 'stroke-linejoin="round"');
    return `  <path ${atributos.join(' ')}/>`;
  });
  return [
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">',
    ...traços,
    '</svg>',
    '',
  ].join('\n');
};

export { cor, svg };
