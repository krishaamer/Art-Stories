import Foundation

/// Converts the legacy CMS story bodies into readable plain text.
///
/// The bodies are a mix of markdown and 2016-era inline HTML (paragraphs plus
/// Instagram/Facebook embed iframes). The web app renders the HTML directly;
/// on iOS the embeds can't render inline, so we present clean prose instead.
/// Kept in the kit — free of UIKit — so it is unit-testable.
public enum StoryText {
    /// Strip markup and decode entities, preserving paragraph breaks.
    public static func plainText(from html: String) -> String {
        var text = html

        // Embeds and scripts carry no readable content.
        text = replace(text, pattern: "<(iframe|script|style)[^>]*>[\\s\\S]*?</\\1>", with: "")

        // Block-level boundaries become paragraph breaks.
        text = replace(text, pattern: "<br\\s*/?>", with: "\n")
        text = replace(text, pattern: "</p>|</div>|</h[1-6]>", with: "\n\n")

        // Remaining tags drop out.
        text = replace(text, pattern: "<[^>]+>", with: "")

        text = decodeEntities(in: text)

        // Collapse the runs of blank lines the stripping leaves behind.
        text = replace(text, pattern: "[ \\t]+\n", with: "\n")
        text = replace(text, pattern: "\n{3,}", with: "\n\n")

        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static let entities: [String: String] = [
        "&amp;": "&", "&lt;": "<", "&gt;": ">", "&quot;": "\"",
        "&apos;": "'", "&#39;": "'", "&nbsp;": " ", "&hellip;": "…",
        "&mdash;": "—", "&ndash;": "–", "&rsquo;": "’", "&lsquo;": "‘",
        "&ldquo;": "“", "&rdquo;": "”",
    ]

    private static func decodeEntities(in text: String) -> String {
        var out = text
        for (entity, replacement) in entities {
            out = out.replacingOccurrences(of: entity, with: replacement)
        }
        return out
    }

    private static func replace(
        _ text: String, pattern: String, with replacement: String
    ) -> String {
        text.replacingOccurrences(
            of: pattern,
            with: replacement,
            options: [.regularExpression, .caseInsensitive]
        )
    }
}
