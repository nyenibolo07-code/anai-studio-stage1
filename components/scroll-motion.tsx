"use client";

import { useLayoutEffect, useRef, type ReactNode } from "react";
import gsap from "gsap";
import { ScrollTrigger } from "gsap/ScrollTrigger";

type WordTitleProps = {
  text: string;
  as?: "h1" | "h2" | "h3";
  className?: string;
  id?: string;
};

export function WordTitle({ text, as = "h2", className = "", id }: WordTitleProps) {
  const Heading = as;
  const words = text.split(/\s+/);

  return (
    <Heading id={id} className={className} data-word-title aria-label={text}>
      <span className="sr-only">{text}</span>
      <span className="word-title-visual" aria-hidden="true">
        {words.map((word, index) => (
          <span className="word-mask" key={word + index}>
            <span className="word-inner">{word}</span>
          </span>
        ))}
      </span>
    </Heading>
  );
}

export function ScrollMotion({ children }: { children: ReactNode }) {
  const scope = useRef<HTMLDivElement>(null);

  useLayoutEffect(() => {
    const reduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (reduced || !scope.current) return;

    gsap.registerPlugin(ScrollTrigger);

    const context = gsap.context(() => {
      const titles = scope.current?.querySelectorAll<HTMLElement>("[data-word-title]");
      titles?.forEach((title) => {
        const words = title.querySelectorAll<HTMLElement>(".word-inner");
        gsap.fromTo(
          words,
          { yPercent: 115, opacity: 0 },
          {
            yPercent: 0,
            opacity: 1,
            duration: 0.78,
            ease: "power3.out",
            stagger: 0.075,
            immediateRender: false,
            scrollTrigger: {
              trigger: title,
              start: "top 88%",
              once: true,
            },
          },
        );
      });

      const groups = scope.current?.querySelectorAll<HTMLElement>("[data-reveal-group]");
      groups?.forEach((group) => {
        const items = group.querySelectorAll<HTMLElement>("[data-animate-item]");
        if (!items.length) return;

        gsap.fromTo(
          items,
          { y: 24, autoAlpha: 0 },
          {
            y: 0,
            autoAlpha: 1,
            duration: 0.68,
            ease: "power2.out",
            stagger: 0.105,
            immediateRender: false,
            scrollTrigger: {
              trigger: group,
              start: "top 86%",
              once: true,
            },
          },
        );
      });
    }, scope);

    return () => context.revert();
  }, []);

  return (
    <div className="scroll-motion-scope" ref={scope}>
      {children}
    </div>
  );
}
