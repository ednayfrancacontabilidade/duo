/*
 * i18n.js · inglês (padrão) + português brasileiro
 * O texto original em PT-BR fica no HTML e é capturado na carga; aqui só
 * declaramos as traduções em inglês. Códigos, classes e métodos do Moho
 * permanecem em inglês por natureza.
 */
(function () {
  "use strict";

  var STORAGE_KEY = "duo-lang";

  var EN = {
    /* ---------- header / chrome ---------- */
    "skip": "skip to content",
    "nav-aria": "guide sections",
    "menu-open": "Open menu",
    "theme-toggle": "Toggle dark theme",
    "nav-narrativa": "narrative",
    "nav-identidade": "identity",
    "nav-cores": "colors",
    "nav-tipografia": "typography",
    "nav-ilustracao": "illustration",
    "nav-moho": "moho",
    "nav-galeria": "gallery",

    /* ---------- hero ---------- */
    "hero-eyebrow": "<span class='eyebrow-dot'></span>brand guide · version 2.1",
    "hero-title": "the <span class='hero-duo'>duo</span> guide.",
    "hero-sub": "Narrative, identity, colors, typography and illustration — told from the manual's original boards.",
    "hero-cta1": "start with the narrative",
    "hero-cta2": "see all 58 boards",
    "hero-stat1": "original boards",
    "hero-stat2": "brand colors",
    "hero-stat3": "expressive owl",
    "marquee": "<span>feather green · mask green · eel · snow · macaw · bee · cardinal · beetle · humpback · fox · </span><span>feather green · mask green · eel · snow · macaw · bee · cardinal · beetle · humpback · fox · </span>",

    /* ---------- 01 narrative ---------- */
    "s1-index": "01 / narrative",
    "s1-title": "the brand that speaks",
    "s1-lead": "Every word we write is part of duo's story. This section captures the essence of the brand: our mission, our personality and the voice that comes along.",
    "mission-p": "“Our mission is to develop the world's best language education and make it universally accessible.”",
    "mission-cite": "anyone can use duo.",
    "bt-principles": "principles",
    "p1-h": "why",
    "p1-p": "We are here to make language learning accessible to everyone. It used to take private teachers, textbooks and a lot of money. Then duo opened that door. Now all you need is a screen, an internet connection and a few minutes a day. Language learning belongs to everyone.",
    "p2-h": "what",
    "p2-p": "The taxi driver in Brazil who landed his dream job abroad? The girl from Brooklyn learning Mandarin so she can talk to her grandmother? The businessperson who just wants to say “croissant” correctly in Paris? duo makes all of that possible every day. We are everyone's favorite way to learn a language.",
    "p3-h": "how",
    "p3-p": "We believe learning a language shouldn't be something to fear, but a fun experience. We combine technology with the power of play to make learning a joy, not a chore. And because duo is free, it is truly accessible to everyone.",
    "bt-personality": "brand personality",
    "bt-personality-note": "how we want the world to see us",
    "trait1-h": "inspiring",
    "trait1-p": "With duo, anything is possible. Every new word expands your horizons.",
    "trait2-h": "inclusive",
    "trait2-p": "Everyone is welcome to learn, because language learning belongs to everyone. Our doors are open. Free, forever.",
    "trait3-h": "can-do",
    "trait3-p": "Our goal is to support our learners and help them make progress. Learn a language? It's not an impossible dream. It's within reach.",
    "trait4-h": "curious",
    "trait4-p": "Knowing a little of another language makes life better: more interesting, more cosmopolitan and full of possibilities.",
    "trait5-h": "peculiar",
    "trait5-p": "We make learning the fundamentals of language fun. With an animated cast and delightfully quirky sentences, duo is never boring.",
    "bt-voice": "voice qualities",
    "bt-voice-note": "four qualities that come through in what we say and how we say it",
    "voice1-h": "expressive",
    "voice1-p": "We use simple words and sentences to convey deep feelings.",
    "voice2-h": "playful",
    "voice2-p": "We bring creativity to the conversation.",
    "voice3-h": "welcoming",
    "voice3-p": "Whoever you are, we are your biggest fans.",
    "voice4-h": "worldly",
    "voice4-p": "We are interested and well informed, with a broad view of the world.",
    "duois-yes-h": "duo is",
    "duois-yes-1": "helpful, motivating, organized",
    "duois-yes-2": "reliable and dedicated",
    "duois-yes-3": "persistent and positive",
    "duois-yes-4": "emotional (reactions, expressions, faces)",
    "duois-yes-5": "a little awkward",
    "duois-no-h": "duo is not",
    "duois-no-1": "negative or threatening",
    "duois-no-2": "nervous or aggressive",
    "duois-no-3": "belligerent or violent",
    "duois-no-4": "extremely scary",
    "notif1-tag": "in notifications, like this",
    "notif1-p": "Hi! I miss you. Do you want to practice your French today? Need a break? Your French lessons won't do themselves.",
    "notif2-tag": "and not like this",
    "notif2-p": "These notifications don't seem to be working. Do you still like me?",
    "bt-prints": "in the boards",
    "pc001": "<strong>001</strong>cover · writing",
    "pc002": "<strong>002</strong>principles",
    "pc004": "<strong>004</strong>personality",
    "pc006": "<strong>006</strong>duo is / is not",

    /* ---------- 02 identity ---------- */
    "s2-index": "02 / identity",
    "s2-title": "logos",
    "s2-lead": "The way we write our name and use our symbols is the closest thing we have to a signature. Tiny on a screen or huge in an airport, it has to make us found and recognized.",
    "id-logo-h": "logotype",
    "id-logo-p1": "Our typographic signature uses custom letterforms inspired by the curves and shapes of our famous mascot, Duo. Look closely and you'll see the stroke of the “g” mirrors Duo's expressive eyebrows.",
    "id-logo-p2": "The logotype can be used in one of three colors: <strong>feather green</strong>, <strong>white</strong> or <strong>gray</strong>.",
    "bt-prints-id": "logotype · lockup · icon",
    "pc008": "<strong>008</strong>logos",
    "pc009": "<strong>009</strong>logotype",
    "pc010": "<strong>010</strong>lockup with Duo",
    "pc011": "<strong>011</strong>icon and avatars",

    /* ---------- 03 colors ---------- */
    "s3-index": "03 / colors",
    "s3-title": "the brand palette",
    "s3-lead": "Our main colors are inspired directly by our mascot, Duo. Click any sample to copy its code.",
    "bt-primary": "primary colors",
    "bt-primary-note": "the usual hierarchy of use",
    "copy": "copy",
    "c-green": "feather green",
    "c-green-desc": "1 · the main brand color. When in doubt, go green!",
    "c-mask": "mask green",
    "c-mask-desc": "2 · secondary color behind which Duo can be placed.",
    "c-eel": "eel",
    "c-eel-desc": "3 · commonly used in typography.",
    "c-snow": "snow",
    "c-snow-desc": "4 · our main background color.",
    "bt-secondary": "secondary colors",
    "bt-secondary-note": "touches of joy for interface and illustration",
    "secondary-note": "We use a range of vibrant, bold secondary colors to add touches of joy to the interface and illustrations. They can also fill whole pages as backgrounds.",
    "c-blue": "macaw",
    "c-yellow": "bee",
    "c-red": "cardinal",
    "c-purple": "beetle",
    "c-navy": "humpback",
    "c-orange": "fox",
    "rule-color-h": "lots of color",
    "rule-color-p": "Limit your illustration to a few colors. Too many colors can hurt legibility when the object is scaled down small.",
    "pc012": "<strong>012</strong>primary colors",
    "pc013": "<strong>013</strong>secondary colors",

    /* ---------- 04 typography ---------- */
    "s4-index": "04 / typography",
    "s4-title": "bold feather",
    "s4-lead": "Feather Bold is the font we use for headlines, when we want to draw attention and stand out. It is exclusive to the brand, so let's make sure we use it with elegance.",
    "spec-note": "file: feather-bold.ttf",
    "te1-label": "headlines",
    "te2-label": "sentences that include duo",
    "te3-label": "left-aligned lists",
    "tr-h": "usage rules",
    "tr1": "Use Feather Bold for large, concise headlines, left-aligned lists and sentences that end with “duo”.",
    "tr2": "Line height between <strong>100% and 110%</strong>. Above 80 pt (print) or 80 px (screen), you may tighten it as the size grows.",
    "tr3": "Letter spacing <strong>-20</strong>; optical kerning.",
    "tr4": "Never go below <strong>30 pt</strong> in print or <strong>30 px</strong> on screen.",
    "tr5": "Avoid long sentences: over 10 words, use running text (DIN Next Rounded) instead.",
    "tr6": "Always lowercase, never all caps. Capitals only for names of people and places.",
    "tr7": "Always left-aligned. Never fully justify text.",
    "tp-label": "play with the size",
    "tp-placeholder": "type your text…",
    "tp-presets-aria": "preset sizes",
    "tp14": "caption <span>14</span>",
    "tp18": "support <span>18</span>",
    "tp24": "body <span>24</span>",
    "tp30": "minimum <span>30</span>",
    "tp36": "subtitle <span>36</span>",
    "tp48": "title <span>48</span>",
    "tp60": "headline <span>60</span>",
    "tp72": "display <span>72</span>",
    "tp96": "hero <span>96</span>",
    "tp120": "poster <span>120</span>",
    "tp144": "billboard <span>144</span>",
    "tp-slider-aria": "Text size in pixels",
    "tp-note": "Bold Feather wants 30 px or more for headlines. Below that, use it for support text only.",
    "pc014": "<strong>014</strong>bold feather",
    "pc015": "<strong>015</strong>type usage",

    /* ---------- 05 illustration ---------- */
    "div-overline": "illustration",
    "div-title": "characters",
    "div-text": "duo's characters are relatively simple to create, but our goal is always to make them more than the sum of their parts. These guidelines help you build those parts, put them together and give rise to something exclusively duo.",
    "s5-index": "05 / illustration",
    "s5-title": "Duo anatomy",
    "s5-lead": "An expressive owl, made of simple shapes. These are the mascot's construction rules, straight from the manual.",
    "an1-h": "ears",
    "an1-p": "The ears are the most iconic feature. The anchor point is the top center: dragging side to side gives the illusion of a head turn. Don't slide too far — it creates an artificial pinch.",
    "an2-h": "wings",
    "an2-p": "When placed over or behind the body, no extra color is needed. If in front, keep the same language of shapes.",
    "an3-h": "feet",
    "an3-p": "They can separate from the body in motion, bend, stretch and wiggle. If Duo walked on sand, his footprints would be perfect circles.",
    "an4-h": "joints",
    "an4-p": "He can bend at the waist, elbows and wrists. To bend the waist, use a rounded rectangle overlaid on the body instead of editing the current shape.",
    "an5-h": "arms and hands",
    "an5-p": "Keep hands as abstract as possible, representing them as circles most of the time. If you must show fingers, show only the minimum the pose needs.",
    "an6-h": "hair",
    "an6-p": "Always include some hair above the ear. When adding facial hair, keep the nose the same color as the skin — it avoids busy strokes and muddy colors.",
    "bt-facekit": "face kit",
    "bt-facekit-note": "the pieces every character is made of",
    "fk1-h": "eyes",
    "fk1-p": "Five main styles: round, cups, almond, linear and dots. Others can be explored as long as they are geometric. <strong>No ovals!</strong> The dots style is recommended only for characters always shown small.",
    "fk1-note": "Emotions: dilate or contract the pupil, suggest tears with a glint in the eyes or lower the eyelids.",
    "fk2-h": "nose",
    "fk2-p": "The nose is made of <strong>1 to 2 rounded rectangles</strong>. Its size is up to you and the character. When coloring, the color must be as saturated as it is dark. In profile, use the base skin tone.",
    "fk2-note": "Angles: at three-quarters, the right side of the nose leans outward while the left side becomes a vertical line.",
    "fk3-h": "mouths",
    "fk3-p": "The mouth is expressive and the least geometric shape in the style. Most tend to be one-sided: asymmetry is more realistic and brings more emotion.",
    "fk3-note": "No limits: the mouth can go past the edge of the face for extreme emotions. Teeth and tongue always centered.",
    "fk4-h": "hair &amp; body",
    "fk4-p": "Hair: simple but interesting. If possible, build it from <strong>just one or two large shapes</strong>.",
    "fk4-note": "Body: head and body are usually made of 1 to 2 basic shapes each. Shoulders: hide the arm joint behind the torso and avoid too many shapes.",
    "care-h": "handle with care",
    "care1": "Include hair above the ear — without it, it looks like a bad haircut.",
    "care2": "Keep the nose the same color as the skin when adding facial hair.",
    "care3": "Pupils inside the eyes, offset from the center.",
    "care4": "Wings over the body: no extra color.",
    "care5": "Feet can separate, bend and stretch in motion.",
    "dont-h": "please, don't...",
    "dont1": "Use small glasses: they hide the emotion in the eyes.",
    "dont2": "Center the pupils vertically inside the eye.",
    "dont3": "Use shapes other than a fully rounded “pill” for the eyes.",
    "dont4": "Show Duo's fingers, or use more than 4 fingers.",
    "dont5": "Detach the hand from the arm or shorten the forearm.",
    "dont6": "Place the eyes too close to the top of the curved head: they seem to float as it turns.",
    "bt-prints-char": "characters, anatomy and cast",
    "pc033": "<strong>033</strong>opener · characters",
    "pc034": "<strong>034</strong>body types",
    "pc037": "<strong>037</strong>eyes",
    "pc043": "<strong>043</strong>mouths",
    "pc046": "<strong>046</strong>hair · handle with care",
    "pc050": "<strong>050</strong>Duo illustration",
    "pc051": "<strong>051</strong>perspective",
    "pc057": "<strong>057</strong>character cast",
    "svg-h": "SVG characters · under review",
    "svg-p": "The vector recreations of the mascot and cast are stored in <code>assets/svg/</code>. They leave the showcase until we rethink how to display them — v3.0 brings SVGs closer to the original drawings.",

    /* ---------- 06 moho ---------- */
    "s6-index": "06 / moho pro",
    "s6-title": "scripting in moho pro",
    "s6-lead": "Complete Lua scripting documentation for Moho Pro, now inside this repo: LM, LM.GUI and MOHO modules, 91 classes, 1,346 methods and ready-to-copy snippets.",
    "moho-h": "all of mohoscripting.com, preserved",
    "moho-p1": "The full mirror of the documentation site lives in <code>moho/</code>: introduction, script structure, conventions, channel codes, classes, methods, modules, snippets, topics and Moho versions.",
    "moho-p2": "The duo hub adds a searchable catalog over that material.",
    "moho-cta1": "explore the catalog",
    "moho-cta2": "open the original docs",

    /* ---------- 07 gallery ---------- */
    "s7-index": "07 / gallery",
    "s7-title": "the original boards",
    "s7-lead": "The 58 pages that gave origin to this guide, preserved in full. Click to enlarge and browse with the keyboard arrows.",

    /* ---------- footer / lightbox ---------- */
    "footer-note": "design guide · made with Feather Bold<br>and a healthy amount of color.",
    "footer-nav-aria": "footer links",
    "footer-top": "back to top ↑",
    "footer-moho": "moho pro",
    "footer-prints": "original prints",
    "footer-repo": "repository",
    "footer-fine": "© 2026 duo · living guide: colors, shapes and characters may change. inspired by the Duolingo brand manual; Feather Bold typeface.",
    "lb-aria": "Board viewer",
    "lb-close": "Close",
    "lb-prev": "Previous board",
    "lb-next": "Next board",

    /* ---------- moho hub ---------- */
    "mh-eyebrow": "<span class='eyebrow-dot'></span>documentation · moho pro",
    "mh-title": "scripting in <span class='hero-duo'>moho</span>.",
    "mh-sub": "All of mohoscripting.com now lives inside the duo repo: the three modules, 91 classes, 1,346 methods and code snippets, with a searchable catalog.",
    "mh-cta1": "explore the catalog",
    "mh-cta2": "open the original docs",
    "mh-stat1": "classes",
    "mh-stat2": "methods",
    "mh-stat3": "snippets",
    "mh-stat4": "moho versions",
    "mh-code-foot": "structure based on <a href='moho/script_structure.html'>script_structure</a> · functions Moho looks for",
    "mh-marquee": "<span>lm · lm.gui · moho · classes · methods · snippets · channels · versions · lm · lm.gui · moho · classes · methods · snippets · channels · versions · </span><span>lm · lm.gui · moho · classes · methods · snippets · channels · versions · lm · lm.gui · moho · classes · methods · snippets · channels · versions · </span>",
    "mh-mod-index": "01 / the three modules",
    "mh-mod-title": "lm · lm.gui · moho",
    "mh-mod-lead": "Moho (Anime Studio)'s scripting interface is split into three modules. Every script can use all of them.",
    "m1-p": "The lowest-level module: very basic objects such as vectors, colors, math, matrices, strings, points and rectangles.",
    "m1-link": "see the LM module →",
    "m2-p": "A user-interface module built on top of Moho's cross-platform library. It is used to build dialogs and custom button interfaces.",
    "m2-link": "see the LM.GUI module →",
    "m3-p": "A direct interface into Moho: the objects and functions in this module create and manipulate layers, vector artwork, bone systems and much more.",
    "m3-link": "see the MOHO module →",
    "mh-lua-h": "lua 5.2 or 5.4?",
    "mh-lua-p": "Moho 14 uses Lua 5.4; earlier versions (12 through 13.5.x) use Lua 5.2. If your script only uses functions that exist unchanged in both, you need no extra care. When declaring Moho objects, always use <code>local</code>: <code>local vec = LM.Vector2:new_local()</code>.",
    "mh-start-index": "02 / start here",
    "mh-start-title": "the documentation map",
    "mh-start-lead": "The essential chapters of the original guide, linked straight to the preserved copy in <code>moho/</code>.",
    "q-intro": "introduction",
    "q-intro-sub": "what scripting in Moho is, in Lua",
    "q-structure": "script structure",
    "q-structure-sub": "the functions Moho looks for",
    "q-conventions": "conventions",
    "q-conventions-sub": "how to write readable code",
    "q-channels": "channel codes",
    "q-channels-sub": "channel constants and layer types",
    "q-lm": "LM utilities",
    "q-lm-sub": "ready-made helper functions",
    "q-snippets": "code snippets",
    "q-snippets-sub": "pieces ready to copy",
    "q-constructor": "script constructor",
    "q-constructor-sub": "build your script's Lua on screen",
    "mh-cat-index": "03 / catalog",
    "mh-cat-title": "search the documentation",
    "mh-cat-lead": "Filter classes, methods and snippets. Each link opens the original page preserved inside <code>moho/</code>.",
    "mh-search-label": "Search the Moho documentation",
    "mh-search-placeholder": "search class, method or snippet…",
    "ct-classes": "classes",
    "ct-methods": "methods",
    "ct-snippets": "snippets",
    "ct-modules": "modules",
    "ct-tags": "topics",
    "ct-versions": "moho versions",
    "mh-docs-index": "04 / full docs",
    "mh-docs-title": "the original site, entire, offline",
    "mh-docs-p": "The complete mirror of mohoscripting.com is preserved in <code>moho/</code>: navigation, styles, images and every page of classes, methods, modules, snippets, topics and versions. It works straight from the repo, no internet needed.",
    "mh-docs-cta": "open the documentation →",
    "fl-guide": "back to the guide",
    "fl-docs": "moho docs",
    "footer-fine-moho": "© 2026 duo · Moho Pro scripting documentation preserved from mohoscripting.com (Stan Zuliy) · Feather Bold typeface.",

    /* ---------- scripts da comunidade ---------- */
    "msp-eyebrow": "<span class='eyebrow-dot'></span>community scripts · moho pro",
    "msp-title": "the <span class='hero-duo'>script</span> collection.",
    "msp-lead": "The whole Moho Pro community script archive, extracted from the original .zip files and preserved in the repo: tools, menus, layer scripts, utilities, icons and resources.",
    "msp-cta1": "search the catalog",
    "msp-cta2": "open the moho hub",
    "msp-stat1": "scripts",
    "msp-stat2": "authors / prefixes",
    "msp-stat3": "lua files",
    "msp-stat4": "megabytes",
    "msp-marquee": "<span>ae · sz · ss · lk · mr · hs · am · cz · mp · anm · dv · gh · tk · wp · lm · lf · fo · kr · vm · chz · mo · ms · ae · sz · ss · lk · mr · hs · am · cz · mp · </span><span>ae · sz · ss · lk · mr · hs · am · cz · mp · anm · dv · gh · tk · wp · lm · lf · fo · kr · vm · chz · mo · ms · ae · sz · ss · lk · mr · hs · am · cz · mp · </span>",
    "msp-index": "02 / catalog",
    "msp-h2": "every script, one by one",
    "msp-h2-lead": "Filter by author/prefix or search by name and functionality. Each card links to the code on GitHub and to the main script.",
    "msp-search-label": "Search scripts",
    "msp-search-placeholder": "search script, author or feature…",
    "msp-chips-aria": "Filter by prefix",
    "msp-empty": "no script matches this filter.",
    "msp-note-h": "what is inside",
    "msp-note-p": "Each folder preserves the original .zip structure: <code>tool/</code>, <code>menu/</code>, <code>utility/</code>, <code>ScriptResources/</code> and so on. Scripts are mostly Lua, with PNG icons and helper libraries. Check each author's license/comments before reusing code.",
    "msp-fine": "© 2026 duo · community scripts preserved from mohoscripts.com · check each author's credits in the code.",
    "pk-index": "01 / ready-made packs",
    "pk-h2": "mass installation",
    "pk-lead": "Packs already arranged in Moho's scripts folder structure: download, extract over your scripts folder and restart Moho.",
    "pk-full": "complete pack",
    "pk-full-sub": "all 207 scripts · 887 files",
    "pk-author": "author pack",
    "pk-install-h": "how to install",
    "pk-install-1": "Close Moho and back up the scripts folder.",
    "pk-install-2": "Find Moho's Custom Content folder and, inside it, <code>Moho Pro/scripts</code>.",
    "pk-install-3": "Extract the .zip into it, merging tool/, menu/, utility/ and ScriptResources/.",
    "pk-install-4": "Open Moho or press <strong>Ctrl+Alt+Shift+L</strong> to reload scripts and brushes.",
    "pk-install-5": "Layer scripts (extras/): in the layer settings, check “Embedded Script” and select the .lua.",
    "pk-uninstall-h": "how to uninstall",
    "pk-uninstall-1": "Delete the script's .lua from tool/, menu/ or utility/.",
    "pk-uninstall-2": "Delete the same-named .png icons/cursors.",
    "pk-uninstall-3": "Delete the matching resources in ScriptResources/.",
    "pk-uninstall-4": "Press Ctrl+Alt+Shift+L or restart Moho.",
    "fl-hub": "moho hub",
    "q-scripts": "community scripts",
    "q-scripts-sub": "207 scripts ready to study",
    "moho-cta3": "community scripts"
  };

  /* ---------- dicionário de strings dinâmicas ---------- */
  var DYNAMIC = {
    en: {
      board: "board", of: "of", copied: " copied!",
      boardAlt: "Board {n} from the original guide",
      boardAltBig: "Board {n} from the original guide, enlarged",
      openBoard: "Open board {n}",
      menuOpen: "Open menu", menuClose: "Close menu",
      methods: "methods", inWord: "in",
      results: "{n} results", result: "{n} result",
      filesWord: "files", codeOnGithub: "code on github ↗", openLua: "open .lua", allWord: "all"
    },
    pt: {
      board: "prancha", of: "de", copied: " copiado!",
      boardAlt: "Prancha {n} do guia original",
      boardAltBig: "Prancha {n} do guia original, ampliada",
      openBoard: "Ampliar prancha {n}",
      menuOpen: "Abrir menu", menuClose: "Fechar menu",
      methods: "métodos", inWord: "em",
      results: "{n} resultados", result: "{n} resultado",
      filesWord: "arquivos", codeOnGithub: "código no github ↗", openLua: "abrir .lua", allWord: "todos"
    }
  };

  var originals = {};
  var originalsAttr = {};
  var lang = "en";

  function currentLang() {
    return lang;
  }

  function t(key, vars) {
    var dict = DYNAMIC[lang] || DYNAMIC.en;
    var value = dict[key] != null ? dict[key] : key;
    return value.replace(/\{(\w+)\}/g, function (match, name) {
      return vars && vars[name] != null ? vars[name] : match;
    });
  }

  function capture() {
    document.querySelectorAll("[data-i18n]").forEach(function (el) {
      originals[el.getAttribute("data-i18n")] = el.innerHTML;
    });
    document.querySelectorAll("[data-i18n-attr]").forEach(function (el) {
      el.getAttribute("data-i18n-attr").split(";").forEach(function (pair) {
        var parts = pair.split(":");
        var attr = (parts[0] || "").trim();
        var key = (parts[1] || "").trim();
        if (attr && key) originalsAttr[attr + "::" + key] = el.getAttribute(attr) || "";
      });
    });
  }

  function localizePrints() {
    document.querySelectorAll("[data-print] img").forEach(function (img) {
      var holder = img.closest("[data-print]");
      var n = holder ? holder.getAttribute("data-print") : "";
      if (!n) return;
      if (img.dataset.altPt == null) img.dataset.altPt = img.getAttribute("alt") || "";
      img.setAttribute("alt", lang === "en" ? t("boardAlt", { n: n }) : img.dataset.altPt);
    });
  }

  function apply(newLang) {
    lang = newLang === "pt" ? "pt" : "en";
    document.documentElement.lang = lang === "pt" ? "pt-BR" : "en";

    document.querySelectorAll("[data-i18n]").forEach(function (el) {
      var key = el.getAttribute("data-i18n");
      if (lang === "en" && EN[key] != null) {
        el.innerHTML = EN[key];
      } else if (originals[key] != null) {
        el.innerHTML = originals[key];
      }
    });

    document.querySelectorAll("[data-i18n-attr]").forEach(function (el) {
      el.getAttribute("data-i18n-attr").split(";").forEach(function (pair) {
        var parts = pair.split(":");
        var attr = (parts[0] || "").trim();
        var key = (parts[1] || "").trim();
        var original = originalsAttr[attr + "::" + key];
        if (!attr || !key) return;
        el.setAttribute(attr, lang === "en" && EN[key] != null ? EN[key] : (original != null ? original : ""));
      });
    });

    document.querySelectorAll("[data-lang-btn]").forEach(function (btn) {
      var active = btn.getAttribute("data-lang-btn") === lang;
      btn.classList.toggle("is-active", active);
      btn.setAttribute("aria-pressed", String(active));
    });

    localizePrints();
    document.dispatchEvent(new CustomEvent("duo:lang", { detail: { lang: lang } }));
    document.documentElement.removeAttribute("data-lang-pending");
    try { localStorage.setItem(STORAGE_KEY, lang); } catch (err) { /* modo privado */ }
  }

  function init() {
    capture();
    var stored = null;
    try { stored = localStorage.getItem(STORAGE_KEY); } catch (err) { stored = null; }
    apply(stored === "pt" ? "pt" : "en");

    document.addEventListener("click", function (event) {
      var btn = event.target.closest("[data-lang-btn]");
      if (!btn) return;
      apply(btn.getAttribute("data-lang-btn"));
    });
  }

  window.DuoI18n = {
    t: t,
    lang: currentLang,
    apply: apply,
    refresh: localizePrints,
    has: function (key) { return EN[key] != null; }
  };

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})();
