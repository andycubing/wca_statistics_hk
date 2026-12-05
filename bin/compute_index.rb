#!/usr/bin/env ruby

require_relative "../statistics/index"

# Generate statistics index.
puts "Computing statistics index."
build_path = File.expand_path("../build", __dir__)

list = STATISTICS
  .sort_by { |statistics_id, statistic_object| statistic_object.title.gsub(/\d+/) { |number| number.rjust(10, "0") } }
  .map { |statistics_id, statistic_object| "- [#{statistic_object.title}](#{statistics_id}.html)\n" }
  .join

index_markdown = ("# Hong Kong WCA Statistics\n\nAll statistics are computed only for competitors from Hong Kong/Hong Kong competitions.\n\n" + list + "\n\n" + "This information is based on competition results owned and maintained by the World Cube Association, published at [https://worldcubeassociation.org](https://worldcubeassociation.org) as of #{Time.now.strftime("%B %d, %Y")}.")

File.write(File.join(build_path, "README.md"), index_markdown)

html = <<~HTML
  <!doctype html>
  <html lang="en">
    <head>
      <meta charset="utf-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <title>Hong Kong WCA Statistics</title>
    </head>
    <body>
      <main>
        <h1>Hong Kong WCA Statistics</h1>
        <p>All statistics are computed only for competitors from Hong Kong/Hong Kong competitions.</p>
        <ul>
  #{STATISTICS.sort_by { |_, statistic| statistic.title }.map { |statistics_id, statistic| "          <li><a href=\"#{statistics_id}.html\">#{ERB::Util.html_escape(statistic.title)}</a></li>" }.join("\n")}
        </ul>
        <p>This information is based on competition results owned and maintained by the World Cube Association, published at <a href="https://worldcubeassociation.org">worldcubeassociation.org</a> as of #{Time.now.strftime("%B %d, %Y")}.</p>
      </main>
    </body>
  </html>
HTML

File.write(File.join(build_path, "index.html"), html)
puts "Index page generated at #{File.join(build_path, "index.html")}"
