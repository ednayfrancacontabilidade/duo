# Elminho Contaí · guia de marca

Guia de marca online do **Elminho Contaí**, o mascote da EFC (Ednay França Contabilidade) e da EFCIX: um elmo alado dourado, inspirado no capacete de Mercúrio, deus do comércio.

**🔗 https://ednayfrancacontabilidade.github.io/duo/**

## Seções

| Seção | Conteúdo |
| --- | --- |
| Narrativa | missão, princípios (por que / o que / como), personalidade, voz, "o Elminho é / não é", avisos de exemplo e regras de escrita |
| Identidade | lockup com o mascote nas cores permitidas, versão compacta, área de proteção e onde usar |
| Cores | paleta principal (dourado, verde escritório, marrom pupila, creme) e secundária com amostras clicáveis e variáveis CSS |
| Tipografia | Baloo 2 nos títulos e Nunito no texto, com alfabetos, exemplos e regras de uso |
| Ilustração | anatomia do Elminho (cúpula, asas, olhos, sobrancelhas, boca), expressões sugeridas e cuidados |

## Mascote

- `assets/elminho.png` - arquivo original do mascote.
- `assets/elminho-recorte.png` - recorte com as asas, usado no site.
- Não redesenhar, vetorizar por conta própria, recolorir ou deformar.

## Tipografia

- Títulos: **Baloo 2**, peso 700.
- Texto: **Nunito**, pesos 400 e 700.
- Carregadas do Google Fonts no `index.html`.

## Estrutura

```
.
├── index.html            # guia de marca (página única)
├── moho.html             # hub de scripting do Moho Pro
├── moho-scripts.html     # scripts da comunidade
├── css/styles.css        # tokens e estilos
├── js/script.js          # tema, menu, copiar cores e testador de tipo
├── js/moho-data.js       # catálogo do Moho (gerado do espelho)
├── js/moho.js            # renderização + busca do catálogo
├── moho/                 # espelho de mohoscripting.com
├── assets
│   ├── elminho.png
│   ├── elminho-recorte.png
│   └── svg/flor.svg
```

## Backup

A versão anterior do guia está guardada **fora do site publicado**, na tag `backup-guia-duo-2026-12-14` e na branch `backup/guia-duo-2026-12-14`. O GitHub Pages serve todos os arquivos da branch `main` (o repositório usa `.nojekyll`), então uma pasta de backup na raiz ficaria acessível pelo endereço do site - por isso o backup fica nas branches, inacessível ao público.

## Scripting no Moho Pro

- `moho.html` — hub no estilo do guia: os três módulos (LM, LM.GUI, MOHO), exemplo de script em Lua e catálogo pesquisável de classes, métodos, snippets, temas e versões.
- `moho/` — espelho completo do mohoscripting.com (documentação não oficial de scripting do Moho, por Stan Zuliy), preservado offline com links relativos.
- `moho/new_script.html` — o construtor de scripts funciona offline: a geração de Lua foi reimplementada em `script_constructor_module/js/duo_generate.js` (validada contra o servidor original, saída idêntica) e o preview/download em `duo_constructor.js`.

## Rodar localmente

```bash
python -m http.server 8000
# abra http://localhost:8000
```

## Deploy

Publicado pelo **GitHub Pages** a partir da branch `main`, na raiz do repositório.

## Créditos

- Mascote **Elminho Contaí**, arte da Ednay França Contabilidade.
- Hub de scripting do Moho baseado no espelho de mohoscripting.com, por Stan Zuliy.
