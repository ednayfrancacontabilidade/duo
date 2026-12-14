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
| Moho Pro | hub de scripting com catálogo pesquisável: 91 classes, 1.346 métodos, 11 snippets e os docs originais em `moho/` |
| Galeria | as 58 pranchas originais com lightbox |

## Personagens em SVG

- `duo-corpo.svg` · o mascote de corpo inteiro
- `duo-rosto.svg` · avatar do Duo
- `duo-feliz / surpreso / triste / bravo / amor / sono .svg` · expressões
- `personagem-01 … 08.svg` · elenco de apoio
- `flor.svg` · forma-assinatura da marca
- `favicon.svg` · ícone do site

## Scripting no Moho Pro

- `moho.html` — hub no estilo do guia: os três módulos (LM, LM.GUI, MOHO), exemplo de script em Lua e catálogo pesquisável de classes, métodos, snippets, temas e versões.
- `moho/` — espelho completo do mohoscripting.com (documentação não oficial de scripting do Moho, por Stan Zuliy), preservado offline com links relativos.
- `moho/new_script.html` — o construtor de scripts agora funciona offline: a geração de Lua foi reimplementada em `script_constructor_module/js/duo_generate.js` (validada contra o servidor original, saída idêntica) e o preview/download em `duo_constructor.js`.
- Dados do catálogo gerados em `js/moho-data.js`; interação em `js/moho.js`.

## Estrutura

```
.
├── index.html            # guia de design (página única)
├── moho.html             # hub de scripting do Moho Pro
├── css/styles.css        # tokens e estilos
├── js/script.js          # galeria, lightbox, copiar cores, slider, nav
├── js/moho-data.js       # catálogo do Moho (gerado do espelho)
├── js/moho.js            # renderização + busca do catálogo
├── moho/                 # espelho de mohoscripting.com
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
