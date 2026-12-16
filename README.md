# .hidden Presentation Slides

Build with the bundled fonts:

```sh
typst compile --font-path fonts main.typ
```

To enable Christmas decorations, pass `christmas: true` to the theme:

```typst
#import "theme.typ": hidden-theme

#show: hidden-theme.with(christmas: true)
```

The option defaults to `false`. When enabled, pale blue snowflakes decorate the
left and right edges behind the slide content, including the cover, all `#pause`
frames, and generated bibliography slides. The borders use the transparent assets
from the [reference Christmas presentation](https://docs.google.com/presentation/d/1Cv9lDYRytV3TK_tpb7SphYoGr3_i7zO6ftJagtowLr4/edit).

Combine it with other theme options as needed:

```typst
#show: hidden-theme.with(christmas: true, bibliography: "references.bib")
```

To finish the talk with a personalized message, import `closing-slide` and call it
after your last content slide:

```typst
#import "theme.typ": hidden-theme, cover-slide, closing-slide

#show: hidden-theme.with(christmas: true)

#cover-slide("My talk", author: "Mega")

= Final thoughts

Thanks for listening.

#closing-slide("Thanks for coming")
```

Add an optional subheading with `subtitle`, using the opening slide's pink text
and spacing:

```typst
#closing-slide("Thanks for coming", subtitle: "Questions?")
```

The closing slide uses the opening slide's background, a large red heading, and
the .hidden logo below it, matching the reference presentation. `subtitle` defaults
to `none`. It has no author or slide number, and does not advance the slide counter.
It inherits the theme's `christmas` option, which also adds a Santa hat to the
spider using `assets/christmas/santa-hat.png` from the reference deck.
Pass a string or Typst content for the heading, such as
`#closing-slide[See you next time!]`. When citations are used, the automatically
generated bibliography follows the closing slide, as in the reference deck.

To enable citations, give the theme a BibLaTeX (`.bib`) or Hayagriva
(`.yaml`/`.yml`) bibliography file:

```typst
#import "@preview/touying:0.7.4": pause
#import "theme.typ": hidden-theme

#show: hidden-theme.with(bibliography: "references.bib")

= A sourced slide

Typst is a programmable typesetting system. @typst

#pause

Touying provides presentation tools for Typst.
#cite(<touying>)
```

Define the citation keys in `references.bib`, for example:

```bibtex
@online{typst,
  author = {{Typst}},
  title = {Typst Documentation},
  url = {https://typst.app/docs/},
}
@online{touying,
  author = {{Touying contributors}},
  title = {Touying Documentation},
  url = {https://touying-typ.github.io/},
}
```

Citations leave no inline number. Each slide collects its sources at the bottom
left as `[1] [2]`, separated by spaces, in the body font (Roboto Mono) at 14pt.
Repeated citations appear once per slide; a source keeps its number throughout
the deck. A citation after `#pause` appears when its content is revealed. Cover
citations appear at the bottom right, beside the author, without a slide number.
The citation footer reserves room for two rows when a bibliography is configured.

The theme automatically appends **Bibliography** slides with IEEE references for
the cited sources, continuing onto additional numbered slides as needed. Uncited
entries are omitted, and decks without citations get no bibliography slides.
Do not add a separate `#bibliography(...)` call. File paths are relative to
`theme.typ`; pass an array of paths to use multiple bibliography files. Typst
reports an error if a citation key is missing from the bibliography.

Run the citation regression checks with `python3 tests/test_citations.py` (requires
Typst and Ghostscript's `gs`).

Default slides are numbered automatically in the bottom-right corner, using the
body font (Roboto Mono) at 14pt in gray. Numbering starts at 1 on the first default
slide; all frames revealed with `#pause` keep that slide's number. The cover and
closing slide have no number and do not advance the count. Normal and bibliography
slides add the number footer. The counter advances by default (`freeze-slide-counter: false`, Touying's
default); the cover and closing slide explicitly set `freeze-slide-counter: true`.
Future special slide types should also set
`config-common(freeze-slide-counter: true)` to stay out of the count.

To position text or other Typst content, import `fixed-content` from `theme.typ`.
Coordinates `x` and `y` locate the content box's top-left corner from the slide's
top-left corner, including margins, on a 720pt × 405pt canvas. Placed content
overlays the slide without reserving space in the normal layout. Call the helper
at the top level of the slide, outside boxes, grids, or columns.

```typst
#import "@preview/touying:0.7.4": pause
#import "theme.typ": hidden-theme, fixed-content

#show: hidden-theme

= Freely positioned text

This text stays in the normal layout.

#fixed-content(x: 80pt, y: 150pt, width: 300pt)[
  This is a freely positioned *text box*.
]

#pause
#fixed-content(x: 470pt, y: 230pt, width: 180pt, angle: -15deg)[
  #text(size: 28pt, fill: red)[Challenge accepted!]
]
```

`x` and `y` default to `0pt`. Set `width` to control text wrapping; the default
`auto` fits the content within the available container width. Height grows with
the content. Text inherits the theme's font, size, and color; use normal Typst
markup and `text` to override them inside the content.

`angle` defaults to `0deg`. Rotation uses `origin: top + left` by default, keeping
that corner at `(x, y)`. Set `origin: center + horizon` to rotate around the box's
center instead. Coordinates refer to the unrotated box; rotation does not change
its layout bounds. Content may extend beyond the slide if positioned or rotated
past its edges.

Use `#pause` before a call to reveal it on the next frame. Earlier placed content
stays visible, and later calls paint over earlier ones where they overlap. A new
`= Heading` starts a slide without the previous slide's placed content.

To position an image, import `fixed-image` from `theme.typ`. Coordinates `x` and
`y` locate the image's top-left corner from the slide's top-left corner, on a
720pt × 405pt canvas. Images overlay the content without moving the text.
Call the helper at the top level of the slide, outside boxes, grids, or columns.

Use `#pause` to add an image on the next frame while keeping the existing content
and images. Later images appear on top of earlier images where they overlap:

```typst
#import "@preview/touying:0.7.4": pause
#import "theme.typ": hidden-theme, fixed-image

#show: hidden-theme

= Building up an image stack

This text stays in place on all three frames.

#pause
#fixed-image("assets/cover.png", x: 360pt, y: 170pt, width: 280pt)

#pause
#fixed-image("assets/hidden-logo.png", x: 470pt, y: 220pt, width: 160pt)
```

The first frame shows the text, the second adds the cover image, and the third
adds the logo over it. Start a new `= Heading` to begin a new slide without the
previous slide's images.

Set just `width` or `height` to preserve an image's proportions. When setting both,
`fit: "contain"` (the default) keeps the whole image inside the rectangle;
`fit: "cover"` fills it by cropping. The optional `alt` parameter describes the
image for accessibility.
