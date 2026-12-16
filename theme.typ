#import "@preview/touying:0.7.4": config-colors, config-common, config-methods, config-page, touying-slide, touying-slide-wrapper, touying-slides, utils

#let slide-width = 720pt
#let slide-height = 405pt
#let heading-red = rgb("#cc0000")
#let body-gray = rgb("#434343")
#let cover-pink = rgb("#c27ba0")
#let number-gray = rgb("#666666")
#let heading-font = "Alfa Slab One"
#let body-font = "Roboto Mono"


// ┌─────────────────┐
// │ Text formatting │
// └─────────────────┘
#let baseline-text(body) = text(top-edge: 0pt, bottom-edge: 0pt, body)

#let heading-text(size, body) = baseline-text(
  text(font: heading-font, size: size, fill: heading-red, body),
)

#let subheading-text(size, body) = baseline-text(
  text(size: size, fill: cover-pink, body)
)


// Content is positioned from the slide's top-left corner, including margins.
// Use at the top level of a slide; later calls paint over earlier ones.
#let fixed-content(
  x: 0pt,
  y: 0pt,
  width: auto,
  angle: 0deg,
  origin: top + left,
  body,
) = context {
  let margin = page.margin
  let inset(side, axis) = if type(margin) == dictionary {
    margin.at(side, default: margin.at(axis, default: margin.at("rest", default: 0pt)))
  } else {
    margin
  }
  place(
    top + left,
    dx: x - inset("left", "x"),
    dy: y - inset("top", "y"),
    rotate(angle, origin: origin, box(width: width, body)),
  )
}

#let fixed-image(
  source,
  x: 0pt,
  y: 0pt,
  width: auto,
  height: auto,
  fit: "contain",
  alt: none,
) = fixed-content(
  x: x,
  y: y,
  image(source, width: width, height: height, fit: fit, alt: alt),
)


// ┌─────────────┐
// │ Slide types │
// └─────────────┘

#let hidden-footer(self) = align(right, text(
  font: body-font,
  size: 14pt,
  fill: number-gray,
  context utils.slide-counter.display("1"),
))

// The "normal" slide - text, pictures, the whole shebang
#let hidden-slide(
  config: (:),
  repeat: auto,
  setting: body => body,
  composer: auto,
  ..bodies,
) = touying-slide-wrapper(self => {
  // Only normal slides display numbers; pause frames share Touying's counter.
  let self = utils.merge-dicts(
    self,
    config-page(footer: hidden-footer),
    config,
  )
  let header = utils.call-or-display(self, self.page.header)
  let margin = self.page.margin
  if header == [] {
    // Keep a normal inset when there is no title to reserve space for.
    margin = if type(margin) == dictionary { margin } else { (rest: margin) }
    margin += (top: 32pt)
  }

  touying-slide(
    self: self,
    config: config-page(header: header, margin: margin),
    repeat: repeat,
    setting: setting,
    composer: composer,
    ..bodies,
  )
})


// The cover slide - first slide in the presentation
#let title-size = 54pt
#let title-spacing = 10pt
#let subtitle-gap = 12pt
#let cover-slide(
  title,
  subtitle: none,
  author: none,
) = touying-slide-wrapper(self => {
    let self = utils.merge-dicts(self, config-common(freeze-slide-counter: true))
    let page = config-page(
      margin: 0pt,
      background: image(
        "assets/cover.png",
        width: slide-width,
        height: slide-height,
        fit: "stretch"
      )
    )
    let content = {
      place(center + horizon, block(width: 100%, {
        set par(spacing: title-spacing)
        text(
          font: heading-font,
          size: title-size,
          fill: heading-red,
          top-edge: "bounds",
          bottom-edge: "bounds",
          title,
        )

        if subtitle != none {
          place(
            bottom + center,
            dy: subtitle-gap,
            block(height: 0pt, align(top,
              text(
                size: 23pt,
                fill: cover-pink,
                top-edge: "bounds",
                bottom-edge: "bounds",
                subtitle,
              ),
            )),
          )
        }
      }))

      if author != none {
        place(
          bottom + left,
          dx: 32pt,
          dy: -32pt,
          text(
            font: body-font,
            size: 14pt,
            fill: cover-pink,
            top-edge: "bounds",
            bottom-edge: "bounds",
            author + " @ .hidden",
          ),
        )
      }
    }
    touying-slide(self: self, config: page, content)
})

#let hidden-header(self) = {
  // Use only this slide's headings, so untitled slides don't inherit a title.
  let headings = self.at("headings", default: ()).filter(it => it.depth == 1)
  if headings != () {
    text(
      font: heading-font,
      size: 28pt,
      fill: heading-red,
      utils.display-current-heading(level: 1),
    )
  }
}

#let hidden-theme(..options, body) = {
  show: touying-slides.with(
    config-page(
      width: slide-width,
      height: slide-height,
      margin: (left: 32pt, right: 32pt, top: 102pt, bottom: 35pt),
      fill: white,
      header: hidden-header,
    ),
    config-common(
      slide-level: 1,
      slide-fn: hidden-slide,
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
