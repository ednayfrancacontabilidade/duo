# duo · guia de design

Guia de design online do **duo**, construído a partir do levantamento completo das 58 pranchas do manual original (narrativa, identidade, cores, tipografia, ilustração e personagens).

**🔗 https://ednayfrancacontabilidade.github.io/duo/**

## Seções

| Seção | Conteúdo |
| --- | --- |
| Narrativa | missão, princípios (por que / o que / como), personalidade, voz, "duo é / duo não é" e notificações |
| Identidade | logotipo nas três cores permitidas, lockup horizontal com o mascote, ícone e avatares (16 px+) |
| Cores | primárias (verde pena, máscara verde, enguia, neve) e secundárias nomeadas com bichos (arara, abelha, cardeal, besouro, jubarte, raposa) |
| Tipografia | espécime da Feather Bold ("Pena Ousada"), alfabeto completo, exemplos e regras de uso (entrelinha 100–110%, mín. 30 px, sempre minúsculas, à esquerda) |
| Ilustração | anatomia do Duo (coruja expressiva), expressões, kit do rosto (5 estilos de olhos, narizes, bocas, cabelo, corpo), do/don't e o elenco de personagens em SVG |
| Exemplos | post, notificação, componentes de interface e card de mensagem |
| Galeria | as 58 pranchas originais com lightbox |

## Personagens em SVG

- `duo-corpo.svg` · o mascote de corpo inteiro
- `duo-rosto.svg` · avatar do Duo
- `duo-feliz / surpreso / triste / bravo / amor / sono .svg` · expressões
- `personagem-01 … 08.svg` · elenco de apoio
- `flor.svg` · forma-assinatura da marca
- `favicon.svg` · ícone do site

## Estrutura

```
.
├── index.html            # página única do guia
├── css/styles.css        # tokens e estilos
├── js/script.js          # galeria, lightbox, copiar cores, slider, nav
└── assets
    ├── fonts/feather-bold.ttf
    ├── prints/001.png … 058.png
    └── svg/*.svg
```

## Rodar localmente

```bash
python -m http.server 8000
# abra http://localhost:8000
```

## Deploy

Publicado pelo **GitHub Pages** a partir da branch `main`, na raiz do repositório.

## Créditos

- Tipografia **Feather Bold**, fornecida no material original.
- Pranchas preservadas em `assets/prints/`.
- Conteúdo editorial adaptado do manual de marca do Duolingo que deu origem às pranchas.
