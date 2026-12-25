require 'bibtex'

module Jekyll
  # The first citation of each key on a page carries the id that the bibliography's
  # back link points to. Later ones get none, because an id must be unique.
  module CitationAnchor
    def anchored(context, key, html)
      seen = (context.registers[:citation_anchors] ||= {})
      return "<span>#{html}</span>" if seen[key]

      seen[key] = true
      %(<span id="citation-#{key}">#{html}</span>)
    end
  end

  # {% citep key %} — parenthetical citation like \citep
  # Renders: <span id="citation-KEY"><a class="citation" href="#KEY">(Author, Year)</a></span>
  class CitepTag < Liquid::Tag
    include CitationAnchor

    def initialize(tag_name, markup, tokens)
      super
      @key = markup.strip
    end

    def render(context)
      # Delegate to jekyll-scholar's {% cite %} for rendering and citation tracking
      cite_output = Liquid::Template.parse("{% cite #{@key} %}").render(context)
      anchored(context, @key, cite_output)
    end
  end

  # {% citet key %} — textual citation like \citet
  # Renders: <span id="citation-KEY"><a class="citation" href="#KEY">Author (Year)</a></span>
  class CitetTag < Liquid::Tag
    include CitationAnchor

    def initialize(tag_name, markup, tokens)
      super
      @key = markup.strip
    end

    def render(context)
      site = context.registers[:site]

      # Load bibliography to extract author and year
      source_dir = site.config.dig('scholar', 'source') || './_bibliography'
      bib_file = site.config.dig('scholar', 'bibliography') || 'references.bib'
      bib_path = File.join(site.source, source_dir, bib_file)

      site.data['_bib_cache'] ||= begin
        b = BibTeX.open(bib_path)
        b.replace_strings
        b
      end
      bib = site.data['_bib_cache']
      entry = bib[@key.to_sym]

      if entry
        author_text = format_authors(entry)
        year = entry.year.to_s
      else
        author_text = @key
        year = "?"
      end

      # Run jekyll-scholar's own tag so that the key is listed by {% bibliography --cited %}.
      # Its output is dropped: only the textual form below is shown.
      Liquid::Template.parse("{% cite #{@key} %}").render(context)

      anchored(context, @key, %(<a class="citation" href="##{@key}">#{author_text} (#{year})</a>))
    end

    private

    def format_authors(entry)
      return entry.key.to_s unless entry.respond_to?(:author) && entry.author

      authors = entry.author
      return entry.key.to_s if authors.empty?

      if authors.length == 1
        authors[0].last.to_s
      elsif authors.length == 2
        "#{authors[0].last} &amp; #{authors[1].last}"
      else
        "#{authors[0].last} et al."
      end
    end
  end
end

Liquid::Template.register_tag('citep', Jekyll::CitepTag)
Liquid::Template.register_tag('citet', Jekyll::CitetTag)
