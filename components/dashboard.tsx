"use client";

import { useEffect, useRef, useState, type ReactNode } from "react";
import {
  ArrowDownRight,
  ArrowRight,
  ArrowUpRight,
  Bell,
  BookOpen,
  Check,
  ChevronDown,
  ChevronRight,
  CircleHelp,
  Clapperboard,
  Clock3,
  FolderKanban,
  ImagePlus,
  LayoutDashboard,
  Menu,
  MoreHorizontal,
  PanelsTopLeft,
  Play,
  Plus,
  Search,
  Settings2,
  Sparkles,
  Video,
  WandSparkles,
  X,
  Zap,
} from "lucide-react";
import { motion, useReducedMotion } from "motion/react";
import { ScrollMotion, WordTitle } from "@/components/scroll-motion";

const navigation = [
  { id: "dashboard", label: "Dashboard", icon: LayoutDashboard },
  { id: "video", label: "AI Video Editor", icon: Clapperboard },
  { id: "photo", label: "AI Photo Editor", icon: ImagePlus },
  { id: "templates", label: "Template Viral", icon: PanelsTopLeft },
  { id: "academy", label: "Editing Academy", icon: BookOpen },
  { id: "projects", label: "Project Saya", icon: FolderKanban },
  { id: "settings", label: "Pengaturan", icon: Settings2 },
];

const quickTools = [
  {
    id: "video",
    category: "VIDEO STUDIO",
    title: "AI Video Editor",
    description: "Ubah video referensi menjadi arahan editing yang bisa kamu atur.",
    action: "Mulai edit video",
    icon: Clapperboard,
    className: "tool-card-video",
    badge: "Paling populer",
  },
  {
    id: "photo",
    category: "PHOTO STUDIO",
    title: "AI Photo Editor",
    description: "Rapikan warna, suasana, dan komposisi foto dengan bantuan AI.",
    action: "Buka editor foto",
    icon: ImagePlus,
    className: "tool-card-photo",
    badge: "Segera hadir",
  },
  {
    id: "templates",
    category: "IDE SIAP PAKAI",
    title: "Template Viral",
    description: "Mulai dari ritme dan format yang cocok untuk konten sosial.",
    action: "Jelajahi template",
    icon: PanelsTopLeft,
    className: "tool-card-template",
    badge: "Pilihan kreator",
  },
];

const lessons = [
  { number: "01", title: "Mengenal ritme video", duration: "6 menit", color: "mint" },
  { number: "02", title: "Warna yang bercerita", duration: "9 menit", color: "violet" },
  { number: "03", title: "Transisi yang terasa halus", duration: "7 menit", color: "orange" },
];

function AnimatedLink({
  href,
  children,
  className,
  reduceMotion,
  onClick,
}: {
  href: string;
  children: ReactNode;
  className: string;
  reduceMotion: boolean;
  onClick?: () => void;
}) {
  return (
    <motion.a
      href={href}
      className={className}
      onClick={onClick}
      whileHover={reduceMotion ? undefined : { y: -2, scale: 1.015 }}
      whileTap={reduceMotion ? undefined : { scale: 0.985 }}
      transition={{ type: "spring", stiffness: 380, damping: 25 }}
    >
      {children}
    </motion.a>
  );
}

export function Dashboard() {
  const [active, setActive] = useState("dashboard");
  const [mobileNavOpen, setMobileNavOpen] = useState(false);
  const prefersReducedMotion = useReducedMotion();
  const reduceMotion = Boolean(prefersReducedMotion);
  const sidebarRef = useRef<HTMLElement>(null);
  const menuButtonRef = useRef<HTMLButtonElement>(null);

  useEffect(() => {
    if (!mobileNavOpen) return;

    const focusable = Array.from(
      sidebarRef.current?.querySelectorAll<HTMLElement>(
        'a[href], button:not([disabled]), input:not([disabled])',
      ) ?? [],
    );
    focusable[0]?.focus();

    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key === "Escape") {
        event.preventDefault();
        setMobileNavOpen(false);
        return;
      }
      if (event.key !== "Tab" || focusable.length === 0) return;

      const first = focusable[0];
      const last = focusable[focusable.length - 1];
      if (event.shiftKey && document.activeElement === first) {
        event.preventDefault();
        last.focus();
      } else if (!event.shiftKey && document.activeElement === last) {
        event.preventDefault();
        first.focus();
      }
    };

    document.addEventListener("keydown", handleKeyDown);
    return () => {
      document.removeEventListener("keydown", handleKeyDown);
      if (window.matchMedia("(max-width: 920px)").matches) {
        menuButtonRef.current?.focus();
      }
    };
  }, [mobileNavOpen]);

  useEffect(() => {
    const desktopLayout = window.matchMedia("(min-width: 921px)");
    const closeMobileNav = () => {
      if (desktopLayout.matches) setMobileNavOpen(false);
    };
    desktopLayout.addEventListener("change", closeMobileNav);
    return () => desktopLayout.removeEventListener("change", closeMobileNav);
  }, []);

  const chooseNav = (id: string) => {
    setActive(id);
    setMobileNavOpen(false);
  };

  return (
    <div className="app-shell">
      {mobileNavOpen && (
        <button
          className="sidebar-backdrop"
          aria-label="Tutup navigasi"
          onClick={() => setMobileNavOpen(false)}
        />
      )}

      <motion.aside
        ref={sidebarRef}
        className={"sidebar" + (mobileNavOpen ? " sidebar-open" : "")}
        initial={reduceMotion ? false : { opacity: 0 }}
        animate={{ opacity: 1 }}
        transition={{ duration: reduceMotion ? 0 : 0.48, ease: "easeOut" }}
        aria-label="Navigasi utama"
      >
        <a className="brand-lockup" href="#dashboard" onClick={() => chooseNav("dashboard")}>
          <span className="brand-mark"><Sparkles size={19} strokeWidth={2.4} /></span>
          <span className="brand-copy">
            <span className="brand-name">AnAI</span>
            <span className="brand-caption">CREATIVE STUDIO</span>
          </span>
          <span className="brand-version">BETA</span>
        </a>

        <div className="workspace-switcher">
          <span className="workspace-avatar">A</span>
          <span className="workspace-copy">
            <span>Ruang kerja</span>
            <strong>AnAI Studio</strong>
          </span>
          <ChevronDown size={16} />
        </div>

        <nav className="side-nav" id="primary-navigation">
          <span className="nav-label">MENU UTAMA</span>
          {navigation.map((item) => {
            const Icon = item.icon;
            return (
              <a
                href={"#" + item.id}
                key={item.id}
                className={"nav-item" + (active === item.id ? " nav-item-active" : "")}
                aria-current={active === item.id ? "location" : undefined}
                onClick={() => chooseNav(item.id)}
              >
                <Icon size={18} strokeWidth={1.8} />
                <span>{item.label}</span>
                {item.id === "video" && <span className="nav-dot" />}
              </a>
            );
          })}
        </nav>

        <div className="sidebar-spacer" />

        <div className="academy-nudge">
          <span className="academy-nudge-icon"><BookOpen size={16} /></span>
          <div>
            <strong>Belajar editing</strong>
            <span>Mulai dari dasar, pelan-pelan.</span>
          </div>
          <ChevronRight size={15} />
        </div>

        <div className="sidebar-bottom">
          <a href="#help" className="nav-item quiet-link" onClick={() => setMobileNavOpen(false)}>
            <CircleHelp size={18} strokeWidth={1.8} />
            <span>Pusat bantuan</span>
          </a>
          <button className="profile-row" type="button" aria-label="Buka profil dan pengaturan">
            <span className="profile-avatar">A</span>
            <span className="profile-copy"><strong>Creator</strong><span>Ruang pribadi</span></span>
            <MoreHorizontal size={19} />
          </button>
        </div>
      </motion.aside>

      <main className="main-area">
        <header className="topbar">
          <div className="topbar-leading">
            <button
              ref={menuButtonRef}
              className="icon-button mobile-menu-button"
              aria-label={mobileNavOpen ? "Tutup menu" : "Buka menu"}
              aria-expanded={mobileNavOpen}
              aria-controls="primary-navigation"
              onClick={() => setMobileNavOpen(!mobileNavOpen)}
            >
              {mobileNavOpen ? <X size={20} /> : <Menu size={20} />}
            </button>
            <div className="breadcrumb"><span>AnAI</span><ChevronRight size={14} /><strong>Studio</strong></div>
          </div>

          <div className="topbar-actions">
            <label className="search-box">
              <Search size={16} />
              <input type="search" placeholder="Cari di AnAI..." aria-label="Cari di AnAI" />
            </label>
            <button className="icon-button notification-button" aria-label="Notifikasi">
              <Bell size={18} />
              <span className="notification-indicator" />
            </button>
            <button className="top-avatar" aria-label="Profil Creator">A</button>
          </div>
        </header>

        <ScrollMotion>
          <div className="page-content" id="dashboard">
            <section className="hero-panel">
              <div className="hero-copy">
                <div className="eyebrow"><span className="eyebrow-pulse" /> RUANG KREATIF ANAI</div>
                <WordTitle
                  as="h1"
                  className="hero-title"
                  text="Ide kreatifmu, jadi karya yang siap dibagikan."
                />
                <p className="hero-description">
                  Mulai dari satu ide. AnAI membantumu memahami proses editing dan menyiapkan langkah berikutnya.
                </p>
                <div className="hero-actions">
                  <AnimatedLink
                    href="#video"
                    className="button-primary"
                    reduceMotion={reduceMotion}
                    onClick={() => chooseNav("video")}
                  >
                    <WandSparkles size={17} />
                    Mulai berkarya
                    <ArrowRight size={16} />
                  </AnimatedLink>
                  <a className="button-text" href="#academy" onClick={() => chooseNav("academy")}>
                    Lihat cara kerja <ArrowUpRight size={15} />
                  </a>
                </div>
                <div className="hero-footnote"><Check size={14} /> Proses kreatif tetap dalam kendalimu</div>
              </div>

              <motion.div
                className="hero-preview-wrap"
                initial={reduceMotion ? false : { opacity: 0, y: 18, scale: 0.985 }}
                animate={{ opacity: 1, y: 0, scale: 1 }}
                transition={{ duration: reduceMotion ? 0 : 0.7, delay: reduceMotion ? 0 : 0.16, ease: "easeOut" }}
              >
                <div className="preview-glow" />
                <div className="preview-card">
                  <div className="preview-card-top">
                    <div className="preview-label"><span className="live-dot" /> AI REFERENCE STUDIO</div>
                    <button className="preview-menu" aria-label="Pilihan preview"><MoreHorizontal size={18} /></button>
                  </div>
                  <div className="preview-scene">
                    <div className="scene-orb scene-orb-one" />
                    <div className="scene-orb scene-orb-two" />
                    <div className="scene-grain" />
                    <div className="scene-caption"><span>01 / 04</span><span>VISUAL STUDY</span></div>
                    <div className="scene-subject">
                      <span className="subject-head" />
                      <span className="subject-body" />
                    </div>
                    <motion.button
                      className="scene-play"
                      type="button"
                      aria-label="Putar preview"
                      whileHover={reduceMotion ? undefined : { scale: 1.08 }}
                      whileTap={reduceMotion ? undefined : { scale: 0.94 }}
                    >
                      <Play size={18} fill="currentColor" />
                    </motion.button>
                    <span className="scene-duration">0:18</span>
                  </div>
                  <div className="preview-card-bottom">
                    <div className="preview-project-copy">
                      <span className="preview-project-kicker">CONTOH ALUR</span>
                      <strong>Reference to story</strong>
                    </div>
                    <div className="preview-timeline" aria-hidden="true">
                      <span /><span /><span /><span /><span /><span /><span /><span /><span />
                    </div>
                    <div className="preview-meta"><span><Clock3 size={13} /> 18s</span><span>9:16</span></div>
                  </div>
                </div>
                <div className="floating-note"><span><Sparkles size={14} /></span><div><strong>Mulai dari referensi</strong><small>Jadikan inspirasi sebagai arah</small></div><ArrowUpRight size={15} /></div>
              </motion.div>

              <div className="hero-orbit hero-orbit-a" />
              <div className="hero-orbit hero-orbit-b" />
            </section>

            <section className="welcome-strip" aria-label="Ringkasan AnAI">
              <div className="welcome-message">
                <span className="welcome-icon"><Zap size={17} fill="currentColor" /></span>
                <span><strong>Ruang untuk bereksperimen.</strong> Pilih alat, pelajari prosesnya, lalu sempurnakan hasilmu.</span>
              </div>
              <span className="welcome-status"><span /> Studio siap digunakan</span>
            </section>

            <section className="content-section tools-section" aria-labelledby="tools-heading">
              <div className="section-heading-row">
                <div>
                  <span className="section-kicker">MULAI DI SINI</span>
                  <WordTitle id="tools-heading" text="Apa yang ingin kamu buat?" className="section-title" />
                  <p className="section-description">Pilih ruang kerja yang sesuai dengan idemu hari ini.</p>
                </div>
                <a className="subtle-link desktop-only" href="#templates" onClick={() => chooseNav("templates")}>
                  Lihat semua fitur <ArrowRight size={15} />
                </a>
              </div>

              <div className="tool-grid" data-reveal-group>
                {quickTools.map((tool) => {
                  const Icon = tool.icon;
                  return (
                    <motion.div
                      className={`tool-card-shell tool-card-shell-${tool.id}`}
                      key={tool.id}
                      whileHover={reduceMotion ? undefined : { y: -7, rotateX: 1, rotateY: -1.2, scale: 1.006 }}
                      transition={{ type: "spring", stiffness: 300, damping: 24 }}
                    >
                      <article className={"tool-card " + tool.className} data-animate-item id={tool.id}>
                        <div className="tool-card-top">
                          <span className="tool-icon"><Icon size={19} strokeWidth={1.8} /></span>
                          <span className="tool-badge">{tool.badge}</span>
                        </div>
                        <span className="tool-category">{tool.category}</span>
                        <h3>{tool.title}</h3>
                        <p>{tool.description}</p>
                        <a href="#projects" className="tool-action" onClick={() => chooseNav("projects")}>
                          {tool.action}<ArrowRight size={15} />
                        </a>
                        <div className={`tool-art tool-art-${tool.id}`} aria-hidden="true">
                          <span className="tool-art-backdrop" />
                          <span className="tool-art-orbit" />
                          <span className="tool-art-label">{tool.id === "video" ? "MOTION STUDY" : tool.id === "photo" ? "COLOR STUDY" : "CREATOR PICK"}</span>
                          <span className="tool-art-frame"><span className="tool-art-subject" /></span>
                          <span className="tool-art-play"><Play size={12} fill="currentColor" /></span>
                          <span className="tool-art-track"><i /><i /><i /><i /><i /></span>
                        </div>
                        <div className="tool-decoration" aria-hidden="true"><span /><span /><span /></div>
                      </article>
                    </motion.div>
                  );
                })}
              </div>
            </section>

            <section className="content-section workflow-section" id="workflow" aria-labelledby="workflow-heading">
              <div className="section-heading-row workflow-heading-row">
                <div>
                  <span className="section-kicker">ALUR YANG LEBIH JELAS</span>
                  <WordTitle id="workflow-heading" text="Dari inspirasi jadi ceritamu." className="section-title" />
                  <p className="section-description">AnAI membantu memecah proses editing menjadi langkah yang mudah diikuti.</p>
                </div>
                <span className="workflow-chip"><Sparkles size={14} /> Dibuat untuk belajar sambil berkarya</span>
              </div>

              <div className="workflow-grid" data-reveal-group>
                <article className="workflow-card" data-animate-item>
                  <span className="workflow-number">01</span>
                  <div className="workflow-icon workflow-icon-purple"><Video size={20} /></div>
                  <h3>Tambahkan referensi</h3>
                  <p>Pilih contoh video atau foto yang memberi gambaran gaya yang kamu suka.</p>
                  <span className="workflow-line" />
                </article>
                <article className="workflow-card" data-animate-item>
                  <span className="workflow-number">02</span>
                  <div className="workflow-icon workflow-icon-coral"><WandSparkles size={20} /></div>
                  <h3>Pelajari arah edit</h3>
                  <p>AI membantu menguraikan ritme, nuansa, dan pilihan visual dari referensi.</p>
                  <span className="workflow-line" />
                </article>
                <article className="workflow-card" data-animate-item>
                  <span className="workflow-number">03</span>
                  <div className="workflow-icon workflow-icon-mint"><Settings2 size={20} /></div>
                  <h3>Sempurnakan sendiri</h3>
                  <p>Atur lagi efek, transisi, dan detailnya sesuai selera kreatifmu.</p>
                  <span className="workflow-line" />
                </article>
              </div>
            </section>

            <section className="content-section lower-grid-section">
              <div className="academy-panel" id="academy">
                <div className="academy-panel-header">
                  <div>
                    <span className="section-kicker">ANAI ACADEMY</span>
                    <WordTitle text="Belajar sedikit demi sedikit." className="section-title" />
                    <p className="section-description">Tips singkat untuk membuat setiap edit terasa lebih terarah.</p>
                  </div>
                  <div className="academy-stamp"><BookOpen size={19} /></div>
                </div>
                <div className="lesson-list" data-reveal-group>
                  {lessons.map((lesson) => (
                    <a className="lesson-row" href="#help" key={lesson.number} data-animate-item>
                      <span className={"lesson-number lesson-" + lesson.color}>{lesson.number}</span>
                      <span className="lesson-title">{lesson.title}<small><Clock3 size={12} /> {lesson.duration} · Pemula</small></span>
                      <ArrowUpRight size={16} className="lesson-arrow" />
                    </a>
                  ))}
                </div>
                <a href="#help" className="academy-footer-link">Buka semua materi <ArrowRight size={15} /></a>
              </div>

              <div className="projects-panel" id="projects">
                <div className="projects-header">
                  <div>
                    <span className="section-kicker">RUANG KERJAMU</span>
                    <WordTitle text="Proyek terbaru" className="section-title" />
                  </div>
                  <button className="icon-button small-icon-button" aria-label="Pilihan proyek"><MoreHorizontal size={18} /></button>
                </div>
                <div className="empty-projects">
                  <div className="empty-project-art"><span className="empty-art-back" /><span className="empty-art-front"><Plus size={20} /></span><span className="empty-art-spark"><Sparkles size={14} /></span></div>
                  <strong>Ruang ini siap untuk ide pertamamu</strong>
                  <p>Mulai proyek baru dan simpan progres kreatifmu di sini.</p>
                  <motion.a
                    href="#video"
                    className="button-secondary"
                    onClick={() => chooseNav("video")}
                    whileHover={reduceMotion ? undefined : { y: -2 }}
                    whileTap={reduceMotion ? undefined : { scale: 0.98 }}
                  >
                    <Plus size={16} /> Buat proyek baru
                  </motion.a>
                </div>
                <div className="projects-footer"><span><FolderKanban size={14} /> Semua proyek tersimpan di ruang kerjamu</span><ChevronRight size={15} /></div>
              </div>
            </section>

            <section className="settings-strip" id="settings">
              <div className="settings-strip-icon"><Settings2 size={17} /></div>
              <div className="settings-strip-copy"><strong>Pengaturan ruang kerja</strong><span>Atur preferensi tampilan dan akunmu.</span></div>
              <span className="theme-pill"><span /> Tema gelap</span>
              <a href="#dashboard" className="settings-open" onClick={() => chooseNav("settings")}>Buka pengaturan <ArrowRight size={14} /></a>
            </section>

            <footer className="page-footer" id="help">
              <span>© 2026 AnAI Studio</span>
              <span>Dibuat untuk membantu ide bergerak.</span>
              <a href="#dashboard">Kembali ke atas <ArrowDownRight size={13} /></a>
            </footer>
          </div>
        </ScrollMotion>
      </main>
    </div>
  );
}
