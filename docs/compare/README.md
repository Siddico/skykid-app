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

`location-states.png` shows what "Use my location" leaves on screen in each of
the five outcomes, captured from the app itself:

1. a stored position — both coordinate fields fill and no message appears;
2. permission off for good — the message names the app settings, and the filled
   chip beside it opens them;
3. location switched off for the device — the chip opens the location settings;
4. permission declined — the chip asks again;
5. no fix in time — the chip asks again.
