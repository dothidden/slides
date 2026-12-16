#import "@preview/touying:0.7.4": pause
#import "theme.typ": hidden-theme, cover-slide, fixed-image, fixed-content

#show: hidden-theme.with(bibliography: "references.bib")

#cover-slide(
  "Challenge accepted",
  subtitle: "Refactoring the .hidden slide template",
  author: "Mega"
)

= The "problem"

\> When I was holding the most amazing talk in history about #link("https://docs.google.com/presentation/d/1GJvzlHzwhnurWhT9VPIctJcJhg0vlwpijxP98Fx2MB0/edit")[self hosting] I had someone ask me:

#pause 

\> _"Erm, if Google so bad, why is your presentation made in Google Slides? 🤓"_

#pause

\> Well, first of all, shut up

#pause 

\> Second of all, challenge accepted

#fixed-image("assets/presentation/moai.png",
  x: 450pt, y: 220pt, width: 200pt)

= The "solution"

\> I'm refactoring the slide-making template

#pause 

\> But what better solution do I have?

#pause

\> To keep in touch with new trends

#pause 

\> And to follow JK Rowling's advice

#pause

\> I'm rewriting the presentation in Rust

#fixed-image("assets/presentation/hp-rust.webp", x: 500pt, y: 100pt)

#pause
\> haha jk

#pause 

\> unless... 👀

= My options

== 1. Microsoft Powerpoint

#fixed-image("assets/presentation/pp.png", x: 500pt, y:100pt, width: 200pt)

#pause 

\> ew (sorry Steli)

#pause

\> We're trying to replace big tech here

#pause

\> It's also expensive as shit

#pause

\> unless... 👀

#fixed-image("assets/presentation/jack.png", x: 400pt, y:100pt, width: 300pt)

= My options 

== 2. LibreOffice Impress

#fixed-image("assets/presentation/libre.png", x: 500pt, y:100pt, width: 200pt)

\> Uh, I guess?

#pause 

\> I personally don't like LibreOffice 

software that much

= My options
== 3. OnlyOffice

#fixed-image("assets/presentation/onlyoffice.png", x: 500pt, y:100pt, width: 200pt)

\> Cleaner UI 

#pause

\> This presentation is not just about

Powerpoint alternatives I promise

#pause

\> Ok who am I kidding?

= My options 
== 4. LaTeX

#fixed-image("assets/presentation/latex.svg", x: 500pt, y:50pt, width: 200pt)

\> Now we're talking

#pause 

\> Has presentation-like _beamer_ 

templates

#fixed-image("assets/presentation/beamer.webp", x: 400pt, y:150pt, width: 300pt)

= My options 
== 4. LaTeX

\> Very ugly syntax though

#fixed-image("assets/presentation/latex_code.png", x: 50pt, y:170pt, width: 500pt)

= Typst

#fixed-image("assets/presentation/typst_logo.png", x: 500pt, y:100pt, width: 200pt)

\> LaTeX-like markup language

\> Written in Rust

\> Instant preview

\> Simpler syntax, programmable

\> Wanted to learn something new

#cite(<typst>)

= Typst

#fixed-image("assets/presentation/typst_syntax.png", x: 100pt, y:120pt, width: 500pt)

\> Syntax example

= Goal 

#[
  // Hide the ellipsis marker and continue numbering at 5 for "profit".
  #set enum(numbering: n => if n == 5 { [] } else {
    numbering("1.", if n > 5 { n - 1 } else { n })
  })

  + Create a .hidden-themed presentation template in Typst
  #pause
  + Spend a while tweaking everything because images were not supposed to be given fixed-point programmable coordinates
  #pause
  + Hold a lightning talk presentation with your newly created template
  #pause
  + Nobody finds a practical use for your template
  #pause
  + ...
  #pause
  + profit
]

= Steps and features

\> Source code (and this presentation!) available in the #link("https://github.com/dothidden/slides")[.hidden slides repo].

\> So I'm not going to go through all the development steps.

= Steps and features

\> Create a theme.typ file. Add assets (background images, .hidden logo, etc)

#pause 

\> Set variables like the font name, text color, text size

#pause 

\> Create a generic slide template (heading on top, slide numbering in the bottom-right)

#pause 

\> Create a cover slide template for the first slide, with title, subtitle and author parameters

= Steps and features

\> Create a function for inserting images at a specified coordinate position (I feel like I'm writing CSS at this point)

#pause 


#fixed-content(x: 120pt, y: 200pt)[
  \> Ability to place text anywhere on the page 
]


#pause 

#fixed-content(x: 70pt, y: 230pt, angle: 25deg)[
  \> And rotated in any direction
]

= Steps and features

\> Cite sources with `@key` or `#cite(<key>)`.

#cite(<typst>)

#pause

\> Citation numbers appear at the bottom of each slide.

#cite(<touying>)

#pause

\> Bibliography slides are generated automatically at the end.

= Improvements

+ Typst doesn't support urls for image embedding, so every image should be downloaded
+ Make `#pause` optional
+ Remove image from a slide
