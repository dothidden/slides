#import "@preview/touying:0.7.4": config-colors, config-common, config-methods, config-page, config-store, touying-slide, touying-slide-wrapper, touying-slides, utils

#let slide-width = 720pt
#let slide-height = 405pt
#let heading-red = rgb("#cc0000")
#let body-gray = rgb("#434343")
#let cover-pink = rgb("#c27ba0")
#let number-gray = rgb("#666666")
#let heading-font = "Alfa Slab One"
#let body-font = "Roboto Mono"

// Transparent borders from the reference Christmas deck, faded toward the body.
#let christmas-background = box(width: slide-width, height: slide-height, {
  place(top + left, image("assets/christmas/snowflakes-left.png", height: slide-height))
  place(top + right, image("assets/christmas/snowflakes-right.png", height: slide-height))
})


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

// Store source locations separately from the citations rendered in the footer.
#let citation-marker = "hidden-slide-citation"
#let footer-citation-label = label("hidden-footer-citation")
#let citation-marks() = query(label(citation-marker))

#let slide-citations = context {
  let sources = citation-marks()
    .filter(it => it.location().page() == here().page())
    .map(it => (key: it.value.key, supplement: it.value.supplement))
    .dedup()
  // Keep each citation separate: IEEE otherwise combines adjacent citations.
  for (i, source) in sources.enumerate() {
    if i > 0 { [ ] }
    box([#cite(source.key, supplement: source.supplement, style: "ieee")#footer-citation-label])
  }
}

#let hidden-footer(self) = {
  set text(font: body-font, size: 14pt, fill: number-gray)
  // Extra citation rows grow upward, keeping every marker inside the slide.
  block(width: 100%, height: 4pt, place(bottom + left,
    grid(
      columns: (1fr, auto),
      column-gutter: 16pt,
      slide-citations,
      context utils.slide-counter.display("1"),
    ),
  ))
}

// A breakable bibliography flows onto as many final slides as it needs. Each
// overflow page gets the same heading and its own consecutive slide number.
#let bibliography-slides(sources) = touying-slide-wrapper(self => context {
  // @key only becomes a cite once Typst discovers the bibliography. References
  // with no document label bootstrap that discovery on the first layout pass.
  let has-source-refs = query(ref).any(it =>
    it.form == "normal" and query(it.target).len() == 0
  )
  if query(cite).len() > 0 or has-source-refs {
    touying-slide(
      self: self,
      config: utils.merge-dicts(
        config-common(breakable: true),
        config-page(header: heading-text(28pt, [Bibliography]), footer: hidden-footer),
      ),
      {
        set par(leading: 5pt, spacing: 12pt)
        std.bibliography(sources, title: none, style: "ieee")
      },
    )
  }
})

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
#let cover-background(self) = box(width: slide-width, height: slide-height, {
  place(top + left, image(
    "assets/cover.png",
    width: slide-width,
    height: slide-height,
    fit: "stretch",
  ))
  if self.store.christmas {
    place(top + left, christmas-background)
  }
})

#let cover-slide(
  title,
  subtitle: none,
  author: none,
) = touying-slide-wrapper(self => {
    let self = utils.merge-dicts(self, config-common(freeze-slide-counter: true))
    let page = config-page(
      margin: 0pt,
      background: cover-background(self),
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
      // The cover keeps its author at the left and citations at the right.
      place(
        bottom + right,
        dx: -32pt,
        dy: -32pt,
        block(width: 50%, align(right,
          text(font: body-font, size: 14pt, fill: number-gray, slide-citations),
        )),
      )
    }
    touying-slide(self: self, config: page, content)
})

// A personalized farewell, followed by any automatically generated references.
#let closing-slide(title, subtitle: none) = touying-slide-wrapper(self => {
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config-common(freeze-slide-counter: true),
      config-page(
        margin: 0pt,
        header: [],
        footer: [],
        background: cover-background(self),
      ),
    ),
    {
      place(center + horizon, dy: -22.5pt,
        block(width: slide-width - 64pt, align(center, {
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
        })),
      )
      place(bottom + center, box(width: 170pt, height: 170pt, {
        place(top + left, image("assets/hidden-logo.png", width: 170pt))
        if self.store.christmas {
          // The brim sits on the spider's head, between its raised legs.
          place(top + center, dx: 3pt, dy: 25pt,
            image("assets/christmas/santa-hat.png", width: 36pt),
          )
        }
      }))
    },
  )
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

#let hidden-theme(bibliography: none, christmas: false, ..options, body) = {
  show: touying-slides.with(
    config-page(
      width: slide-width,
      height: slide-height,
      margin: (
        left: 32pt, right: 32pt, top: 102pt,
        bottom: if bibliography == none { 35pt } else { 56pt },
      ),
      // Keep the footer near the edge while reserving room for two cite rows.
      footer-descent: 100% - 24.5pt,
      fill: white,
      header: hidden-header,
      background: if christmas { christmas-background } else { none },
    ),
    config-store(christmas: christmas),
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
      // Register citations silently at their source, then display them below.
      // Covered pause content must not expose citations in an earlier frame.
      show hide: it => {
        show cite: source => if source.form == none { source } else {
          cite(source.key, supplement: source.supplement, form: none)
        }
        it
      }
      show cite: it => if it.form == none or it.at("label", default: none) == footer-citation-label {
        it
      } else {
        [#metadata((
          kind: citation-marker,
          key: it.key,
          supplement: it.supplement,
        ))#label(citation-marker)]
        cite(it.key, supplement: it.supplement, form: none)
      }
      body
    }),
    config-colors(primary: heading-red, neutral-darkest: body-gray, neutral-lightest: white),
    ..options,
  )
  body
  if bibliography != none {
    bibliography-slides(bibliography)
  }
}
