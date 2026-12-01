> Source of truth for the visual language of **Crema**, the coffee brand of Brew. It started as the "Halo" style guide (Claude Design); the brand was renamed Crema in December 2026. Lowercase `halo` below is the white ring (`color/halo`), not the brand.

# Crema

Halo es una guía de estilo UI suave, mínima y cuidada. Todo se construye con tres gestos: **radios grandes que encajan entre sí**, **aire generoso** y **un marco blanco (el halo) que recorta cada card sobre un fondo greige**. El color casi no existe: neutros cálidos, una masa espresso y un hilo terracota.

*(Reference moodboard lives in the Halo style guide artifact.)*

## Principios

1. **Suave antes que plano.** Nada tiene esquinas vivas ni bordes oscuros. Las superficies se separan por luz (`halo`, `shadow-float`), no por líneas.
2. **Esquinas continuas, como iOS.** Todas las superficies usan la esquina continua de Apple (squircle): la curva arranca antes y se funde con el lado, sin el "codo" del arco circular. Los controles son cápsulas.
3. **Las formas encajan.** La imagen va pegada al marco blanco, sin hueco, y comparte su curva interior. Un radio interior nunca se elige a ojo.
4. **El aire es contenido.** Si dudas, más espacio.
5. **Un solo acento.** `signal` aparece como mucho una vez por vista, y nunca como relleno.

## Esquinas iOS

Un `border-radius` de CSS es un arco de círculo: la curvatura salta de golpe de 0 a 1/r en el punto de tangencia y se ve un codo. La esquina continua de iOS empieza a **1.53 × r** del vértice y la curvatura crece de forma gradual, así que se lee más blanda con el mismo radio.

- **Web:** `Halo.Squircle` (o `Halo.squirclePath(w, h, r)`) recorta con `clip-path: path()` usando la curva de `UIBezierPath` con esquinas continuas, y se recalcula al cambiar de tamaño. Sin JS cae a `border-radius` normal.
- **Sombras:** como `clip-path` corta el `box-shadow`, la sombra se aplica en el contenedor con `filter: drop-shadow(var(--shadow-float))`, que sigue el squircle.
- **Figma:** corner smoothing **60 % (iOS)** con los mismos radios.
- **Cápsulas:** botones, chips y campos son `Capsule()`: semicírculo exacto (`radius-capsule`), igual que en iOS.

## La regla del encaje

> radio interior = radio exterior − grosor que los separa

| Capa | Cuenta | Radio |
| --- | --- | --- |
| Marco blanco (halo) | — | `radius-card` **48** |
| Interior de la card | 48 − `stroke-halo` 6 | `radius-inner` **42** |
| Media, pegada al marco | misma curva que el interior | `radius-inner` **42** |
| Superficies anidadas sueltas | — | `radius-media` **32** |
| Botón, chip, campo | altura ÷ 2 | `radius-capsule` |

La card son tres squircles concéntricos: marco blanco → interior gris → imagen. La imagen toca el marco por arriba y por los lados; el gris de `surface` solo aparece debajo, en la zona de texto. Si cambias `radius-card`, `radius-inner` se recalcula restando 6.

## Negro o marrón

En Cream conviven los dos, cada uno en su sitio:

- **Texto → casi negro cálido** (`ink` = `sand-900` #2A2621). El texto necesita máxima nitidez. Un marrón claramente marrón en párrafos se lee sucio y pierde contraste.
- **Masas → espresso** (`obsidian` = `espresso-900` #261F1A). En bloques grandes (botón ink, chip ink, objetos) el negro puro corta el greige como un agujero. El espresso se integra en la paleta y sigue dando 10:1 contra el fondo y 14:1 con texto `on-obsidian`.
- **Nunca #000.** Ni en sombras: la sombra de Cream es marrón translúcido.

En Light se mantiene el negro neutro (#141414), porque ahí la paleta es gris.

## Gamas cromáticas

Primitivos con los mismos valores en ambos temas. Los tokens semánticos (`canvas`, `ink`, `danger-ink`…) apuntan a ellos; en los componentes usa siempre el semántico, no el primitivo.

| Gama | Uso | Tonos clave |
| --- | --- | --- |
| **sand** 50–950 | Neutros cálidos, la base de Cream | 50 halo · 200 surface · 300 canvas (#D4D1CB) · 600 bordes · 700 texto terciario · 900 texto |
| **espresso** 500–900 | Masas oscuras | 900 obsidian |
| **terracotta** 50–900 | Acento y error | 500 signal · 100/700 danger |
| **ochre** 50–900 | Aviso | 100/700 warning |
| **sage** 50–900 | Éxito | 100/700 success |
| **mist** 50–900 | Información | 100/700 info |
| **clay** 50–900 | Acento decorativo y gráficos, sin significado de estado | 300–600 |

Todas las gamas comparten saturación baja y temperatura cálida para que convivan con el greige sin chirriar. Los colores de estado siguen siempre la pareja `*-soft` (100) de fondo y `*-ink` (700) de texto, AA en ambos temas (≥5:1). El rojo de error nunca va solo: siempre con icono o texto.

## Fundamentos visuales

**Temas.** Dos temas con los mismos nombres de token: **Cream** (por defecto; greige cálido, `canvas` #D4D1CB) y **Light** (gris niebla, `canvas` #E9E9E9). En Cream todo se calienta un poco: el halo es un blanco hueso (#FAF8F4) en vez de blanco puro, el negro tira a café (#201D19), el rojo se vuelve más terracota y la sombra lleva un tinte marrón en vez de negro. La estructura, los radios y el espaciado no cambian.

**Color.** `canvas` es el suelo; `surface` es la card, un paso más clara; `halo` (blanco) es el trazo y los controles. El texto va en `ink`, `ink-muted` o `ink-subtle`; los tres pasan AA en cualquier fondo del sistema. `obsidian` es el único peso oscuro: imágenes, objetos o el botón `ink`. `signal` es una línea de 2px o un punto.

**El halo.** Cada card es un marco blanco de `stroke-halo` (6px) con la imagen encajada dentro, sin hueco. El marco es una capa propia (padding de 6px), no un `border` ni un `box-shadow`, para que su squircle exterior y el interior sean concéntricos.

**Tipografía.** Una familia (Inter, de Google Fonts) en pesos 400 y 500 (700 solo para iconos o cifras). Titulares con tracking negativo (−2 a −3%). El texto dentro de cards es pequeño (`lede` 13/18) y gris: la card la protagoniza la forma, no el copy.

**Sombra.** `shadow-float` es larga, difusa y cae hacia abajo. Una por card. Nunca sombras duras ni de color.

**Movimiento.** Lento y amortiguado: 240–320 ms, `cubic-bezier(.2,.8,.2,1)`. Hover = el elemento sube 1px y gana `shadow-lift`.

**Fotografía.** Objetos de formas blandas, luz natural difusa, fondo liso y paleta corta de neutros cálidos (ver `assets/Photos`). La foto va pegada al marco de la card y hereda su squircle.

**Iconografía.** Trazo de 1.5px, terminaciones redondeadas, en `ink-muted`. No hay set de iconos propio todavía.

## Accesibilidad (WCAG 2.2 AA)

Ambos temas pasan AA. Ratios mínimos sobre `canvas`, `surface` y `halo`:

| Par | Cream | Light | Requisito |
| --- | --- | --- | --- |
| `ink` | 9.9:1 | 14.0:1 | 4.5:1 |
| `ink-muted` | 5.9:1 | 6.1:1 | 4.5:1 |
| `ink-subtle` | 4.8:1 | 5.0:1 | 4.5:1 |
| `on-obsidian` sobre `obsidian` | 14.9:1 | 16.8:1 | 4.5:1 |
| `danger/warning/success/info-ink` sobre fondos y su `*-soft` | ≥5.0:1 | ≥6.1:1 | 4.5:1 |
| `line-control` (borde de campos y botón ghost) | 3.2:1 | 3.4:1 | 3:1 |
| `ink-disabled` sobre `surface-disabled` (desactivados) | 3.6:1 | 3.3:1 | exento, objetivo 3:1 |
| Anillo de foco `focus-ring` | 9.9:1 | 14.0:1 | 3:1 |

- **Foco**: un solo patrón, outline sólido de 2px en `focus-ring` separado 2px. Sigue la forma del control y no depende del fondo. En menús, el ítem enfocado se invierte a `obsidian`.
- Lo que no llega a 3:1 es decorativo a propósito: el halo, la `hairline`, el `ghost` y la sombra. No delimitan nada que haya que identificar para usar la interfaz.
- Los botones soft e ink se identifican por su etiqueta; el ghost y los campos llevan borde `line-control`.
- `signal` nunca va solo: el punto de estado siempre lleva texto al lado.
- Los estados desactivados están exentos, pero aun así se leen: texto `ink-disabled` sobre `surface-disabled`, colores sólidos. **Nunca `opacity` en textos**: el contraste dependería de lo que haya detrás. Mejor aún, evita desactivar y explica qué falta.

## Voz

Frases cortas y tranquilas, sin exclamaciones. Botones con verbo y en minúscula salvo la inicial: "Learn more", "Empezar".

## Uso

Los tokens viven en `tokens.json` (temas Cream, por defecto, y Light; elige con `data-theme="light"` en `<html>`). Los componentes están en `components/bundle.js` como `window.Halo` y necesitan React 18: `Squircle`, `Card`, `Lede`, `Button`, `Menu`, `Chip`, `Field`. Carga Inter desde Google Fonts (lo hace `bundle.css`).
