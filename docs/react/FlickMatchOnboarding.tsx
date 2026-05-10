'use client';

import React, { startTransition, useRef, useState } from 'react';
import type { TouchEvent } from 'react';

type FlickMatchOnboardingProps = {
  className?: string;
  initialScreen?: number;
  onComplete?: () => void;
};

const slides = [
  {
    title: 'Discover, Create, Enjoy',
    description:
      'Dive into a world of curated cinema and anime. Find your next favorite story without the endless scrolling.',
    cta: 'Next',
  },
  {
    title: 'Swipe to Match',
    description:
      "Discover your next favorite film. Swipe right to build your taste profile, or left to pass. We'll handle the rest.",
    cta: 'Next',
  },
  {
    title: 'Your Watchlist, Simplified',
    description:
      "Build a custom list of films and shows you love. We'll curate the chaos into a serene collection just for you.",
    cta: 'Get Started',
  },
] as const;

const swipeThreshold = 52;

export function FlickMatchOnboarding({
  className,
  initialScreen = 0,
  onComplete,
}: FlickMatchOnboardingProps) {
  const [activeIndex, setActiveIndex] = useState(
    Math.min(Math.max(initialScreen, 0), slides.length - 1),
  );
  const touchStartXRef = useRef<number | null>(null);
  const touchDeltaXRef = useRef(0);

  const goTo = (nextIndex: number) => {
    const bounded = Math.min(Math.max(nextIndex, 0), slides.length - 1);
    startTransition(() => setActiveIndex(bounded));
  };

  const goNext = () => {
    if (activeIndex === slides.length - 1) {
      onComplete?.();
      return;
    }
    goTo(activeIndex + 1);
  };

  const goBack = () => goTo(activeIndex - 1);
  const skipToEnd = () => goTo(slides.length - 1);

  const handleTouchStart = (event: TouchEvent<HTMLDivElement>) => {
    touchStartXRef.current = event.changedTouches[0]?.clientX ?? null;
    touchDeltaXRef.current = 0;
  };

  const handleTouchMove = (event: TouchEvent<HTMLDivElement>) => {
    if (touchStartXRef.current === null) return;
    touchDeltaXRef.current =
      (event.changedTouches[0]?.clientX ?? touchStartXRef.current) -
      touchStartXRef.current;
  };

  const handleTouchEnd = () => {
    const delta = touchDeltaXRef.current;

    if (Math.abs(delta) >= swipeThreshold) {
      if (delta < 0 && activeIndex < slides.length - 1) {
        goTo(activeIndex + 1);
      }

      if (delta > 0 && activeIndex > 0) {
        goTo(activeIndex - 1);
      }
    }

    touchStartXRef.current = null;
    touchDeltaXRef.current = 0;
  };

  return (
    <div className={['fm-onboarding-root', className].filter(Boolean).join(' ')}>
      <style>{componentStyles}</style>

      <div className="fm-device">
        <div
          className="fm-track"
          style={{ transform: `translate3d(-${activeIndex * 100}%, 0, 0)` }}
          onTouchEnd={handleTouchEnd}
          onTouchMove={handleTouchMove}
          onTouchStart={handleTouchStart}
        >
          <section className="fm-screen fm-screen-one">
            <div className="fm-screen-inner">
              <div className="fm-brand-wrap">
                <span className="fm-brand">FlickMatch</span>
              </div>

              <HeroArtwork />

              <div className="fm-copy fm-copy-hero">
                <h2>{slides[0].title}</h2>
                <p>{slides[0].description}</p>
              </div>

              <div className="fm-bottom-stack">
                <Pagination
                  activeIndex={activeIndex}
                  count={slides.length}
                  onSelect={goTo}
                />
                <PrimaryButton label={slides[0].cta} onClick={goNext} />
              </div>
            </div>
          </section>

          <section className="fm-screen fm-screen-two">
            <div className="fm-screen-inner">
              <TopNavigation
                activeIndex={activeIndex}
                count={slides.length}
                onBack={goBack}
                onSelect={goTo}
                onSkip={skipToEnd}
                showBack
              />

              <SwipeArtwork />

              <div className="fm-copy">
                <h2>{slides[1].title}</h2>
                <p>{slides[1].description}</p>
              </div>

              <div className="fm-bottom-stack">
                <PrimaryButton label={slides[1].cta} onClick={goNext} />
              </div>
            </div>
          </section>

          <section className="fm-screen fm-screen-three">
            <div className="fm-screen-inner fm-screen-inner-watchlist">
              <TopNavigation
                activeIndex={activeIndex}
                count={slides.length}
                onBack={goBack}
                onSelect={goTo}
                onSkip={skipToEnd}
                showBack
              />

              <WatchlistArtwork />

              <div className="fm-copy">
                <h2>{slides[2].title}</h2>
                <p>{slides[2].description}</p>
              </div>

              <div className="fm-bottom-stack">
                <PrimaryButton label={slides[2].cta} onClick={goNext} />
              </div>
            </div>
          </section>
        </div>
      </div>
    </div>
  );
}

function TopNavigation({
  activeIndex,
  count,
  onBack,
  onSelect,
  onSkip,
  showBack,
}: {
  activeIndex: number;
  count: number;
  onBack: () => void;
  onSelect: (index: number) => void;
  onSkip: () => void;
  showBack?: boolean;
}) {
  return (
    <div className="fm-top-nav">
      <button
        aria-label="Go back"
        className="fm-nav-hit fm-nav-back"
        onClick={onBack}
        type="button"
      >
        {showBack ? <ArrowLeftIcon /> : <span className="fm-nav-placeholder" />}
      </button>

      <Pagination activeIndex={activeIndex} count={count} onSelect={onSelect} />

      <button className="fm-skip" onClick={onSkip} type="button">
        Skip
      </button>
    </div>
  );
}

function Pagination({
  activeIndex,
  count,
  onSelect,
}: {
  activeIndex: number;
  count: number;
  onSelect: (index: number) => void;
}) {
  return (
    <div aria-label="Onboarding progress" className="fm-pagination" role="tablist">
      {Array.from({ length: count }).map((_, index) => {
        const isActive = index === activeIndex;
        return (
          <button
            aria-label={`Go to screen ${index + 1}`}
            aria-selected={isActive}
            className={isActive ? 'fm-dot is-active' : 'fm-dot'}
            key={index}
            onClick={() => onSelect(index)}
            role="tab"
            type="button"
          />
        );
      })}
    </div>
  );
}

function PrimaryButton({
  label,
  onClick,
}: {
  label: string;
  onClick: () => void;
}) {
  return (
    <button className="fm-primary-button" onClick={onClick} type="button">
      <span>{label}</span>
      {label !== 'Get Started' ? <span className="fm-primary-arrow">→</span> : null}
    </button>
  );
}

function HeroArtwork() {
  return (
    <div className="fm-hero-art">
      <div className="fm-soft-orb fm-soft-orb-one" />
      <div className="fm-soft-orb fm-soft-orb-two" />
      <div className="fm-soft-orb fm-soft-orb-three" />

      <div className="fm-hero-phone">
        <div className="fm-hero-phone-rails" />
        <div className="fm-hero-phone-content">
          <HealthScorePanel />

          <div className="fm-action-row">
            <button className="fm-mini-pill" type="button">
              Plan check-up
            </button>
            <div className="fm-mini-icons">
              <span className="fm-mini-icon">
                <HeartIcon />
              </span>
              <span className="fm-mini-icon">
                <FilmStripIcon />
              </span>
              <span className="fm-mini-icon">
                <SendIcon />
              </span>
            </div>
          </div>

          <div className="fm-assistant-card">
            <span className="fm-assistant-label">Daily assistant</span>
            <p>
              Taigo, your health score goes down <strong>28%</strong> last week
            </p>
            <button className="fm-discuss-pill" type="button">
              Let&apos;s discuss
            </button>
            <div className="fm-assistant-shape" />
          </div>
        </div>
      </div>

      <div className="fm-floating-badge fm-badge-top">
        <ClapperboardIcon />
      </div>
      <div className="fm-floating-badge fm-badge-right">
        <MasksIcon />
      </div>
      <div className="fm-floating-badge fm-badge-left">
        <FilmStripIcon />
      </div>
    </div>
  );
}

function HealthScorePanel() {
  return (
    <div className="fm-health-panel">
      <div className="fm-score-wheel">
        <span className="fm-score-chip fm-score-chip-blue">◌</span>
        <span className="fm-score-chip fm-score-chip-pink">♡</span>
        <span className="fm-score-chip fm-score-chip-yellow">✦</span>
        <span className="fm-score-chip fm-score-chip-green">⌘</span>

        <div className="fm-score-core">
          <div className="fm-score-number">8.8</div>
          <div className="fm-score-caption">
            your health score <span>ⓘ</span>
          </div>
        </div>
      </div>
    </div>
  );
}

function SwipeArtwork() {
  return (
    <div className="fm-swipe-art">
      <div className="fm-stack-card fm-stack-card-left">
        <MiniPosterShell tone="gold" />
      </div>
      <div className="fm-stack-card fm-stack-card-right">
        <MiniPosterShell tone="paper" />
      </div>

      <div className="fm-foreground-card">
        <div className="fm-card-preview">
          <div className="fm-preview-glow" />
          <div className="fm-preview-wheel">
            <div className="fm-preview-wheel-number">8.8</div>
            <span className="fm-preview-dot fm-preview-dot-yellow" />
            <span className="fm-preview-dot fm-preview-dot-green" />
            <span className="fm-preview-dot fm-preview-dot-blue" />
            <span className="fm-preview-dot fm-preview-dot-pink" />
          </div>

          <div className="fm-preview-footer">
            <button className="fm-mini-pill fm-mini-pill-dark" type="button">
              Plan check-up
            </button>
            <div className="fm-preview-icons">
              <span>♡</span>
              <span>⌂</span>
              <span>➤</span>
            </div>
          </div>

          <div className="fm-preview-message">
            <span>Daily assistant</span>
            <p>
              Taigo, your health score goes down <strong>28%</strong> last week
            </p>
          </div>

          <div className="fm-rating-chip">8.8</div>
        </div>

        <div className="fm-movie-meta">
          <h3>The Grand Budapest Hotel</h3>
          <p>Comedy, Drama • 2014</p>
        </div>
      </div>
    </div>
  );
}

function MiniPosterShell({ tone }: { tone: 'gold' | 'paper' }) {
  return (
    <div className={`fm-mini-poster fm-mini-poster-${tone}`}>
      <div className="fm-mini-poster-header" />
      <div className="fm-mini-poster-copy">
        <span className="fm-mini-poster-line fm-mini-poster-line-long" />
        <span className="fm-mini-poster-line" />
        <span className="fm-mini-poster-line fm-mini-poster-line-short" />
      </div>
    </div>
  );
}

function WatchlistArtwork() {
  return (
    <div className="fm-watchlist-art">
      <div className="fm-watch-blob" />

      <div className="fm-watch-collage">
        <div className="fm-watch-note-stack">
          <div className="fm-watch-note fm-watch-note-olive">
            <span />
            <span />
          </div>
          <div className="fm-watch-note fm-watch-note-paper">
            Get the keys,<br />your room is ready
          </div>
          <div className="fm-watch-note fm-watch-note-pink">
            <span />
            <span />
          </div>
        </div>

        <MiniPhone variant="home" />
        <MiniPhone variant="activities" />
        <MiniPhone variant="audience" />
      </div>

      <div className="fm-watch-badge fm-watch-badge-star">★</div>
      <div className="fm-watch-badge fm-watch-badge-heart">♡</div>
    </div>
  );
}

function MiniPhone({
  variant,
}: {
  variant: 'home' | 'activities' | 'audience';
}) {
  return (
    <div className={`fm-mini-phone fm-mini-phone-${variant}`}>
      <div className="fm-mini-phone-notch" />
      <div className="fm-mini-phone-screen">
        {variant === 'home' ? (
          <>
            <div className="fm-mini-home-top">
              <span className="fm-mini-app-title">Home</span>
              <div className="fm-mini-home-bubbles">
                <span />
                <span />
              </div>
            </div>
            <h4>Discover, Create, Enjoy</h4>
            <div className="fm-mini-tabs">
              <span className="is-active">Comments</span>
              <span>Create</span>
            </div>
            <div className="fm-mini-home-cards">
              <div className="fm-mini-home-card fm-mini-home-card-pink" />
              <div className="fm-mini-home-card fm-mini-home-card-blue" />
              <div className="fm-mini-home-list">
                <span />
                <span />
                <span />
              </div>
            </div>
          </>
        ) : null}

        {variant === 'activities' ? (
          <>
            <div className="fm-mini-green-drip" />
            <h4>Activities just for your taste</h4>
            <div className="fm-activity-board">
              <div className="fm-ticket fm-ticket-pink">Festival</div>
              <div className="fm-ticket fm-ticket-yellow">Opera</div>
              <div className="fm-activity-orb" />
              <div className="fm-activity-note">Charity event</div>
              <button type="button">Start →</button>
            </div>
          </>
        ) : null}

        {variant === 'audience' ? (
          <>
            <div className="fm-mini-audience-header">
              <span>Date</span>
              <span>Time</span>
            </div>
            <div className="fm-mini-audience-icons">
              <span>✿</span>
              <span>☼</span>
            </div>
            <h4>Audience Flow</h4>
            <div className="fm-mini-week">
              <span>MO</span>
              <span>TU</span>
              <span>WE</span>
              <span>TH</span>
              <span>FR</span>
            </div>
            <div className="fm-audience-chart">
              <span />
              <span />
              <span />
              <div className="fm-audience-bar" />
            </div>
          </>
        ) : null}
      </div>
    </div>
  );
}

function ArrowLeftIcon() {
  return (
    <svg fill="none" viewBox="0 0 24 24">
      <path
        d="M14.5 5.5L8 12l6.5 6.5"
        stroke="currentColor"
        strokeLinecap="round"
        strokeLinejoin="round"
        strokeWidth="2.2"
      />
    </svg>
  );
}

function HeartIcon() {
  return (
    <svg fill="none" viewBox="0 0 24 24">
      <path
        d="M12 20.2s-6.9-4.26-6.9-9.3c0-2.43 1.92-4.4 4.3-4.4 1.34 0 2.62.63 3.43 1.7.81-1.07 2.09-1.7 3.43-1.7 2.38 0 4.3 1.97 4.3 4.4 0 5.04-6.9 9.3-6.9 9.3Z"
        stroke="currentColor"
        strokeLinecap="round"
        strokeLinejoin="round"
        strokeWidth="1.85"
      />
    </svg>
  );
}

function ClapperboardIcon() {
  return (
    <svg fill="none" viewBox="0 0 24 24">
      <path
        d="M4 9.2h16v8.4a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V9.2Z"
        fill="currentColor"
      />
      <path
        d="M5.1 4.4h13.8A1.1 1.1 0 0 1 20 5.5v3.2H4V5.5a1.1 1.1 0 0 1 1.1-1.1Z"
        fill="currentColor"
      />
      <path d="M7.4 4.4l2.2 4.3M12 4.4l2.2 4.3M16.6 4.4l2.2 4.3" stroke="#fff7ec" strokeWidth="1.1" />
    </svg>
  );
}

function MasksIcon() {
  return (
    <svg fill="none" viewBox="0 0 24 24">
      <path
        d="M6.2 5.3c3.2.1 4.6 1 5.8 1.7.9-.55 2.53-1.6 5.8-1.7.52 1.6.7 3.4.4 5.05-.5 2.86-2.35 5.28-4.96 6.56-.55.27-.95.34-1.24.34-.3 0-.7-.07-1.24-.34-2.6-1.28-4.46-3.7-4.96-6.56-.3-1.65-.12-3.45.38-5.05Z"
        stroke="currentColor"
        strokeLinejoin="round"
        strokeWidth="1.55"
      />
      <path
        d="M9.2 10.2h.01M14.7 10.2h.01M8.8 13.2c.77.8 1.84 1.2 3.22 1.2 1.4 0 2.47-.4 3.23-1.2"
        stroke="currentColor"
        strokeLinecap="round"
        strokeWidth="1.55"
      />
    </svg>
  );
}

function FilmStripIcon() {
  return (
    <svg fill="none" viewBox="0 0 24 24">
      <rect
        fill="currentColor"
        height="14"
        rx="2.3"
        width="15.5"
        x="4.25"
        y="5"
      />
      <path
        d="M8.5 5v14M15.5 5v14M4.25 8h4.25M4.25 12h4.25M4.25 16h4.25M15.5 8h4.25M15.5 12h4.25M15.5 16h4.25"
        stroke="#fff7ec"
        strokeWidth="1.15"
      />
    </svg>
  );
}

function SendIcon() {
  return (
    <svg fill="none" viewBox="0 0 24 24">
      <path
        d="M20 4 10 14M20 4l-6.6 16-3.2-6.2L4 10.6 20 4Z"
        stroke="currentColor"
        strokeLinejoin="round"
        strokeWidth="1.75"
      />
    </svg>
  );
}

const componentStyles = `
.fm-onboarding-root {
  --fm-black: #151418;
  --fm-body: #6c6771;
  --fm-soft-gray: #d7d3d5;
  --fm-card-shadow: 0 24px 54px rgba(33, 24, 26, 0.12);
  --fm-soft-shadow: 0 18px 34px rgba(44, 27, 30, 0.08);
  --fm-display: "Syne", "Avenir Next Condensed", "Helvetica Neue", sans-serif;
  --fm-body-font: "Manrope", "Avenir Next", "Segoe UI", sans-serif;
  display: grid;
  place-items: center;
  width: min(100%, 430px);
  margin: 0 auto;
  color: var(--fm-black);
}

.fm-onboarding-root * {
  box-sizing: border-box;
}

.fm-device {
  position: relative;
  width: min(390px, 100vw);
  height: min(844px, 100dvh);
  min-height: 780px;
  overflow: hidden;
  border-radius: 42px;
  background: #fcf7f0;
  box-shadow: 0 20px 80px rgba(43, 29, 31, 0.18);
}

.fm-track {
  display: flex;
  width: 300%;
  height: 100%;
  transition: transform 520ms cubic-bezier(0.22, 1, 0.36, 1);
  touch-action: pan-y;
}

.fm-screen {
  position: relative;
  width: 33.333333%;
  height: 100%;
  overflow: hidden;
}

.fm-screen::before,
.fm-screen::after {
  content: "";
  position: absolute;
  border-radius: 999px;
  filter: blur(6px);
  pointer-events: none;
}

.fm-screen-one {
  background: linear-gradient(180deg, #f2c5b7 0%, #f7dcc8 40%, #fbf2e3 100%);
}

.fm-screen-one::before {
  width: 200px;
  height: 200px;
  left: -68px;
  top: 78px;
  background: rgba(255, 244, 219, 0.58);
}

.fm-screen-one::after {
  width: 180px;
  height: 180px;
  right: -42px;
  bottom: 96px;
  background: rgba(255, 240, 213, 0.62);
}

.fm-screen-two {
  background:
    linear-gradient(180deg, rgba(248, 224, 229, 0.96) 0%, rgba(248, 241, 245, 0.88) 34%, #ffffff 64%),
    linear-gradient(160deg, #f6d8de 0%, #fffefc 100%);
}

.fm-screen-two::before {
  width: 220px;
  height: 220px;
  left: -94px;
  top: 205px;
  background: rgba(255, 225, 233, 0.52);
}

.fm-screen-two::after {
  width: 220px;
  height: 220px;
  right: -105px;
  bottom: 180px;
  background: rgba(241, 241, 241, 0.85);
}

.fm-screen-three {
  background: linear-gradient(135deg, #dec8bf 0%, #eadfca 58%, #efe5d3 100%);
}

.fm-screen-three::before {
  width: 210px;
  height: 210px;
  top: -42px;
  right: -40px;
  background: rgba(255, 247, 226, 0.38);
}

.fm-screen-three::after {
  width: 185px;
  height: 185px;
  bottom: 178px;
  left: -62px;
  background: rgba(248, 240, 224, 0.42);
}

.fm-screen-inner {
  position: relative;
  z-index: 1;
  display: flex;
  flex-direction: column;
  height: 100%;
  padding: 28px 30px 30px;
}

.fm-screen-inner-watchlist {
  padding-top: 24px;
}

.fm-brand-wrap {
  display: flex;
  justify-content: center;
  padding-top: 8px;
}

.fm-brand {
  font-family: var(--fm-display);
  font-size: 2.25rem;
  font-weight: 800;
  letter-spacing: -0.06em;
}

.fm-top-nav {
  display: grid;
  grid-template-columns: 48px 1fr auto;
  align-items: center;
  gap: 12px;
  min-height: 44px;
}

.fm-nav-hit,
.fm-skip,
.fm-dot,
.fm-primary-button,
.fm-mini-pill,
.fm-discuss-pill,
.fm-mini-phone button {
  border: 0;
  appearance: none;
  background: transparent;
  cursor: pointer;
}

.fm-nav-hit {
  display: grid;
  place-items: center;
  width: 40px;
  height: 40px;
  color: var(--fm-black);
  padding: 0;
}

.fm-nav-hit svg {
  width: 22px;
  height: 22px;
}

.fm-nav-placeholder {
  display: block;
  width: 20px;
  height: 20px;
}

.fm-skip {
  color: var(--fm-body);
  font-family: var(--fm-body-font);
  font-size: 1.05rem;
  font-weight: 500;
  padding: 0;
}

.fm-pagination {
  display: flex;
  justify-content: center;
  gap: 10px;
}

.fm-dot {
  width: 32px;
  height: 12px;
  border-radius: 999px;
  padding: 0;
  background: #d9d6d8;
  transition: transform 240ms ease, background-color 240ms ease, width 240ms ease;
}

.fm-dot.is-active {
  width: 48px;
  background: #0d0c10;
}

.fm-copy {
  display: flex;
  flex-direction: column;
  gap: 16px;
  align-items: center;
  text-align: center;
  margin-top: 22px;
}

.fm-copy-hero {
  margin-top: 18px;
}

.fm-copy h2 {
  margin: 0;
  max-width: 320px;
  color: var(--fm-black);
  font-family: var(--fm-display);
  font-size: 3.15rem;
  line-height: 0.97;
  letter-spacing: -0.08em;
  font-weight: 820;
  text-wrap: balance;
}

.fm-screen-two .fm-copy h2,
.fm-screen-three .fm-copy h2 {
  font-size: 3rem;
}

.fm-copy p {
  margin: 0;
  max-width: 318px;
  color: var(--fm-body);
  font-family: var(--fm-body-font);
  font-size: 1.05rem;
  line-height: 1.62;
  font-weight: 500;
  text-wrap: balance;
}

.fm-bottom-stack {
  margin-top: auto;
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.fm-primary-button {
  width: 100%;
  min-height: 72px;
  padding: 0 30px;
  border-radius: 999px;
  background: #050507;
  color: #ffffff;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 12px;
  font-family: var(--fm-body-font);
  font-size: 1.15rem;
  font-weight: 700;
  letter-spacing: -0.03em;
  box-shadow: 0 18px 30px rgba(7, 7, 9, 0.18);
}

.fm-primary-arrow {
  font-size: 1.45rem;
  line-height: 1;
}

.fm-hero-art {
  position: relative;
  height: 374px;
  margin-top: 26px;
}

.fm-soft-orb {
  position: absolute;
  border-radius: 999px;
  filter: blur(2px);
  opacity: 0.8;
}

.fm-soft-orb-one {
  width: 150px;
  height: 150px;
  top: -24px;
  left: -38px;
  background: rgba(255, 239, 216, 0.64);
}

.fm-soft-orb-two {
  width: 138px;
  height: 138px;
  right: -20px;
  top: 132px;
  background: rgba(248, 210, 223, 0.46);
}

.fm-soft-orb-three {
  width: 122px;
  height: 122px;
  left: 22px;
  bottom: -22px;
  background: rgba(255, 248, 228, 0.54);
}

.fm-hero-phone {
  position: absolute;
  inset: 0 26px 0 26px;
  border-radius: 40px;
  background: linear-gradient(180deg, #fff8ef 0%, #fdf5e8 100%);
  box-shadow: var(--fm-card-shadow);
}

.fm-hero-phone-rails::before,
.fm-hero-phone-rails::after {
  content: "";
  position: absolute;
  top: 22px;
  bottom: 22px;
  width: 5px;
  border-radius: 999px;
  background: rgba(21, 20, 24, 0.92);
}

.fm-hero-phone-rails::before {
  left: 14px;
}

.fm-hero-phone-rails::after {
  right: 14px;
}

.fm-hero-phone-content {
  position: relative;
  display: flex;
  flex-direction: column;
  gap: 18px;
  height: 100%;
  padding: 26px 28px 24px;
}

.fm-health-panel {
  display: grid;
  place-items: center;
  padding-top: 4px;
}

.fm-score-wheel {
  position: relative;
  width: 232px;
  height: 232px;
  border-radius: 50%;
  background:
    radial-gradient(circle at center, rgba(255, 248, 235, 0.98) 0 56%, transparent 56.5%),
    conic-gradient(
      from 224deg,
      #f4d567 0deg 52deg,
      transparent 52deg 82deg,
      #c7d88f 82deg 133deg,
      transparent 133deg 186deg,
      #b6cff7 186deg 268deg,
      transparent 268deg 312deg,
      #f2a7d5 312deg 360deg
    );
  box-shadow: inset 0 0 0 22px rgba(255, 248, 235, 0.96);
}

.fm-score-core {
  position: absolute;
  inset: 42px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  border-radius: 50%;
  background: rgba(255, 249, 240, 0.92);
}

.fm-score-number {
  font-family: var(--fm-display);
  font-size: 4.6rem;
  line-height: 0.95;
  letter-spacing: -0.08em;
}

.fm-score-caption {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  margin-top: 8px;
  color: #7a7478;
  font-family: var(--fm-body-font);
  font-size: 0.92rem;
  font-weight: 600;
}

.fm-score-chip {
  position: absolute;
  display: grid;
  place-items: center;
  width: 34px;
  height: 34px;
  border-radius: 50%;
  font-size: 0.9rem;
  font-weight: 700;
  box-shadow: 0 10px 18px rgba(26, 20, 23, 0.09);
}

.fm-score-chip-yellow {
  top: 22px;
  left: 38px;
  background: #f3d868;
}

.fm-score-chip-green {
  top: 56px;
  right: 24px;
  background: #bfd98d;
}

.fm-score-chip-blue {
  left: 34px;
  bottom: 48px;
  background: #bfd2f6;
}

.fm-score-chip-pink {
  right: 34px;
  bottom: 36px;
  background: #f3badc;
}

.fm-action-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 14px;
}

.fm-mini-pill {
  padding: 12px 18px;
  border-radius: 999px;
  background: #070709;
  color: #ffffff;
  font-family: var(--fm-body-font);
  font-size: 0.88rem;
  font-weight: 700;
  letter-spacing: -0.03em;
  box-shadow: 0 12px 16px rgba(10, 9, 12, 0.12);
}

.fm-mini-pill-dark {
  background: #0c0a0c;
}

.fm-mini-icons {
  display: flex;
  gap: 10px;
}

.fm-mini-icon {
  width: 42px;
  height: 42px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  background: rgba(255, 255, 255, 0.76);
  color: var(--fm-black);
  box-shadow: 0 10px 14px rgba(36, 25, 28, 0.08);
}

.fm-mini-icon svg {
  width: 18px;
  height: 18px;
}

.fm-assistant-card {
  position: relative;
  overflow: hidden;
  padding: 18px 18px 20px;
  border-radius: 26px;
  background: #f1b4d2;
  box-shadow: var(--fm-soft-shadow);
}

.fm-assistant-label {
  display: inline-block;
  margin-bottom: 10px;
  color: rgba(41, 32, 38, 0.72);
  font-family: var(--fm-body-font);
  font-size: 0.82rem;
  font-weight: 700;
}

.fm-assistant-card p {
  position: relative;
  z-index: 1;
  margin: 0 0 14px;
  color: #2f262c;
  font-family: var(--fm-body-font);
  font-size: 1rem;
  line-height: 1.5;
  font-weight: 600;
}

.fm-assistant-card strong,
.fm-preview-message strong {
  color: #e36f97;
}

.fm-discuss-pill {
  position: relative;
  z-index: 1;
  padding: 10px 16px;
  border-radius: 999px;
  background: #09080b;
  color: #ffffff;
  font-family: var(--fm-body-font);
  font-size: 0.84rem;
  font-weight: 700;
}

.fm-assistant-shape {
  position: absolute;
  right: -8px;
  bottom: -18px;
  width: 92px;
  height: 92px;
  border-radius: 28px;
  background: rgba(221, 118, 152, 0.16);
  transform: rotate(42deg);
}

.fm-floating-badge {
  position: absolute;
  display: grid;
  place-items: center;
  border-radius: 50%;
  color: #161317;
  box-shadow: 0 16px 28px rgba(39, 26, 31, 0.14);
}

.fm-floating-badge svg {
  width: 28px;
  height: 28px;
}

.fm-badge-top {
  top: 6px;
  right: 16px;
  width: 104px;
  height: 104px;
  background: rgba(255, 255, 255, 0.9);
}

.fm-badge-right {
  right: 0;
  bottom: 64px;
  width: 82px;
  height: 82px;
  background: rgba(238, 186, 214, 0.98);
}

.fm-badge-left {
  left: 6px;
  bottom: 20px;
  width: 102px;
  height: 102px;
  background: rgba(208, 189, 242, 0.94);
}

.fm-swipe-art {
  position: relative;
  height: 346px;
  margin-top: 28px;
}

.fm-stack-card {
  position: absolute;
  width: 154px;
  height: 242px;
  border-radius: 34px;
  box-shadow: 0 22px 30px rgba(47, 35, 40, 0.08);
}

.fm-stack-card-left {
  left: -58px;
  top: 104px;
  transform: rotate(-14deg);
}

.fm-stack-card-right {
  right: -56px;
  top: 92px;
  transform: rotate(13deg);
}

.fm-mini-poster {
  width: 100%;
  height: 100%;
  overflow: hidden;
  border-radius: inherit;
  background: rgba(255, 255, 255, 0.94);
}

.fm-mini-poster-gold {
  background: linear-gradient(180deg, #fbec8b 0%, #fffaf1 62%);
}

.fm-mini-poster-paper {
  background: linear-gradient(180deg, #faf4eb 0%, #ffffff 62%);
}

.fm-mini-poster-header {
  height: 56%;
  background:
    radial-gradient(circle at 22% 18%, #c5d5fb 0 16px, transparent 17px),
    radial-gradient(circle at 70% 20%, #f7d660 0 18px, transparent 19px),
    radial-gradient(circle at 80% 48%, #bfd78e 0 18px, transparent 19px),
    linear-gradient(180deg, rgba(255, 248, 233, 0.76), rgba(255, 247, 235, 0.92));
}

.fm-mini-poster-copy {
  display: grid;
  gap: 10px;
  padding: 16px;
}

.fm-mini-poster-line {
  display: block;
  height: 10px;
  border-radius: 999px;
  background: rgba(30, 25, 29, 0.12);
}

.fm-mini-poster-line-long {
  width: 84%;
}

.fm-mini-poster-line-short {
  width: 58%;
}

.fm-foreground-card {
  position: absolute;
  inset: 0 24px auto;
  overflow: visible;
  border-radius: 38px;
  background: rgba(255, 255, 255, 0.94);
  box-shadow: 0 34px 56px rgba(27, 18, 20, 0.14);
}

.fm-card-preview {
  position: relative;
  overflow: hidden;
  min-height: 238px;
  padding: 22px 22px 18px;
  border-radius: 38px 38px 0 0;
  background:
    radial-gradient(circle at 50% 35%, rgba(255, 250, 242, 0.98), rgba(255, 249, 240, 0.94) 52%, rgba(253, 247, 237, 1) 100%);
}

.fm-preview-glow {
  position: absolute;
  inset: auto -12px -28px auto;
  width: 116px;
  height: 116px;
  border-radius: 32px;
  background: rgba(241, 183, 211, 0.28);
  transform: rotate(32deg);
}

.fm-preview-wheel {
  position: relative;
  width: 100%;
  height: 146px;
  border-radius: 30px;
  background:
    radial-gradient(circle at center, transparent 0 48px, rgba(255, 248, 235, 0.94) 49px 72px, transparent 73px),
    conic-gradient(
      from 210deg,
      #f5d663 0deg 58deg,
      transparent 58deg 100deg,
      #c5d78b 100deg 152deg,
      transparent 152deg 188deg,
      #b7cef7 188deg 274deg,
      transparent 274deg 310deg,
      #f2abd5 310deg 360deg
    );
  box-shadow: inset 0 0 0 18px rgba(255, 250, 242, 0.9);
}

.fm-preview-wheel-number {
  position: absolute;
  inset: 32px 0 auto;
  text-align: center;
  font-family: var(--fm-display);
  font-size: 4rem;
  line-height: 1;
  letter-spacing: -0.09em;
}

.fm-preview-dot {
  position: absolute;
  width: 22px;
  height: 22px;
  border-radius: 50%;
}

.fm-preview-dot-yellow {
  top: 14px;
  left: 58px;
  background: #f4d862;
}

.fm-preview-dot-green {
  top: 30px;
  right: 44px;
  background: #bfd98c;
}

.fm-preview-dot-blue {
  left: 50px;
  bottom: 28px;
  background: #bed2f8;
}

.fm-preview-dot-pink {
  right: 34px;
  bottom: 20px;
  background: #f2aed8;
}

.fm-preview-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 14px;
  margin-top: 16px;
}

.fm-preview-icons {
  display: flex;
  gap: 12px;
  color: rgba(20, 17, 22, 0.8);
  font-size: 1.1rem;
}

.fm-preview-message {
  position: relative;
  z-index: 1;
  margin-top: 16px;
  padding: 16px;
  border-radius: 20px;
  background: #f1bad6;
}

.fm-preview-message span {
  display: inline-block;
  margin-bottom: 8px;
  color: rgba(43, 31, 38, 0.7);
  font-family: var(--fm-body-font);
  font-size: 0.72rem;
  font-weight: 700;
}

.fm-preview-message p {
  margin: 0;
  font-family: var(--fm-body-font);
  font-size: 0.9rem;
  line-height: 1.45;
  font-weight: 600;
  color: #2d252b;
}

.fm-rating-chip {
  position: absolute;
  top: 20px;
  right: 14px;
  width: 84px;
  height: 84px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  background: rgba(255, 255, 255, 0.96);
  color: #27232a;
  font-family: var(--fm-body-font);
  font-size: 1.55rem;
  font-weight: 600;
  box-shadow: 0 16px 24px rgba(28, 18, 22, 0.14);
  outline: 4px solid rgba(246, 201, 222, 0.82);
}

.fm-movie-meta {
  display: grid;
  gap: 8px;
  padding: 20px 22px 24px;
}

.fm-movie-meta h3 {
  margin: 0;
  font-family: var(--fm-display);
  font-size: 2rem;
  line-height: 0.98;
  letter-spacing: -0.07em;
  text-wrap: balance;
}

.fm-movie-meta p {
  margin: 0;
  font-family: var(--fm-body-font);
  color: var(--fm-body);
  font-size: 1.01rem;
  font-weight: 500;
}

.fm-watchlist-art {
  position: relative;
  height: 340px;
  margin-top: 18px;
}

.fm-watch-blob {
  position: absolute;
  inset: 16px 0 0;
  margin: 0 auto;
  width: 322px;
  height: 322px;
  border-radius: 50%;
  background: radial-gradient(circle at 50% 40%, rgba(255, 255, 255, 0.96), rgba(248, 243, 238, 0.92));
  box-shadow: inset 0 0 0 1px rgba(223, 215, 208, 0.5), 0 20px 40px rgba(91, 74, 68, 0.08);
}

.fm-watch-collage {
  position: relative;
  display: flex;
  justify-content: center;
  align-items: flex-end;
  gap: 14px;
  height: 100%;
  padding-top: 42px;
}

.fm-watch-note-stack {
  position: absolute;
  left: 8px;
  bottom: 54px;
  transform: rotate(-6deg);
  display: flex;
  align-items: flex-end;
  gap: 6px;
}

.fm-watch-note {
  border-radius: 12px;
  box-shadow: 0 18px 26px rgba(52, 36, 39, 0.12);
}

.fm-watch-note-olive {
  width: 50px;
  height: 96px;
  background: linear-gradient(180deg, #9fb36a 0%, #f8f1e8 56%);
  border-top-left-radius: 18px;
  border-top-right-radius: 18px;
  padding: 10px 8px;
  display: flex;
  flex-direction: column;
  justify-content: flex-end;
  gap: 8px;
}

.fm-watch-note-olive span,
.fm-watch-note-pink span {
  display: block;
  border-radius: 999px;
  background: rgba(22, 18, 19, 0.24);
}

.fm-watch-note-olive span:first-child,
.fm-watch-note-pink span:first-child {
  width: 12px;
  height: 12px;
}

.fm-watch-note-olive span:last-child,
.fm-watch-note-pink span:last-child {
  width: 22px;
  height: 6px;
}

.fm-watch-note-paper {
  width: 82px;
  min-height: 122px;
  padding: 14px 10px;
  background: rgba(255, 249, 239, 0.94);
  font-family: var(--fm-body-font);
  font-size: 0.72rem;
  line-height: 1.25;
  font-weight: 700;
  color: #2f262b;
  text-align: center;
}

.fm-watch-note-pink {
  width: 46px;
  height: 84px;
  padding: 10px 8px;
  background: #ee82b9;
  display: flex;
  flex-direction: column;
  justify-content: flex-end;
  gap: 8px;
}

.fm-mini-phone {
  position: relative;
  width: 88px;
  border-radius: 26px;
  padding: 6px;
  background: linear-gradient(180deg, #221d22 0%, #494147 100%);
  box-shadow: 0 24px 32px rgba(56, 38, 43, 0.18);
}

.fm-mini-phone-home {
  height: 178px;
  transform: translateY(-4px);
}

.fm-mini-phone-activities {
  width: 102px;
  height: 202px;
}

.fm-mini-phone-audience {
  height: 188px;
  transform: translateY(10px);
}

.fm-mini-phone-notch {
  position: absolute;
  top: 11px;
  left: 50%;
  width: 30px;
  height: 8px;
  border-radius: 999px;
  background: #141215;
  transform: translateX(-50%);
  z-index: 1;
}

.fm-mini-phone-screen {
  position: relative;
  width: 100%;
  height: 100%;
  overflow: hidden;
  border-radius: 20px;
  background: #fff8ef;
}

.fm-mini-phone-home .fm-mini-phone-screen {
  background: linear-gradient(180deg, #f5df67 0%, #fcf6ec 46%);
}

.fm-mini-phone-activities .fm-mini-phone-screen {
  background: linear-gradient(180deg, #fffdf9 0%, #f7f4ee 100%);
}

.fm-mini-phone-audience .fm-mini-phone-screen {
  background: linear-gradient(180deg, #f9c0dd 0%, #f8d2e8 100%);
}

.fm-mini-home-top {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 10px 10px 0;
}

.fm-mini-app-title {
  font-family: var(--fm-body-font);
  font-size: 0.46rem;
  color: rgba(26, 21, 24, 0.58);
  font-weight: 700;
}

.fm-mini-home-bubbles {
  display: flex;
  gap: 4px;
}

.fm-mini-home-bubbles span {
  width: 16px;
  height: 16px;
  border-radius: 50%;
  background: rgba(255, 253, 249, 0.68);
  box-shadow: inset 0 0 0 1px rgba(34, 27, 31, 0.08);
}

.fm-mini-phone h4 {
  margin: 8px 10px 0;
  color: #1b171b;
  font-family: var(--fm-display);
  font-size: 0.7rem;
  line-height: 0.96;
  letter-spacing: -0.05em;
}

.fm-mini-tabs {
  display: flex;
  gap: 4px;
  margin: 10px 10px 0;
}

.fm-mini-tabs span {
  border-radius: 999px;
  padding: 4px 7px;
  font-family: var(--fm-body-font);
  font-size: 0.42rem;
  font-weight: 700;
  background: rgba(255, 255, 255, 0.8);
}

.fm-mini-tabs .is-active {
  background: #0c0b0f;
  color: #ffffff;
}

.fm-mini-home-cards {
  margin-top: 10px;
}

.fm-mini-home-card {
  margin: 0 10px;
  border-radius: 10px;
}

.fm-mini-home-card-pink {
  height: 22px;
  background: #f1bad9;
}

.fm-mini-home-card-blue {
  height: 18px;
  margin-top: 6px;
  background: #bed0f6;
}

.fm-mini-home-list {
  margin: 10px;
  padding: 8px;
  border-radius: 14px;
  background: rgba(185, 204, 140, 0.92);
  display: grid;
  gap: 7px;
}

.fm-mini-home-list span {
  display: block;
  height: 12px;
  border-radius: 999px;
  background: rgba(255, 248, 239, 0.72);
}

.fm-mini-green-drip {
  position: absolute;
  top: 0;
  left: 22px;
  width: 56px;
  height: 26px;
  background: #b8d07c;
  border-bottom-left-radius: 14px;
  border-bottom-right-radius: 14px;
  clip-path: path("M0,0 H56 V14 C47,10 44,26 36,26 C26,26 25,11 18,11 C11,11 9,22 0,16 Z");
}

.fm-activity-board {
  position: relative;
  height: 126px;
  margin: 10px 8px 0;
}

.fm-ticket {
  position: absolute;
  display: grid;
  place-items: center;
  width: 42px;
  height: 64px;
  border-radius: 10px;
  font-family: var(--fm-body-font);
  font-size: 0.45rem;
  font-weight: 800;
  text-align: center;
  color: #2a2428;
  box-shadow: 0 10px 20px rgba(35, 27, 31, 0.08);
}

.fm-ticket-pink {
  left: 6px;
  top: 20px;
  background: #f0b8d8;
  transform: rotate(-28deg);
}

.fm-ticket-yellow {
  right: 4px;
  top: 14px;
  background: #f4de6d;
  transform: rotate(-10deg);
}

.fm-activity-orb {
  position: absolute;
  left: 8px;
  bottom: 24px;
  width: 66px;
  height: 66px;
  border-radius: 50%;
  background: #bed2f6;
}

.fm-activity-note {
  position: absolute;
  left: 18px;
  bottom: 30px;
  width: 70px;
  color: rgba(32, 24, 28, 0.72);
  font-family: var(--fm-body-font);
  font-size: 0.42rem;
  font-weight: 700;
}

.fm-mini-phone button {
  position: absolute;
  right: 10px;
  bottom: 10px;
  border-radius: 999px;
  background: #0f0d11;
  color: #fff;
  padding: 5px 8px;
  font-family: var(--fm-body-font);
  font-size: 0.42rem;
  font-weight: 700;
}

.fm-mini-audience-header {
  display: flex;
  justify-content: space-between;
  padding: 14px 10px 0;
  color: rgba(30, 22, 27, 0.8);
  font-family: var(--fm-body-font);
  font-size: 0.46rem;
  font-weight: 700;
}

.fm-mini-audience-icons {
  display: flex;
  justify-content: space-between;
  margin: 10px 10px 0;
  font-size: 0.74rem;
}

.fm-mini-week {
  display: flex;
  gap: 4px;
  padding: 0 8px;
  margin-top: 10px;
}

.fm-mini-week span {
  width: 18px;
  height: 18px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  background: rgba(255, 255, 255, 0.48);
  font-family: var(--fm-body-font);
  font-size: 0.36rem;
  font-weight: 800;
}

.fm-audience-chart {
  position: relative;
  margin: 12px 10px 0;
  height: 78px;
  border-radius: 16px;
  background:
    linear-gradient(180deg, transparent 0 34%, rgba(255, 255, 255, 0.28) 34% 36%, transparent 36% 68%, rgba(255, 255, 255, 0.28) 68% 70%, transparent 70% 100%);
}

.fm-audience-chart span {
  position: absolute;
  left: 6px;
  right: 6px;
  height: 1px;
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.46);
}

.fm-audience-chart span:nth-child(1) {
  top: 16px;
}

.fm-audience-chart span:nth-child(2) {
  top: 38px;
}

.fm-audience-chart span:nth-child(3) {
  bottom: 16px;
}

.fm-audience-bar {
  position: absolute;
  left: 50%;
  bottom: 10px;
  width: 18px;
  height: 48px;
  transform: translateX(-50%);
  border-radius: 8px 8px 2px 2px;
  background: rgba(222, 104, 154, 0.72);
  box-shadow:
    -26px 10px 0 -6px rgba(255, 255, 255, 0.5),
    26px 6px 0 -8px rgba(255, 255, 255, 0.45);
}

.fm-watch-badge {
  position: absolute;
  top: 20px;
  display: grid;
  place-items: center;
  width: 74px;
  height: 74px;
  border-radius: 50%;
  font-size: 1.8rem;
  box-shadow: 0 18px 28px rgba(57, 42, 40, 0.12);
}

.fm-watch-badge-star {
  left: 36px;
  background: rgba(253, 246, 225, 0.92);
  color: #21201b;
}

.fm-watch-badge-heart {
  right: 2px;
  top: 62px;
  background: rgba(252, 205, 229, 0.94);
  color: #25181f;
}

@media (max-width: 420px) {
  .fm-device {
    width: 100vw;
    height: 100dvh;
    min-height: 100dvh;
    border-radius: 0;
  }
}
`;

export default FlickMatchOnboarding;
