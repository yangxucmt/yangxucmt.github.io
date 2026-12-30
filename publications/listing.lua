-- Keep the original BibTeX for copying. Pandoc handles names and TeX markup.
local str = pandoc.utils.stringify
local function html(s) return pandoc.RawBlock("html", s) end
local function details(blocks, label, content)
  table.insert(blocks, html("<details><summary>" .. label .. "</summary>"))
  table.insert(blocks, content)
  table.insert(blocks, html("</details>"))
end

function Pandoc(doc)
  local file = assert(io.open("publications.bib"))
  local source = file:read("*a")
  file:close()
  local entries = {}
  for raw in source:gmatch("@%w+%s*%b{}") do
    local key = raw:match("{%s*([^,%s]+)")
    local ref = pandoc.read(raw, "bibtex").meta.references[1]
    if ref then
      local year = raw:lower():match('year%s*=%s*[{"]?(%d%d%d%d)') or "Undated"
      table.insert(entries, {raw=raw, key=key, ref=ref, year=year})
    end
  end
  table.sort(entries, function(a,b)
    if a.year == b.year then return a.key < b.key end
    return a.year > b.year
  end)
  local year
  for _,item in ipairs(entries) do
    local r = item.ref
    if item.year ~= year then
      year = item.year
      doc.blocks:insert(pandoc.Header(2, year))
    end
    local blocks = {pandoc.Header(3, r.title)}
    local names = pandoc.Inlines{}
    for i,a in ipairs(r.author or {}) do
      if i > 1 then names:extend({pandoc.Str(","),pandoc.Space()}) end
      local name = a.literal and str(a.literal) or (str(a.given or "").." "..str(a.family))
      names:insert(name == "Xu Yang" and pandoc.Strong(name) or pandoc.Str(name))
    end
    table.insert(blocks,pandoc.Para(names))
    local venue = {str(r["container-title"] or "Preprint")}
    for _,field in ipairs({"volume","page","number"}) do
      if r[field] then table.insert(venue,str(r[field])) end
    end
    table.insert(blocks,pandoc.Para(table.concat(venue,", ").." ("..year..")"))
    local links = pandoc.Inlines{}
    local function link(label,url)
      if url and url:match("^https?://") then
        links:insert(pandoc.Link(label,url))
        links:insert(pandoc.Space())
      end
    end
    local function field(key)
      return item.raw:match("[,%s]"..key..'%s*=%s*[{"]([^}"]+)')
    end
    if field("doi") then link("DOI","https://doi.org/"..field("doi")) end
    if field("eprint") then link("arXiv","https://arxiv.org/abs/"..field("eprint")) end
    link("PDF",field("pdf"))
    link("Software",field("software"))
    if #links > 0 then table.insert(blocks,pandoc.Para(links)) end
    if r.abstract then details(blocks,"Abstract",pandoc.Para(r.abstract)) end
    details(blocks,"BibTeX",pandoc.CodeBlock(item.raw))
    doc.blocks:insert(pandoc.Div(blocks,{class="paper"}))
  end
  if #entries == 0 then doc.blocks:insert(pandoc.Para("Publication list pending.")) end
  return doc
end
