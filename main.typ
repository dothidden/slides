#import "@preview/touying:0.7.4": pause
#import "theme.typ": hidden-theme, cover-slide, fixed-image

#show: hidden-theme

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

\> But what better solution do we have?

#pause

\> To keep in touch with new trends
