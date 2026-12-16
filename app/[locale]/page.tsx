import HomeAnalytics from "../HomeAnalytics";
import { notFound } from "next/navigation";
import { isLocale } from "@/lib/i18n";
import { getProjects } from "@/lib/projects";
import { ProjectCard } from "@/components/ProjectCard";

export default async function ProjectsPage({
  params,
}: {
  params: Promise<{ locale: string }>;
}) {
  const { locale } = await params;
  if (!isLocale(locale)) notFound();

  const projects = getProjects(locale);

  return (
    <>
      <div className="grid grid-cols-1 gap-8 py-6 sm:grid-cols-2 lg:grid-cols-3">
        {projects.map((project) => (
          <ProjectCard key={project.id} project={project} locale={locale} />
        ))}
      </div>
      <HomeAnalytics locale={locale} />
    </>
  );
}
