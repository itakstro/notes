require "open3"
require "pathname"

module TexPages
  class Generator < Jekyll::Generator
    safe true

    def generate(site)
      pages = Dir.glob(File.join(site.source, "files", "**", "*.tex")).sort.map do |tex_file|
        relative_file = Pathname.new(tex_file).relative_path_from(Pathname.new(site.source))
        relative_dir = relative_file.dirname.to_s
        basename = relative_file.basename(".tex").to_s
        output_name = "#{basename}.html"

        html, error, status = Open3.capture3(
          "pandoc",
          "--from=latex",
          "--to=html5",
          "--mathjax",
          tex_file
        )
        unless status.success?
          raise Jekyll::Errors::FatalException,
                "Could not convert #{relative_file}: #{error}"
        end
        html.prepend('<script defer src="https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-chtml.js"></script>')

        page = Jekyll::PageWithoutAFile.new(site, site.source, relative_dir, output_name)
        page.content = html
        page.data["layout"] = "default"
        page.data["title"] = document_title(tex_file, basename)
        site.pages << page

        { "title" => page.data["title"], "url" => page.url }
      rescue Errno::ENOENT => error
        raise Jekyll::Errors::FatalException,
              "Could not convert #{relative_file}: pandoc is required (#{error.message})"
      end

      site.data["tex_pages"] = pages
    end

    private

    def document_title(tex_file, fallback)
      source = File.read(tex_file)
      match = source.match(/\\title\s*\{([^}]*)\}/m)
      match ? match[1].strip : fallback.tr("_-", " ").split.map(&:capitalize).join(" ")
    end
  end
end
