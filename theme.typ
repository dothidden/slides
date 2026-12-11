#import "@preview/touying:0.7.4": config-colors, config-common, config-methods, config-page, touying-slide, touying-slide-wrapper, touying-slides, utils

#let slide-width = 720pt
#let slide-height = 405pt
#let heading-red = rgb("#cc0000")
#let body-gray = rgb("#434343")
#let cover-pink = rgb("#c27ba0")
#let number-gray = rgb("#666666")
#let heading-font = "Alfa Slab One"
#let body-font = "Roboto Mono"

#let hidden-theme(..options, body) = {
  show: touying-slides.with(
    config-page(
      width: slide-width,
      height: slide-height,
      margin: (left: 32pt, right: 32pt, top: 102pt, bottom: 35pt),
      fill: white,
       header: self => text(
          font: heading-font,
          size: 28pt,
          fill: heading-red,
          utils.display-current-heading(level: 1),
        ),

    ),
    config-common(
      slide-level: 1,
      zero-margin-header: false,
      zero-margin-footer: false,
    ),
    config-methods(init: (self: none, body) => {
      set text(font: body-font, size: 18pt, fill: body-gray)
      set par(leading: 12pt, spacing: 24pt)
      show link: set text(fill: rgb("#1c3aa9"))
      show link: underline
      body
    }),
    config-colors(primary: heading-red, neutral-darkest: body-gray, neutral-lightest: white),
    ..options,
  )
  body
}

#let baseline-text(body) = text(top-edge: 0pt, bottom-edge: 0pt, body)
#let heading-text(size, body) = baseline-text(
  text(font: heading-font, size: size, fill: heading-red, body),
)
