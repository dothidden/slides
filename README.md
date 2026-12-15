# .hidden Presentation Slides

Build with the bundled fonts:

```sh
typst compile --font-path fonts main.typ
```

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
