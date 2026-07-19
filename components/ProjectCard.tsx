import Image from "next/image";
import Link from "next/link";
import type { Project } from "@/lib/projects";

export function ProjectCard({
  project,
  locale,
}: {
  project: Project;
  locale: string;
}) {
  const href = `/${locale}/${encodeURIComponent(project.slug)}/`;

  return (
    <article className="group overflow-hidden rounded-md border border-neutral-200 shadow-sm transition-shadow hover:shadow-md">
      {project.image && (
        <Link href={href}>
          <Image
            src={project.image.url}
            alt={project.title}
            width={project.image.width ?? 600}
            height={project.image.height ?? 800}
            className="w-full transition-opacity group-hover:opacity-90"
            style={{
              backgroundColor: project.image.primaryColor ?? "#f5f5f5",
            }}
          />
        </Link>
      )}
      <div className="p-5">
        <h2 className="text-3xl">
          <Link href={href} className="hover:text-brand">
            &ldquo;{project.title}&rdquo;
          </Link>
        </h2>
        {project.subtitle && (
          <p className="mt-1 text-neutral-500">{project.subtitle}</p>
        )}
        {project.author && (
          <p className="mt-2 text-sm text-neutral-400">{project.author}</p>
        )}
      </div>
    </article>
  );
}
