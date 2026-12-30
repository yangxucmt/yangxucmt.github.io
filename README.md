# Xu Yang’s website

[Visit Xu Yang’s academic website](https://yangxucmt.github.io/)

Run `quarto preview` in this directory for live reload and search. Run
`quarto render` for a static build in `_site/`. Quarto 1.11.10 was used
locally.

## Update the homepage

Edit `index.qmd`. Replace the torus with an approved portrait in `assets/`
and update its alt text. Replace the bracketed text and remaining
`#contact-placeholder` targets, then remove the placeholder message.
Google Scholar is linked directly. Edit `styles/profile.css` for layout
and `styles/theme.scss` for Quarto theme defaults.

Replace `assets/CV.pdf` to update the public CV.

## Add content

Copy templates from `_templates/` into the paths below. Replace sample
values and remove unused links. Only include material approved for release.

- Publications — append a brace-delimited entry to
  `publications/publications.bib`. Use four-digit years, authors separated
  by `and`, and lowercase optional fields as in `publication.bib`.
  Use bare DOI and arXiv identifiers, absolute HTTPS PDF and software
  links, and omit unused fields. For preprints use @misc without journal.
  The Lua filter groups entries by year, with citation keys breaking ties.
- Software — copy project.txt and implementation.txt to
  `software/projects/slug/index.qmd` and `implementation.qmd` respectively.
  Include the language in the description. Link relevant notes and papers.
- Notes — copy note.txt to `notes/physics/slug.qmd` or another subject.
  Cite papers with [@key]. Replace the subject index placeholder with
  an introduction. Subfolders become sidebar sections automatically.
- Blog — copy post.txt to `blog/posts/slug/index.qmd`. Use an ISO date.
  Keep images beside the article. The feed is `blog/index.xml`.
  Empty software and blog folders produce harmless render warnings.

## Release

The configured site URL is `https://yangxucmt.github.io/`. Before sharing
RSS or publishing, review the rendered site on desktop and mobile,
including search, CV, math and links. Keep generated folders untracked.
After explicit release approval, select GitHub Actions as the Pages source
and set the repository variable PUBLISH_SITE to true. Pushes to main
then render and deploy _site. Leave the variable unset for local work.

## Nested notes and local privacy

For example, add `notes/physics/quantum-geometry/berry-phase.qmd` with
a title in its YAML header. Add an optional index.qmd in the same folder
to set the group title and give it a landing page. The sidebar follows
folders. Update the hand-written overview in notes/index.qmd if desired.

Save private notes under `_private/notes/`. Public notes go in `notes/`.
Run `cd _private && quarto preview` from the project root, or open
`_private/_site/index.html` after rendering from that folder.
Use the sidebar for nested notes. Keep attachments in the private tree.
Never link to them from public pages. The separate output and search index
are ignored by Git with the rest of the notebook. These are ordinary files,
not encrypted. Check whether macOS syncs Documents to iCloud before adding
sensitive material. Back up the notebook separately and never force-add it.

## PDF notes

Drop a PDF in `notes/` for public notes or `_private/notes/` for local
notes. Subfolders become sidebar groups. For example, use
`notes/physics/Quantum Geometry/Berry Phase.pdf`. Use simple folder names
and avoid leading dots or underscores, which are skipped by discovery.

Run `quarto render` or start `quarto preview` from the corresponding project
root (the website folder or `_private/`). Restart an existing preview
after adding, moving or removing PDFs. A Python 3 pre-render hook creates
ignored `pdf-note-*.qmd` viewer pages alongside the originals. Leave those
pages alone and commit only the public PDFs. Each viewer includes a link
to the original for browsers that cannot display it inline. The title comes
from the filename. Search indexes the page title, not the PDF contents.
Removing a PDF removes its generated page on the next full build.

## Optional public page counts

1. Create a dedicated Google Sheet and keep sharing restricted to yourself.
   In Extensions → Apps Script paste `_analytics/Views.gs`. Run setup once
   and authorize it. The Views tab shows total views and ranked paths.
2. Deploy as a web app executing as yourself, accessible to Anyone.
   Only the write endpoint is public. Keep the sheet restricted.
3. Set the GitHub Actions repository variable VIEW_ENDPOINT to the
   deployment URL ending in /exec. The next approved Pages build enables
   counts. To disable, remove the variable and rebuild.

Only the deployment build adds a request. Each load sends a public note
or blog post path, or "other" for all remaining pages. Reserve note index
pages for navigation. No cookies, visitor IDs, query strings, click events
or referrers are sent by this script. Google receives network requests.
Counts are approximate because reloads, automated requests, blockers and
service quotas can affect them. No local preview sends counts.
