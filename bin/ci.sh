#!/bin/bash

changed_statistic_files=`git diff --name-only $GITHUB_SHA~1..$GITHUB_SHA | grep 'statistics/' | grep -v 'statistics/index.rb'`

# Set up the database for every build. When a scheduled/manual run occurs, or
# no statistic source changed (for example, a workflow or documentation edit),
# rebuild all pages so the Pages artifact is always complete.
bin/init.rb
printf "database: \"wca_statistics\"\nusername: \"root\"\npassword: \"root\"" > database.yml
bin/update_database.rb

if [[ "$GITHUB_EVENT_NAME" == "schedule" || "$GITHUB_EVENT_NAME" == "workflow_dispatch" || "$changed_statistic_files" == "" ]]; then
  bin/compute_all.rb || exit 1
else
  echo "$changed_statistic_files" | while read file; do
    echo "File has changed: $file"
    bin/compute.rb "$file" || exit 1
  done
fi

# Update the index file in both cases.
bin/compute_index.rb
# Add the GitHub repository link in the corner of each page.
github_repo_slug="${GITHUB_REPOSITORY:-andycubing/wca_statistics_hk}"
github_corner_template_html=`cat bin/templates/github_corner.html`
github_corner_html="${github_corner_template_html/\<\<\<GITHUB_REPO_SLUG\>\>\>/$github_repo_slug}"
grep --files-without-match "github-corner" build/* | while read file; do
  echo -e "\n\n$github_corner_html" >> "$file"
done
