# Site and app, side by side

Both captures are 390x844 at 1x, taken on 18 December 2026 from
<https://skykid-rho.vercel.app/> and from the app running at the same width.

| File | What it shows |
| --- | --- |
| `site-vs-app-390x844.png` | the site (left) and the app (right), top of the page |
| `status-and-note.png` | the status line and the note under the controls |

In `status-and-note.png` the status line starts at x = 20 and the note at
x = 30 on both sides: the note is a 330px block centred on the page with its
text reading from the left, and the status is plain left-aligned text with no
frame, exactly as the site's `.status` and `.note` rules set them.

`location-states.png` shows the card that opens over the page when
"Use my location" finds no position, captured from the app itself: permission
off for good, location switched off, permission declined, and no fix in time.
Each card carries one action, and Cancel closes it and leaves the screen as it
was. A stored or fresh position fills both fields and opens nothing.
