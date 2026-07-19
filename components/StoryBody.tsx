import Markdown from "react-markdown";
import remarkGfm from "remark-gfm";
import rehypeRaw from "rehype-raw";

/**
 * Story bodies come from the legacy CMS and mix markdown with raw HTML
 * (paragraphs, Instagram iframes, inline images). rehype-raw lets the
 * embedded HTML through; the migration script already stripped scripts
 * and dead third-party widgets.
 */
export function StoryBody({ body }: { body: string }) {
  return (
    <div className="prose-story">
      <Markdown remarkPlugins={[remarkGfm]} rehypePlugins={[rehypeRaw]}>
        {body}
      </Markdown>
    </div>
  );
}
