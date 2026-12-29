// Gerado por tool/catalogo/gerar.mjs — não editar.
import 'package:lista_mercado/features/lista/domain/catalogo.dart';

/// Catálogo do app, na ordem do design.
const catalogoPadrao = Catalogo([
  Categoria(
    id: 'hortifruti',
    nome: 'Hortifruti',
    produtos: [
      Produto(id: 'hortifruti-maca', nome: 'Maçã', categoriaId: 'hortifruti'),
      Produto(
        id: 'hortifruti-banana',
        nome: 'Banana',
        categoriaId: 'hortifruti',
      ),
      Produto(
        id: 'hortifruti-tomate',
        nome: 'Tomate',
        categoriaId: 'hortifruti',
      ),
      Produto(
        id: 'hortifruti-cenoura',
        nome: 'Cenoura',
        categoriaId: 'hortifruti',
      ),
      Produto(
        id: 'hortifruti-alface',
        nome: 'Alface',
        categoriaId: 'hortifruti',
      ),
      Produto(
        id: 'hortifruti-batata',
        nome: 'Batata',
        categoriaId: 'hortifruti',
      ),
      Produto(
        id: 'hortifruti-cebola',
        nome: 'Cebola',
        categoriaId: 'hortifruti',
      ),
      Produto(
        id: 'hortifruti-laranja',
        nome: 'Laranja',
        categoriaId: 'hortifruti',
      ),
      Produto(id: 'hortifruti-uva', nome: 'Uva', categoriaId: 'hortifruti'),
    ],
  ),
  Categoria(
    id: 'padaria',
    nome: 'Padaria',
    produtos: [
      Produto(
        id: 'padaria-pao-de-forma',
        nome: 'Pão de forma',
        categoriaId: 'padaria',
      ),
      Produto(
        id: 'padaria-pao-frances',
        nome: 'Pão francês',
        categoriaId: 'padaria',
      ),
      Produto(
        id: 'padaria-croissant',
        nome: 'Croissant',
        categoriaId: 'padaria',
      ),
      Produto(id: 'padaria-bolo', nome: 'Bolo', categoriaId: 'padaria'),
      Produto(id: 'padaria-biscoito', nome: 'Biscoito', categoriaId: 'padaria'),
      Produto(
        id: 'padaria-bisnaguinha',
        nome: 'Bisnaguinha',
        categoriaId: 'padaria',
      ),
    ],
  ),
  Categoria(
    id: 'acougue',
    nome: 'Açougue',
    produtos: [
      Produto(id: 'acougue-bife', nome: 'Bife', categoriaId: 'acougue'),
      Produto(id: 'acougue-frango', nome: 'Frango', categoriaId: 'acougue'),
      Produto(id: 'acougue-linguica', nome: 'Linguiça', categoriaId: 'acougue'),
      Produto(
        id: 'acougue-carne-moida',
        nome: 'Carne moída',
        categoriaId: 'acougue',
      ),
      Produto(id: 'acougue-peixe', nome: 'Peixe', categoriaId: 'acougue'),
      Produto(id: 'acougue-bacon', nome: 'Bacon', categoriaId: 'acougue'),
    ],
  ),
  Categoria(
    id: 'frios-e-laticinios',
    nome: 'Frios e laticínios',
    produtos: [
      Produto(
        id: 'frios-e-laticinios-queijo',
        nome: 'Queijo',
        categoriaId: 'frios-e-laticinios',
      ),
      Produto(
        id: 'frios-e-laticinios-leite',
        nome: 'Leite',
        categoriaId: 'frios-e-laticinios',
      ),
      Produto(
        id: 'frios-e-laticinios-iogurte',
        nome: 'Iogurte',
        categoriaId: 'frios-e-laticinios',
      ),
      Produto(
        id: 'frios-e-laticinios-manteiga',
        nome: 'Manteiga',
        categoriaId: 'frios-e-laticinios',
      ),
      Produto(
        id: 'frios-e-laticinios-ovos',
        nome: 'Ovos',
        categoriaId: 'frios-e-laticinios',
      ),
      Produto(
        id: 'frios-e-laticinios-presunto',
        nome: 'Presunto',
        categoriaId: 'frios-e-laticinios',
      ),
    ],
  ),
  Categoria(
    id: 'mercearia',
    nome: 'Mercearia',
    produtos: [
      Produto(id: 'mercearia-arroz', nome: 'Arroz', categoriaId: 'mercearia'),
      Produto(id: 'mercearia-feijao', nome: 'Feijão', categoriaId: 'mercearia'),
      Produto(
        id: 'mercearia-macarrao',
        nome: 'Macarrão',
        categoriaId: 'mercearia',
      ),
      Produto(id: 'mercearia-oleo', nome: 'Óleo', categoriaId: 'mercearia'),
      Produto(id: 'mercearia-cafe', nome: 'Café', categoriaId: 'mercearia'),
      Produto(id: 'mercearia-acucar', nome: 'Açúcar', categoriaId: 'mercearia'),
      Produto(
        id: 'mercearia-molho-de-tomate',
        nome: 'Molho de tomate',
        categoriaId: 'mercearia',
      ),
      Produto(
        id: 'mercearia-farinha',
        nome: 'Farinha',
        categoriaId: 'mercearia',
      ),
      Produto(id: 'mercearia-sal', nome: 'Sal', categoriaId: 'mercearia'),
    ],
  ),
  Categoria(
    id: 'bebidas',
    nome: 'Bebidas',
    produtos: [
      Produto(id: 'bebidas-agua', nome: 'Água', categoriaId: 'bebidas'),
      Produto(
        id: 'bebidas-refrigerante',
        nome: 'Refrigerante',
        categoriaId: 'bebidas',
      ),
      Produto(id: 'bebidas-suco', nome: 'Suco', categoriaId: 'bebidas'),
      Produto(id: 'bebidas-cerveja', nome: 'Cerveja', categoriaId: 'bebidas'),
      Produto(id: 'bebidas-vinho', nome: 'Vinho', categoriaId: 'bebidas'),
      Produto(
        id: 'bebidas-cha-gelado',
        nome: 'Chá gelado',
        categoriaId: 'bebidas',
      ),
    ],
  ),
  Categoria(
    id: 'congelados',
    nome: 'Congelados',
    produtos: [
      Produto(
        id: 'congelados-sorvete',
        nome: 'Sorvete',
        categoriaId: 'congelados',
      ),
      Produto(id: 'congelados-pizza', nome: 'Pizza', categoriaId: 'congelados'),
      Produto(
        id: 'congelados-lasanha',
        nome: 'Lasanha',
        categoriaId: 'congelados',
      ),
      Produto(
        id: 'congelados-batata-frita',
        nome: 'Batata frita',
        categoriaId: 'congelados',
      ),
      Produto(
        id: 'congelados-hamburguer',
        nome: 'Hambúrguer',
        categoriaId: 'congelados',
      ),
      Produto(
        id: 'congelados-legumes',
        nome: 'Legumes',
        categoriaId: 'congelados',
      ),
    ],
  ),
  Categoria(
    id: 'limpeza',
    nome: 'Limpeza',
    produtos: [
      Produto(
        id: 'limpeza-detergente',
        nome: 'Detergente',
        categoriaId: 'limpeza',
      ),
      Produto(
        id: 'limpeza-sabao-em-po',
        nome: 'Sabão em pó',
        categoriaId: 'limpeza',
      ),
      Produto(
        id: 'limpeza-desinfetante',
        nome: 'Desinfetante',
        categoriaId: 'limpeza',
      ),
      Produto(id: 'limpeza-multiuso', nome: 'Multiuso', categoriaId: 'limpeza'),
      Produto(id: 'limpeza-esponja', nome: 'Esponja', categoriaId: 'limpeza'),
      Produto(
        id: 'limpeza-agua-sanitaria',
        nome: 'Água sanitária',
        categoriaId: 'limpeza',
      ),
    ],
  ),
  Categoria(
    id: 'higiene',
    nome: 'Higiene',
    produtos: [
      Produto(
        id: 'higiene-papel-higienico',
        nome: 'Papel higiênico',
        categoriaId: 'higiene',
      ),
      Produto(
        id: 'higiene-creme-dental',
        nome: 'Creme dental',
        categoriaId: 'higiene',
      ),
      Produto(id: 'higiene-sabonete', nome: 'Sabonete', categoriaId: 'higiene'),
      Produto(id: 'higiene-xampu', nome: 'Xampu', categoriaId: 'higiene'),
      Produto(
        id: 'higiene-condicionador',
        nome: 'Condicionador',
        categoriaId: 'higiene',
      ),
      Produto(
        id: 'higiene-desodorante',
        nome: 'Desodorante',
        categoriaId: 'higiene',
      ),
    ],
  ),
  Categoria(
    id: 'pet-shop',
    nome: 'Pet shop',
    produtos: [
      Produto(
        id: 'pet-shop-racao-para-caes',
        nome: 'Ração para cães',
        categoriaId: 'pet-shop',
      ),
      Produto(
        id: 'pet-shop-racao-para-gatos',
        nome: 'Ração para gatos',
        categoriaId: 'pet-shop',
      ),
      Produto(id: 'pet-shop-petisco', nome: 'Petisco', categoriaId: 'pet-shop'),
      Produto(id: 'pet-shop-sache', nome: 'Sachê', categoriaId: 'pet-shop'),
      Produto(
        id: 'pet-shop-areia-para-gatos',
        nome: 'Areia para gatos',
        categoriaId: 'pet-shop',
      ),
      Produto(
        id: 'pet-shop-xampu-pet',
        nome: 'Xampu pet',
        categoriaId: 'pet-shop',
      ),
    ],
  ),
  Categoria(
    id: 'bebe',
    nome: 'Bebê',
    produtos: [
      Produto(id: 'bebe-fralda', nome: 'Fralda', categoriaId: 'bebe'),
      Produto(
        id: 'bebe-lenco-umedecido',
        nome: 'Lenço umedecido',
        categoriaId: 'bebe',
      ),
      Produto(
        id: 'bebe-formula-infantil',
        nome: 'Fórmula infantil',
        categoriaId: 'bebe',
      ),
      Produto(id: 'bebe-papinha', nome: 'Papinha', categoriaId: 'bebe'),
      Produto(id: 'bebe-mamadeira', nome: 'Mamadeira', categoriaId: 'bebe'),
      Produto(id: 'bebe-pomada', nome: 'Pomada', categoriaId: 'bebe'),
    ],
  ),
  Categoria(
    id: 'casa-e-cozinha',
    nome: 'Casa e cozinha',
    produtos: [
      Produto(
        id: 'casa-e-cozinha-panela',
        nome: 'Panela',
        categoriaId: 'casa-e-cozinha',
      ),
      Produto(
        id: 'casa-e-cozinha-lampada',
        nome: 'Lâmpada',
        categoriaId: 'casa-e-cozinha',
      ),
      Produto(
        id: 'casa-e-cozinha-papel-aluminio',
        nome: 'Papel alumínio',
        categoriaId: 'casa-e-cozinha',
      ),
      Produto(
        id: 'casa-e-cozinha-guardanapo',
        nome: 'Guardanapo',
        categoriaId: 'casa-e-cozinha',
      ),
      Produto(
        id: 'casa-e-cozinha-saco-de-lixo',
        nome: 'Saco de lixo',
        categoriaId: 'casa-e-cozinha',
      ),
      Produto(
        id: 'casa-e-cozinha-pilha',
        nome: 'Pilha',
        categoriaId: 'casa-e-cozinha',
      ),
    ],
  ),
]);
