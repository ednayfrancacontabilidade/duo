# duo · guia de design

Guia de design online do **duo**, feito a partir dos 58 prints originais do manual e publicado com GitHub Pages.

**🔗 https://ednayfrancacontabilidade.github.io/duo/**

## O que tem aqui

| Seção | Conteúdo |
| --- | --- |
| Cores | 13 tons extraídos dos prints originais + combinações sugeridas |
| Tipografia | Espécime da **Feather Bold**, alfabeto completo, escala e slider interativo |
| Formas | Flor, faísca, onda, rabisco, anel, meia-lua, zigzag e pontilhado em SVG |
| Personagens | 8 personagens em SVG com download liberado |
| Exemplos | Post, pôster, componentes de interface e card montados |
| Galeria | As 58 pranchas originais com lightbox |

## Estrutura

```
.
├── index.html            # página única do guia
├── css/styles.css        # estilos e tokens de design
├── js/script.js          # galeria, lightbox, copiar cores, slider
└── assets
    ├── fonts/feather-bold.ttf
    ├── prints/001.png … 058.png
    └── svg/*.svg          # personagens e favicon
```

## Rodar localmente

```bash
python -m http.server 8000
# abra http://localhost:8000
```

## Fontes e créditos

- **Tipografia:** Feather Bold (`assets/fonts/feather-bold.ttf`), fornecida na pasta `fonte` do material original.
- **Pranchas:** prints do guia original preservados em `assets/prints/`.
- **Paleta:** extraída automaticamente das pranchas com análise de cores.

## Deploy

O site é publicado pelo **GitHub Pages** a partir da branch `main`, na raiz do repositório.
