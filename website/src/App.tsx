import { useEffect, useState } from "react";
import {
  Accessibility,
  Brain,
  CalendarCheck,
  ChevronLeft,
  ChevronRight,
  CircleDot,
  Languages,
  MapPin,
  Mic,
  PawPrint,
  Ticket,
  Volume2,
  X,
  type LucideIcon,
} from "lucide-react";

const HEROES = ["/assets/mira-1.png", "/assets/mira-2.png", "/assets/mira-3.png"];

const GALLERY = [
  {
    src: "/assets/gallery/g5.jpg",
    alt: "Mira guiding a blind traveler through the terminal",
    caption: "Independence, on four legs",
    featured: true,
  },
  {
    src: "/assets/gallery/g1.jpg",
    alt: "Smart ring and Mira working together",
    caption: "Ring, cloud and dog in one loop",
  },
  {
    src: "/assets/gallery/g4.jpg",
    alt: "Mira waiting beside travelers at check-in",
    caption: "She waits while you check in",
  },
  {
    src: "/assets/gallery/g3.jpg",
    alt: "Whispering to the voice ring",
    caption: "Just whisper where you need to go",
  },
  {
    src: "/assets/gallery/g2.jpg",
    alt: "Mira studio portrait",
    caption: "Mira · Unitree Go2",
  },
  {
    src: "/assets/gallery/g7.jpg",
    alt: "The real Mira prototype up close",
    caption: "The real prototype",
  },
  {
    src: "/assets/gallery/g6.jpg",
    alt: "Scan to connect - QR code on Mira's back",
    caption: "Scan to connect",
  },
];

interface Feature {
  icon: LucideIcon;
  title: string;
  text: string;
}

const FEATURES: Feature[] = [
  {
    icon: Languages,
    title: "Speak any way you like",
    text: "Talk or type in English or 中文 — Mira hears which language you speak and answers in it, out loud.",
  },
  {
    icon: Mic,
    title: "Zilo voice ring",
    text: "Lift the ring off its charger and Mira greets you. Hold the button, whisper where you want to go — completely phone-free.",
  },
  {
    icon: Volume2,
    title: "A voice on four legs",
    text: "Mira's answers play through the speaker she carries on her back. You talk to the dog — the dog talks back.",
  },
  {
    icon: Brain,
    title: "A real personality",
    text: "Claude-powered charm: she banters on the walk, remembers your journey and switches destinations mid-way.",
  },
  {
    icon: Accessibility,
    title: "Accessibility first",
    text: "Slower pace, step-free routes, spoken instructions, high contrast — booked in advance, honored on arrival.",
  },
  {
    icon: Ticket,
    title: "A ticket, not a form",
    text: "Booking Mira feels like booking a seat: calendar, entrance, journey scope — sealed with a scannable QR ticket.",
  },
];

export default function App() {
  const [slide, setSlide] = useState(0);
  const [lightbox, setLightbox] = useState<number | null>(null);

  useEffect(() => {
    const timer = setInterval(() => {
      setSlide((current) => (current + 1) % HEROES.length);
    }, 4500);
    return () => clearInterval(timer);
  }, []);

  // Arrow keys / Escape drive the lightbox; body scroll locks while open.
  useEffect(() => {
    if (lightbox === null) return;

    const onKey = (event: KeyboardEvent) => {
      if (event.key === "Escape") setLightbox(null);
      if (event.key === "ArrowRight") {
        setLightbox((current) => ((current ?? 0) + 1) % GALLERY.length);
      }
      if (event.key === "ArrowLeft") {
        setLightbox((current) => ((current ?? 0) - 1 + GALLERY.length) % GALLERY.length);
      }
    };

    window.addEventListener("keydown", onKey);
    document.body.style.overflow = "hidden";
    return () => {
      window.removeEventListener("keydown", onKey);
      document.body.style.overflow = "";
    };
  }, [lightbox]);

  const step = (delta: number) =>
    setLightbox((current) => ((current ?? 0) + delta + GALLERY.length) % GALLERY.length);

  return (
    <div className="page">
      {/* Top bar */}
      <header className="topbar">
        <div className="brand">
          <img src="/assets/icon.png" alt="PawGuide" className="brand-icon" />
          <span className="brand-name">PawGuide</span>
        </div>
        <span className="chip">
          <MapPin size={16} className="chip-icon" />
          Hangzhou Xiaoshan · HGH · Terminal 4
        </span>
      </header>

      {/* Hero */}
      <section className="hero">
        <div className="hero-copy">
          <p className="eyebrow">AI you follow, not operate</p>
          <h1>
            Wherever you feel lost,
            <br />
            <span className="accent">Mira</span> guides the way.
          </h1>
          <p className="lede">
            Mira is a robot guide dog for airports — a Unitree Go2 with a warm,
            bilingual, Claude-powered personality. Tell her where you need to
            be. Then just follow the wagging tail.
          </p>
          <div className="stats">
            <div className="stat">
              <span className="stat-value">87%</span>
              <span className="stat-label">Battery</span>
            </div>
            <div className="stat">
              <span className="stat-value">4 km/h</span>
              <span className="stat-label">Your pace</span>
            </div>
            <div className="stat">
              <span className="stat-value">EN · 中文</span>
              <span className="stat-label">Languages</span>
            </div>
          </div>
        </div>

        <div className="hero-stage">
          {HEROES.map((src, index) => (
            <img
              key={src}
              src={src}
              alt="Mira the robot guide dog"
              className={`hero-img ${index === slide ? "visible" : ""}`}
              draggable={false}
            />
          ))}
          <div className="ground-shadow" />
          <div className="dots">
            {HEROES.map((_, index) => (
              <button
                key={index}
                className={`dot ${index === slide ? "active" : ""}`}
                onClick={() => setSlide(index)}
                aria-label={`Show angle ${index + 1}`}
              />
            ))}
          </div>
        </div>
      </section>

      {/* Two ways */}
      <section className="ways">
        <h2>Two ways to never be lost</h2>
        <div className="ways-grid">
          <article className="way-card">
            <div className="way-icon">
              <CalendarCheck size={38} />
            </div>
            <h3>Book from home</h3>
            <p>
              Pick your airport, your arrival time and the exact entrance where
              Mira should wait. Choose how far she guides you — check-in,
              security, all the way to your gate — and how she adapts to you.
            </p>
            <p className="way-quote">“Mira will be waiting for you.”</p>
          </article>

          <article className="way-card">
            <div className="way-icon">
              <CircleDot size={38} />
            </div>
            <h3>Take the ring &amp; go</h3>
            <p>
              Already at the airport? Take the voice ring and just start
              walking — the moment you lift it, Mira greets you. Hold the
              button, say where you want to go, and she's on her way. No QR
              code, no phone, no friction.
            </p>
            <p className="way-quote">“Check-in Area D it is — follow me!”</p>
          </article>
        </div>
      </section>

      {/* Features */}
      <section className="features">
        <h2>Why a dog?</h2>
        <p className="features-lede">
          Because a guide dog is the one assistive technology nobody ever had
          to be taught to trust.
        </p>
        <div className="features-grid">
          {FEATURES.map((feature) => (
            <article key={feature.title} className="feature-card">
              <div className="feature-icon">
                <feature.icon size={28} />
              </div>
              <h3>{feature.title}</h3>
              <p>{feature.text}</p>
            </article>
          ))}
        </div>
      </section>

      {/* Gallery */}
      <section className="gallery">
        <h2>Mira in the wild</h2>
        <p className="features-lede">Click any image to view it full screen.</p>
        <div className="gallery-grid">
          {GALLERY.map((image, index) => (
            <figure
              key={image.src}
              className={`gallery-item ${image.featured ? "featured" : ""}`}
              onClick={() => setLightbox(index)}
            >
              <img src={image.src} alt={image.alt} loading="lazy" />
              <figcaption>{image.caption}</figcaption>
            </figure>
          ))}
        </div>
      </section>

      {/* Lightbox */}
      {lightbox !== null && (
        <div className="lightbox" onClick={() => setLightbox(null)}>
          <button
            className="lb-close"
            onClick={() => setLightbox(null)}
            aria-label="Close"
          >
            <X size={30} />
          </button>

          <button
            className="lb-nav lb-prev"
            onClick={(event) => {
              event.stopPropagation();
              step(-1);
            }}
            aria-label="Previous image"
          >
            <ChevronLeft size={40} />
          </button>

          <figure className="lb-stage" onClick={(event) => event.stopPropagation()}>
            <img src={GALLERY[lightbox].src} alt={GALLERY[lightbox].alt} />
            <figcaption>
              <span>{GALLERY[lightbox].caption}</span>
              <span className="lb-count">
                {lightbox + 1} / {GALLERY.length}
              </span>
            </figcaption>
          </figure>

          <button
            className="lb-nav lb-next"
            onClick={(event) => {
              event.stopPropagation();
              step(1);
            }}
            aria-label="Next image"
          >
            <ChevronRight size={40} />
          </button>
        </div>
      )}

      {/* Footer */}
      <footer className="footer">
        <img src="/assets/icon.png" alt="" className="footer-icon" />
        <p className="footer-tagline">
          You don't need to find your way alone.{" "}
          <PawPrint size={26} className="accent footer-paw" />
        </p>
        <p className="footer-note">PawGuide · AdventureX Hackathon 2026</p>
      </footer>
    </div>
  );
}
