import projectsData from "@/content/projects.json";

export interface ProjectImage {
  url: string;
  width: number | null;
  height: number | null;
  primaryColor: string | null;
}

export interface Project {
  id: string;
  slug: string;
  lang: string;
  title: string;
  subtitle: string;
  author: string | null;
  body: string;
  image: ProjectImage | null;
  painting: { url: string } | null;
  video: string | null;
  link: string | null;
  createdAt: string | null;
  updatedAt: string | null;
}

const projects = projectsData as Project[];

export function getProjects(locale: string): Project[] {
  return projects
    .filter((p) => p.lang === locale)
    .sort((a, b) => (a.createdAt ?? "").localeCompare(b.createdAt ?? ""));
}

export function getProject(locale: string, slug: string): Project | undefined {
  return projects.find(
    (p) => p.lang === locale && decodeURIComponent(slug) === p.slug
  );
}

export function getAllProjects(): Project[] {
  return projects;
}
