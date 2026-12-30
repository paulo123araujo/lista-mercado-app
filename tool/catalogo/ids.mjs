// Ids do catálogo: slug do nome (produto: `<categoria>-<produto>`), com os
// renomeados mantendo o id já publicado (RENOMEADOS em prototipo.mjs).
import { RENOMEADOS } from './prototipo.mjs';

const slug = (texto) =>
  texto
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '');

const comoPublicado = (id) => RENOMEADOS[id] ?? id;

const idCategoria = (nome) => comoPublicado(slug(nome));

const idProduto = (idDaCategoria, nome) => comoPublicado(`${idDaCategoria}-${slug(nome)}`);

export { idCategoria, idProduto };
