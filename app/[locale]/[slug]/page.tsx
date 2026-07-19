import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";
import { notFound } from "next/navigation";
import { isLocale, t } from "@/lib/i18n";
import { getAllProjects, getProject, getProjects } from "@/lib/projects";
import { ProjectCard } from "@/components/ProjectCard";
import { StoryBody } from "@/components/StoryBody";
import { VideoEmbed } from "@/components/VideoEmbed";

export function generateStaticParams() {
  return getAllProjects().map((p) => ({
    locale: p.lang,
    slug: p.slug,
  }));
}

function displayLink(url: string): string {
  const match = url.match(/^https?:\/\/([^/?#]+)/i);
  return match ? match[1] : url;
}

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string; slug: string }>;
}): Promise<Metadata> {
  const { locale, slug } = await params;
  if (!isLocale(locale)) return {};
  const project = getProject(locale, slug);
  if (!project) return {};
  return {
    title: project.title,
    description: project.subtitle || undefined,
  };
}

export default async function ProjectPage({
  params,
}: {
  params: Promise<{ locale: string; slug: string }>;
}) {
  const { locale, slug } = await params;
  if (!isLocale(locale)) notFound();

  const project = getProject(locale, slug);
  if (!project) notFound();

  const msg = t(locale);
  const others = getProjects(locale).filter((p) => p.id !== project.id);

  return (
    <div className="py-6">
      <h2 className="text-center text-5xl sm:text-6xl">
        &ldquo;{project.title}&rdquo;
      </h2>
      {project.subtitle && (
        <p className="mt-2 text-center text-neutral-500">{project.subtitle}</p>
      )}

      <div className="mx-auto mt-8 max-w-3xl">
        <StoryBody body={project.body} />
        {project.link && (
          <p className="mt-4">
            <a
              href={project.link}
              target="_blank"
              rel="noopener noreferrer"
              className="font-display text-brand"
            >
              {displayLink(project.link)}
            </a>
          </p>
        )}
      </div>

      <div className="mt-12 grid grid-cols-1 gap-10 md:grid-cols-2">
        <section>
          <h3 className="mb-4 text-3xl">{msg.painting}</h3>
          {(project.painting ?? project.image) && (
            <Image
              src={(project.painting ?? project.image)!.url}
              alt={`${project.title} — ${msg.painting}`}
              width={project.image?.width ?? 600}
              height={project.image?.height ?? 800}
              className="w-full rounded-md"
            />
          )}
          {project.author && (
            <p className="mt-2 text-sm text-neutral-500">{project.author}</p>
          )}
        </section>

        {project.video && (
          <section>
            <h3 className="mb-4 text-3xl">{msg.film}</h3>
            <VideoEmbed url={project.video} title={project.title} />
          </section>
        )}
      </div>

      {others.length > 0 && (
        <section className="mt-16">
          <h3 className="mb-6 text-center text-4xl">{msg.moreArt}</h3>
          <div className="grid grid-cols-1 gap-8 sm:grid-cols-2 lg:grid-cols-3">
            {others.map((p) => (
              <ProjectCard key={p.id} project={p} locale={locale} />
            ))}
          </div>
        </section>
      )}

      <p className="mt-10 text-center">
        <Link href={`/${locale}/`} className="text-brand">
          ← {msg.backHome}
        </Link>
      </p>
    </div>
  );
}
