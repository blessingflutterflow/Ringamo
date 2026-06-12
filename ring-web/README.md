# RingaMo — Landing Page

Static marketing site for the RingaMo VoIP platform.

## Stack

- Plain HTML/CSS/JS — no build step
- [GSAP 3 + ScrollTrigger](https://gsap.com) (CDN) for scroll choreography
- [Three.js](https://threejs.org) (CDN, ES module) for the WebGL particle ring
- Inter via Google Fonts

## Run locally

Any static server works:

```bash
cd ring-web
npx serve .        # or: python3 -m http.server 8080
```

Then open http://localhost:3000 (or :8080).

> Note: open via a server, not `file://` — the page uses an ES module import for Three.js.

## Structure

| File | Purpose |
| --- | --- |
| `index.html` | Page markup: hero, stats, how-it-works, features, security, pricing, CTA |
| `style.css` | Dark premium theme built on the app palette (`#26E38E` on `#0B1712`) |
| `main.js` | Three.js scene (scroll-driven particle ring) + all GSAP animations |

Honors `prefers-reduced-motion`: animations collapse to a static page.
