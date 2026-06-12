/* ============================================================
   RingaMo landing — Three.js particle ring + GSAP scroll story
   ============================================================ */
import * as THREE from "three";

gsap.registerPlugin(ScrollTrigger);

const prefersReducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

/* ------------------------------------------------------------
   1. THREE.JS — a glowing ring of particles ("Ringa") that
      rotates and unfurls as you scroll through the page.
   ------------------------------------------------------------ */
const canvas = document.getElementById("gl");
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true });
renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
renderer.setSize(window.innerWidth, window.innerHeight);

const scene = new THREE.Scene();
scene.fog = new THREE.FogExp2(0x0b1712, 0.045);

const camera = new THREE.PerspectiveCamera(55, window.innerWidth / window.innerHeight, 0.1, 100);
camera.position.set(0, 0, 9);

const GREEN = new THREE.Color(0x26e38e);
const MINT = new THREE.Color(0x9dffd2);

/* soft round particle texture */
function makeDotTexture() {
  const size = 64;
  const c = document.createElement("canvas");
  c.width = c.height = size;
  const ctx = c.getContext("2d");
  const g = ctx.createRadialGradient(size / 2, size / 2, 0, size / 2, size / 2, size / 2);
  g.addColorStop(0, "rgba(255,255,255,1)");
  g.addColorStop(0.4, "rgba(255,255,255,0.5)");
  g.addColorStop(1, "rgba(255,255,255,0)");
  ctx.fillStyle = g;
  ctx.fillRect(0, 0, size, size);
  const tex = new THREE.CanvasTexture(c);
  tex.colorSpace = THREE.SRGBColorSpace;
  return tex;
}
const dotTexture = makeDotTexture();

/* main torus ring of particles */
function buildRing() {
  const COUNT = 9000;
  const R = 3.4;     // ring radius
  const TUBE = 0.55; // tube radius
  const positions = new Float32Array(COUNT * 3);
  const colors = new Float32Array(COUNT * 3);
  const seeds = new Float32Array(COUNT);

  const col = new THREE.Color();
  for (let i = 0; i < COUNT; i++) {
    const u = Math.random() * Math.PI * 2;
    const v = Math.random() * Math.PI * 2;
    // bias particles toward the tube surface for a crisp ring with a soft core
    const t = TUBE * (0.55 + 0.45 * Math.pow(Math.random(), 0.4));
    positions[i * 3 + 0] = (R + t * Math.cos(v)) * Math.cos(u);
    positions[i * 3 + 1] = (R + t * Math.cos(v)) * Math.sin(u);
    positions[i * 3 + 2] = t * Math.sin(v);

    col.copy(GREEN).lerp(MINT, Math.random() * 0.55);
    colors[i * 3 + 0] = col.r;
    colors[i * 3 + 1] = col.g;
    colors[i * 3 + 2] = col.b;
    seeds[i] = Math.random() * Math.PI * 2;
  }

  const geo = new THREE.BufferGeometry();
  geo.setAttribute("position", new THREE.BufferAttribute(positions, 3));
  geo.setAttribute("color", new THREE.BufferAttribute(colors, 3));
  geo.userData.seeds = seeds;
  geo.userData.base = positions.slice();

  const mat = new THREE.PointsMaterial({
    size: 0.045,
    map: dotTexture,
    vertexColors: true,
    transparent: true,
    opacity: 0.9,
    depthWrite: false,
    blending: THREE.AdditiveBlending,
    sizeAttenuation: true,
  });

  return new THREE.Points(geo, mat);
}

/* ambient star-dust drifting in the background */
function buildDust() {
  const COUNT = 700;
  const positions = new Float32Array(COUNT * 3);
  for (let i = 0; i < COUNT; i++) {
    positions[i * 3 + 0] = (Math.random() - 0.5) * 30;
    positions[i * 3 + 1] = (Math.random() - 0.5) * 18;
    positions[i * 3 + 2] = (Math.random() - 0.5) * 20 - 4;
  }
  const geo = new THREE.BufferGeometry();
  geo.setAttribute("position", new THREE.BufferAttribute(positions, 3));
  const mat = new THREE.PointsMaterial({
    size: 0.03,
    map: dotTexture,
    color: 0x4f9676,
    transparent: true,
    opacity: 0.45,
    depthWrite: false,
    blending: THREE.AdditiveBlending,
  });
  return new THREE.Points(geo, mat);
}

const ring = buildRing();
ring.rotation.x = Math.PI * 0.42;
scene.add(ring);

const dust = buildDust();
scene.add(dust);

/* mouse parallax */
const mouse = { x: 0, y: 0 };
window.addEventListener("pointermove", (e) => {
  mouse.x = (e.clientX / window.innerWidth - 0.5) * 2;
  mouse.y = (e.clientY / window.innerHeight - 0.5) * 2;
});

/* scroll progress (0 → 1 across the whole page) drives the scene */
const scroll = { p: 0 };
gsap.to(scroll, {
  p: 1,
  ease: "none",
  scrollTrigger: { trigger: document.body, start: "top top", end: "bottom bottom", scrub: 0.8 },
});

const clock = new THREE.Clock();

function render() {
  const t = clock.getElapsedTime();
  const p = scroll.p;

  // breathing: gently displace particles along their seed phase
  const pos = ring.geometry.attributes.position.array;
  const base = ring.geometry.userData.base;
  const seeds = ring.geometry.userData.seeds;
  const breathe = 1 + Math.sin(t * 0.6) * 0.015;
  for (let i = 0; i < seeds.length; i++) {
    const w = 0.04 * Math.sin(t * 1.4 + seeds[i]);
    pos[i * 3 + 0] = base[i * 3 + 0] * breathe + w;
    pos[i * 3 + 1] = base[i * 3 + 1] * breathe + w * 0.6;
    pos[i * 3 + 2] = base[i * 3 + 2] * breathe + w;
  }
  ring.geometry.attributes.position.needsUpdate = true;

  // scroll story: the ring tips upright, spins, and the camera dives through it
  ring.rotation.z = t * 0.05 + p * Math.PI * 2;
  ring.rotation.x = Math.PI * 0.42 - p * Math.PI * 0.38;
  ring.position.y = -p * 0.6;

  camera.position.z = 9 - p * 5.2;
  camera.position.x += (mouse.x * 0.7 - camera.position.x) * 0.04;
  camera.position.y += (-mouse.y * 0.5 - camera.position.y) * 0.04;
  camera.lookAt(0, 0, 0);

  dust.rotation.y = t * 0.012;

  renderer.render(scene, camera);
  requestAnimationFrame(render);
}

if (!prefersReducedMotion) {
  requestAnimationFrame(render);
} else {
  renderer.render(scene, camera); // single static frame
}

window.addEventListener("resize", () => {
  camera.aspect = window.innerWidth / window.innerHeight;
  camera.updateProjectionMatrix();
  renderer.setSize(window.innerWidth, window.innerHeight);
});

/* ------------------------------------------------------------
   2. GSAP — intentional scroll choreography
   ------------------------------------------------------------ */

/* split headline lines into chars for staggered reveals */
function splitChars(el) {
  const text = el.textContent;
  el.textContent = "";
  const frag = document.createDocumentFragment();
  for (const ch of text) {
    const span = document.createElement("span");
    span.className = "char";
    span.textContent = ch === " " ? " " : ch;
    frag.appendChild(span);
  }
  el.appendChild(frag);
  return el.querySelectorAll(".char");
}

if (!prefersReducedMotion) {
  /* --- hero intro --- */
  const heroIntro = gsap.timeline({ defaults: { ease: "power4.out" } });
  document.querySelectorAll(".hero .split-line").forEach((line, i) => {
    heroIntro.from(
      splitChars(line),
      { yPercent: 110, rotateX: -40, duration: 1.1, stagger: 0.025 },
      0.15 + i * 0.12
    );
  });
  heroIntro.from(
    ".hero [data-reveal]",
    { y: 28, autoAlpha: 0, duration: 0.9, stagger: 0.12 },
    0.7
  );

  /* hero fades & drifts up as you leave it */
  gsap.to(".hero__inner", {
    yPercent: -18,
    autoAlpha: 0,
    ease: "none",
    scrollTrigger: { trigger: ".hero", start: "top top", end: "bottom 35%", scrub: true },
  });

  /* --- generic reveals (everything outside the hero) --- */
  gsap.utils.toArray("section:not(.hero) [data-reveal]").forEach((el) => {
    gsap.from(el, {
      y: 36,
      autoAlpha: 0,
      duration: 1,
      ease: "power3.out",
      scrollTrigger: { trigger: el, start: "top 85%" },
    });
  });

  /* --- stat counters --- */
  document.querySelectorAll(".counter").forEach((el) => {
    const to = parseFloat(el.dataset.to);
    const decimals = parseInt(el.dataset.decimals || "0", 10);
    const prefix = el.dataset.prefix || "";
    const suffix = el.dataset.suffix || "";
    if (!to) return; // static cells like "HD"
    const obj = { v: 0 };
    gsap.to(obj, {
      v: to,
      duration: 1.8,
      ease: "power2.out",
      scrollTrigger: { trigger: el, start: "top 88%" },
      onUpdate: () => {
        el.innerHTML = prefix + obj.v.toFixed(decimals) + suffix;
      },
    });
  });
  gsap.from(".stat", {
    y: 40,
    autoAlpha: 0,
    duration: 0.9,
    ease: "power3.out",
    stagger: 0.1,
    scrollTrigger: { trigger: ".stats", start: "top 80%" },
  });

  /* --- HOW IT WORKS: pinned scene, steps + phone screens in sync --- */
  const steps = gsap.utils.toArray(".how-step");
  const screens = gsap.utils.toArray(".phone__screen");
  const setStep = (i) => {
    steps.forEach((s, j) => s.classList.toggle("is-active", j === i));
    screens.forEach((s, j) => s.classList.toggle("is-active", j === i));
  };
  setStep(0);

  ScrollTrigger.create({
    trigger: ".how__pin",
    start: "top top",
    end: "+=2400",
    pin: true,
    scrub: true,
    onUpdate: (self) => {
      gsap.set("#howProgress", { width: `${self.progress * 100}%` });
      setStep(Math.min(2, Math.floor(self.progress * 3)));
    },
  });

  /* phone tilts gently through the pinned scene */
  gsap.fromTo(
    "#phone",
    { rotateY: -14, rotateX: 4, y: 30 },
    {
      rotateY: 14,
      rotateX: -4,
      y: -30,
      ease: "none",
      scrollTrigger: { trigger: ".how__pin", start: "top top", end: "+=2400", scrub: true },
    }
  );

  /* fake live call timer on screen 3 */
  let callSeconds = 258;
  setInterval(() => {
    callSeconds++;
    const m = String(Math.floor(callSeconds / 60)).padStart(2, "0");
    const s = String(callSeconds % 60).padStart(2, "0");
    const el = document.getElementById("callTimer");
    if (el) el.textContent = `${m}:${s}`;
  }, 1000);

  /* --- section titles slide up --- */
  gsap.utils.toArray(".section-title, .how__heading").forEach((el) => {
    gsap.from(el, {
      y: 60,
      autoAlpha: 0,
      duration: 1.1,
      ease: "power4.out",
      scrollTrigger: { trigger: el, start: "top 85%" },
    });
  });

  /* --- cards cascade in --- */
  ScrollTrigger.batch("[data-card]", {
    start: "top 88%",
    onEnter: (batch) =>
      gsap.from(batch, {
        y: 56,
        autoAlpha: 0,
        scale: 0.97,
        duration: 0.9,
        ease: "power3.out",
        stagger: 0.1,
        overwrite: true,
      }),
    once: true,
  });

  /* --- big statement headlines (security, cta): char reveal on scroll --- */
  document.querySelectorAll(".security__title .split-line, .cta__title .split-line").forEach((line) => {
    const chars = splitChars(line);
    gsap.from(chars, {
      yPercent: 110,
      duration: 0.9,
      ease: "power4.out",
      stagger: 0.02,
      scrollTrigger: { trigger: line, start: "top 85%" },
    });
  });

  /* --- nav: hide on scroll down, show on scroll up --- */
  const nav = document.getElementById("nav");
  ScrollTrigger.create({
    start: "top -120",
    onUpdate: (self) => nav.classList.toggle("is-hidden", self.direction === 1),
  });
} else {
  /* reduced motion: everything visible, steps static */
  document.querySelectorAll(".how-step, .phone__screen").forEach((el, i) => {
    if (i === 0 || el.dataset.step === "0" || el.dataset.screen === "0") el.classList.add("is-active");
  });
}

/* footer year */
document.getElementById("year").textContent = new Date().getFullYear();
