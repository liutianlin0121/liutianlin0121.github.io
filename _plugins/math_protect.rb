# Protect math from Kramdown.
#
# Problem: Kramdown treats `_` inside inline $...$ math as emphasis, so
# `$p_{Y_0}$` becomes `$p<em>{Y_0}$`.
#
# Solution: before Kramdown runs, swap every math expression for an HTML comment.
# Right after it has run, put the math back. MathJax renders it in the browser.
#
# The math goes back at :post_convert, not :post_render, so that everything that
# reuses a post's content (the page itself, the RSS feed, the search index) gets
# the formulas and not the placeholders.
#
# Write plain LaTeX in posts: `$p_{Y_0}$`. Do not escape underscores as `\_`,
# because MathJax would then print a literal underscore.

require 'cgi'

module MathProtect
  # The first alternative matches code, which is left alone.
  PATTERN = /
    (?<code> ^(?<fence>`{3,}|~{3,}).*?^\k<fence> | `[^`\n]+` )
    | (?<math> \$\$.*?\$\$ | (?<!\$)\$(?!\$)(?:[^\$\\]|\\.)+?\$(?!\$) )
  /mx.freeze

  def self.protect(content)
    math = []
    protected_content = content.gsub(PATTERN) do |match|
      next match unless $~[:math]

      math << match
      "<!-- MATH_PLACEHOLDER_#{math.size - 1} -->"
    end
    [protected_content, math]
  end

  def self.restore(html, math)
    # Escape &, < and > so that e.g. `$a<b$` is not read as an HTML tag.
    html.gsub(/<!-- MATH_PLACEHOLDER_(\d+) -->/) { CGI.escapeHTML(math[$1.to_i]).gsub('&#39;', "'").gsub('&quot;', '"') }
  end
end

Jekyll::Hooks.register :documents, :pre_render do |doc|
  next unless doc.extname =~ /\.(md|markdown)$/i

  doc.content, doc.data['_math'] = MathProtect.protect(doc.content)
end

Jekyll::Hooks.register :documents, :post_convert do |doc|
  math = doc.data.delete('_math')
  doc.content = MathProtect.restore(doc.content, math) if math
end
